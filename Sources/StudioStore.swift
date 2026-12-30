import Foundation
import SwiftUI

struct PersistedState: Codable {
    var current: Arrangement
    var deployed: [Arrangement]
    var dailyRotation: Bool
    var lastRotatedDay: String
    var favorites: [Arrangement]

    init(current: Arrangement, deployed: [Arrangement], dailyRotation: Bool = false,
         lastRotatedDay: String = "", favorites: [Arrangement] = []) {
        self.current = current
        self.deployed = deployed
        self.dailyRotation = dailyRotation
        self.lastRotatedDay = lastRotatedDay
        self.favorites = favorites
    }

    // 旧版 state.json 缺少新字段时按默认值兼容
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        current = try c.decode(Arrangement.self, forKey: .current)
        deployed = try c.decodeIfPresent([Arrangement].self, forKey: .deployed) ?? []
        dailyRotation = try c.decodeIfPresent(Bool.self, forKey: .dailyRotation) ?? false
        lastRotatedDay = try c.decodeIfPresent(String.self, forKey: .lastRotatedDay) ?? ""
        favorites = try c.decodeIfPresent([Arrangement].self, forKey: .favorites) ?? []
    }

    private enum CodingKeys: String, CodingKey {
        case current, deployed, dailyRotation, lastRotatedDay, favorites
    }
}

final class StudioStore: ObservableObject {
    @Published var current: Arrangement
    @Published var deployed: [Arrangement] = []
    @Published var selectedFlowerId: UUID?
    @Published var selectedVariant: [FlowerKind: Int] = [:]
    @Published var category: String = "全部"
    @Published var showingPresets = false
    @Published var dailyRotation = false
    @Published var favorites: [Arrangement] = []
    @Published var toast: String? {
        didSet {
            guard toast != nil else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { [weak self] in
                self?.toast = nil
            }
        }
    }

    var onDeploy: ((Arrangement) -> Void)?
    var onFocusWidget: ((UUID) -> Void)?
    var onRemoveWidget: ((UUID) -> Void)?

    private var lastRotatedDay = ""
    private let stateURL: URL

    init() {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = support.appendingPathComponent("BloomDesk", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        stateURL = dir.appendingPathComponent("state.json")

        if let data = try? Data(contentsOf: stateURL),
           let state = try? JSONDecoder().decode(PersistedState.self, from: data) {
            current = state.current
            deployed = state.deployed
            dailyRotation = state.dailyRotation
            lastRotatedDay = state.lastRotatedDay
            favorites = state.favorites
        } else {
            current = ArrangementEngine.makeArrangement(from: ArrangementEngine.presets[0])
            deployed = []
        }
        applyDailyRotationIfNeeded()
    }

    static func todayKey() -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: Date())
    }

    /// 开启「每日花语」后，每天自动换成下一款预设（按当年天数取模）
    func applyDailyRotationIfNeeded() {
        guard dailyRotation else { return }
        let today = Self.todayKey()
        guard today != lastRotatedDay else { return }
        lastRotatedDay = today
        let doy = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        let preset = ArrangementEngine.presets[doy % ArrangementEngine.presets.count]
        var fresh = ArrangementEngine.makeArrangement(from: preset,
                                                      size: current.size,
                                                      level: current.levelMode)
        fresh.id = current.id
        fresh.origin = current.origin
        current = fresh
        selectedFlowerId = nil
        save()
    }

    func setDailyRotation(_ on: Bool) {
        dailyRotation = on
        if on {
            lastRotatedDay = ""
            applyDailyRotationIfNeeded()
        }
        save()
    }

    func addFavorite() {
        var copy = current
        copy.id = UUID()
        copy.origin = nil
        favorites.append(copy)
        save()
    }

    func removeFavorite(_ id: UUID) {
        favorites.removeAll { $0.id == id }
        save()
    }

    func applyFavorite(_ fav: Arrangement) {
        var copy = fav
        copy.id = current.id
        copy.size = current.size
        copy.levelMode = current.levelMode
        copy.origin = current.origin
        current = copy
        selectedFlowerId = nil
        save()
    }

    func save() {
        // 已放到桌面的作品实时同步更新
        if let idx = deployed.firstIndex(where: { $0.id == current.id }) {
            var synced = current
            synced.origin = deployed[idx].origin
            deployed[idx] = synced
            onDeploy?(synced)
        }
        let state = PersistedState(current: current, deployed: deployed,
                                   dailyRotation: dailyRotation,
                                   lastRotatedDay: lastRotatedDay,
                                   favorites: favorites)
        if let data = try? JSONEncoder().encode(state) {
            try? data.write(to: stateURL, options: .atomic)
        }
    }

    func addFlower(_ kind: FlowerKind) {
        let variant = selectedVariant[kind] ?? 0
        var next = ArrangementEngine.adding(FlowerSpec(kind: kind, variant: variant), to: current)
        enterFlowerEditMode(&next)
        current = next
        selectedFlowerId = nil
        save()
    }

    /// 摄影整图（heroImage）会整体覆盖花材合成层，导致手动增删/拖动花材不可见。
    /// 首次进入自由编辑时退出整图模式，与手动更换花器的行为保持一致。
    private func enterFlowerEditMode(_ arrangement: inout Arrangement) {
        guard arrangement.heroImage != nil else { return }
        arrangement.heroImage = nil
        arrangement.tagAnchor = nil
    }

    func clearFlowers() {
        enterFlowerEditMode(&current)
        current.flowers.removeAll()
        selectedFlowerId = nil
        save()
    }

    func selectVariant(_ kind: FlowerKind, _ variant: Int) {
        selectedVariant[kind] = variant
    }

    func variant(for kind: FlowerKind) -> Int {
        selectedVariant[kind] ?? 0
    }

    func applyPreset(_ preset: StylePreset) {
        let keepId = current.id
        current = ArrangementEngine.makeArrangement(from: preset,
                                                     size: current.size,
                                                     level: current.levelMode)
        current.id = keepId
        selectedFlowerId = nil
        save()
    }

    func reshuffle() {
        current = ArrangementEngine.reshuffle(current)
        selectedFlowerId = nil
        save()
    }

    func randomInspiration() {
        let keepId = current.id
        var fresh = ArrangementEngine.randomInspiration()
        fresh.id = keepId
        fresh.size = current.size
        fresh.levelMode = current.levelMode
        current = fresh
        selectedFlowerId = nil
        save()
    }

    func changeVessel(_ vessel: VesselKind) {
        var next = ArrangementEngine.changingVessel(current, to: vessel)
        // 手动更换花器/包装后，退出摄影整图模式，让新花器与花材在合成渲染中可见
        next.heroImage = nil
        next.tagAnchor = nil
        current = next
        selectedFlowerId = nil
        save()
    }

    func editCurrent(_ arrangement: Arrangement) {
        var next = arrangement
        enterFlowerEditMode(&next)
        current = next
        save()
    }

    func deleteSelectedFlower() {
        enterFlowerEditMode(&current)
        current.flowers.removeAll { $0.id == selectedFlowerId }
        selectedFlowerId = nil
        save()
    }

    var isCurrentDeployed: Bool {
        deployed.contains { $0.id == current.id }
    }

    func toggleDeploy() {
        if deployed.contains(where: { $0.id == current.id }) {
            removeWidget(current.id)
        } else {
            deployed.append(current)
            onDeploy?(current)
            save()
        }
    }

    func focusWidget(_ id: UUID) {
        onFocusWidget?(id)
    }

    func removeWidget(_ id: UUID) {
        deployed.removeAll { $0.id == id }
        onRemoveWidget?(id)
        save()
    }

    func updateWidgetOrigin(_ id: UUID, origin: StoredPoint) {
        guard let idx = deployed.firstIndex(where: { $0.id == id }) else { return }
        deployed[idx].origin = origin
        if current.id == id { current.origin = origin }
        save()
    }
}
