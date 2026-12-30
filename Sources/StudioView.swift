import SwiftUI
import AppKit

enum PaletteUI {
    // 奶油纸 + 植物墨绿（参考低饱和花艺品牌配色）
    static let bg = Color(hex: "#F3EEE2")
    static let panel = Color(hex: "#FBF7ED")
    static let card = Color(hex: "#FFFDF7")
    static let border = Color(hex: "#E3DCC8")
    static let ink = Color(hex: "#22382F")
    static let muted = Color(hex: "#848B7C")
    static let accent = Color(hex: "#203F34")
    static let clay = Color(hex: "#B26340")
    static let seal = Color(hex: "#B04A3A")
}

extension Color {
    init(hex: String) {
        let s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        self.init(.sRGB,
                  red: Double((v >> 16) & 0xFF) / 255,
                  green: Double((v >> 8) & 0xFF) / 255,
                  blue: Double(v & 0xFF) / 255,
                  opacity: 1)
    }
}

struct StudioView: View {
    @ObservedObject var store: StudioStore

    private let categories = ["全部", "主花", "配花", "叶材"]

    var body: some View {
        VStack(spacing: 0) {
            topBar
            Divider().background(PaletteUI.border)
            HStack(spacing: 0) {
                flowerLibrary
                Divider().background(PaletteUI.border)
                canvasPane
                Divider().background(PaletteUI.border)
                inspectorPane
            }
        }
        .background(PaletteUI.bg)
        .foregroundColor(PaletteUI.ink)
        .tint(PaletteUI.accent)
        .frame(minWidth: 1060, minHeight: 700)
        .onDeleteCommand { store.deleteSelectedFlower() }
        .overlay(alignment: .bottom) {
            if let toast = store.toast {
                Text(toast)
                    .font(.system(size: 12, weight: .medium))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(PaletteUI.accent.opacity(0.94))
                    .foregroundColor(Color(hex: "#FBF7ED"))
                    .cornerRadius(18)
                    .shadow(color: Color.black.opacity(0.18), radius: 10, y: 3)
                    .padding(.bottom, 18)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: store.toast)
        .sheet(isPresented: $store.showingPresets) {
            PresetSheet(store: store)
        }
    }

    // MARK: 顶栏

    private var topBar: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("花笺 BloomDesk")
                    .font(.system(size: 17, weight: .semibold, design: .serif))
                Text("桌面花艺组件工作室")
                    .font(.system(size: 10))
                    .foregroundColor(PaletteUI.muted)
            }
            Spacer()

            Button("风格灵感") { store.showingPresets = true }
                .buttonStyle(SoftButtonStyle())
            Button("收藏此束") {
                store.addFavorite()
                store.toast = "已收藏，可在「风格灵感」的「我的收藏」里找到"
            }
                .buttonStyle(SoftButtonStyle())
            Button("换一束") { store.reshuffle() }
                .buttonStyle(SoftButtonStyle())
            Button("随机灵感") { store.randomInspiration() }
                .buttonStyle(SoftButtonStyle())

            Button(action: { store.toggleDeploy() }) {
                HStack(spacing: 6) {
                    Text(store.isCurrentDeployed ? "从桌面移除" : "放到桌面")
                        .font(.system(size: 12, weight: .semibold))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(store.isCurrentDeployed ? PaletteUI.clay : PaletteUI.accent)
                .foregroundColor(.white)
                .cornerRadius(7)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 11)
        .background(PaletteUI.panel)
    }

    // MARK: 花材库

    private var flowerLibrary: some View {
        VStack(spacing: 0) {
            HStack {
                Text("花材库")
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                Text("\(store.current.flowers.count) 枝")
                    .font(.system(size: 11))
                    .foregroundColor(PaletteUI.muted)
            }
            .padding(.horizontal, 14)
            .padding(.top, 14)
            .padding(.bottom, 10)

            HStack(spacing: 4) {
                ForEach(categories, id: \.self) { cat in
                    Button(cat) { store.category = cat }
                        .font(.system(size: 11, weight: store.category == cat ? .semibold : .regular))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(store.category == cat ? PaletteUI.accent.opacity(0.12) : Color.clear)
                        .foregroundColor(store.category == cat ? PaletteUI.accent : PaletteUI.muted)
                        .cornerRadius(5)
                        .buttonStyle(.plain)
                }
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 10)

            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)],
                          spacing: 8) {
                    ForEach(FlowerKind.allCases.filter { ![.fern, .poppy].contains($0) && (store.category == "全部" || $0.category == store.category) }) { kind in
                        flowerCard(kind)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 14)
            }
            .background(PaletteUI.panel)
        }
        .frame(width: 232)
    }

    private func flowerCard(_ kind: FlowerKind) -> some View {
        return VStack(spacing: 2) {
            Image(nsImage: ThumbnailFactory.flower(kind))
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 52, height: 52)
            Text(kind.displayName)
                .font(.system(size: 11, weight: .medium))
            Text(kind.language)
                .font(.system(size: 8.5))
                .foregroundColor(PaletteUI.muted)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 7)
        .padding(.horizontal, 4)
        .background(PaletteUI.card)
        .cornerRadius(8)
        .overlay(RoundedRectangle(cornerRadius: 8)
            .stroke(PaletteUI.border, lineWidth: 1))
        .contentShape(Rectangle())
        .onTapGesture { store.addFlower(kind) }
        .help("添加 \(kind.displayName) · 花语：\(kind.language)")
    }

    // MARK: 中央画布

    private var canvasPane: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                TextField("作品名称", text: $store.current.name)
                    .textFieldStyle(.plain)
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 170)
                    .onChange(of: store.current.name) { _ in store.save() }
                Text(store.current.styleName)
                    .font(.system(size: 10))
                    .foregroundColor(PaletteUI.muted)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(PaletteUI.border.opacity(0.55))
                    .cornerRadius(4)
                Spacer()
                if let sid = store.selectedFlowerId,
                   let f = store.current.flowers.first(where: { $0.id == sid }) {
                    Text("已选：\(f.kind.displayName) · 拖动调姿态 / 滚轮缩放 / Delete 移除")
                        .font(.system(size: 10))
                        .foregroundColor(PaletteUI.accent)
                } else {
                    Text("点击花材添加 · 拖动花朵调整姿态 · 滚轮缩放")
                        .font(.system(size: 10))
                        .foregroundColor(PaletteUI.muted)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .background(PaletteUI.panel)

            Spacer(minLength: 8)

            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(PaletteUI.card)
                    .shadow(color: Color.black.opacity(0.06), radius: 12, y: 3)
                    .frame(width: 340, height: 476)
                    .overlay(RoundedRectangle(cornerRadius: 12)
                        .stroke(PaletteUI.border, lineWidth: 1))

                ArrangementCanvas(
                    arrangement: store.current,
                    selectedId: store.selectedFlowerId,
                    interactive: true,
                    animates: store.current.swayEnabled,
                    onSelect: { store.selectedFlowerId = $0 },
                    onEdit: { store.editCurrent($0) }
                )
                .frame(width: 340, height: 476)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(spacing: 10) {
                Button("清空花枝") {
                    store.clearFlowers()
                }
                .buttonStyle(SoftButtonStyle())
                Button("删除选中") { store.deleteSelectedFlower() }
                    .buttonStyle(SoftButtonStyle())
                    .disabled(store.selectedFlowerId == nil)
                Spacer()
                Text("桌面组件默认透明底，直接融入壁纸")
                    .font(.system(size: 10))
                    .foregroundColor(PaletteUI.muted)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(PaletteUI.panel)
        }
        .frame(minWidth: 400)
    }

    // MARK: 右侧设置

    private var inspectorPane: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                vesselSection
                Divider().background(PaletteUI.border)
                tagSection
                Divider().background(PaletteUI.border)
                cardSection
                Divider().background(PaletteUI.border)
                widgetSection
                Divider().background(PaletteUI.border)
                deployedSection
            }
            .padding(14)
        }
        .frame(width: 264)
        .background(PaletteUI.panel)
    }

    private var vesselSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle("花器")
            vesselGrid(VesselKind.allCases.filter { !$0.isBouquet })
            SectionTitle("花束包装")
            vesselGrid(VesselKind.allCases.filter { $0.isBouquet })
        }
    }

    private func vesselGrid(_ vessels: [VesselKind]) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
            ForEach(vessels) { v in
                let active = store.current.vessel == v
                VStack(spacing: 2) {
                    Image(nsImage: ThumbnailFactory.vessel(v))
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 56)
                    Text(v.displayName)
                        .font(.system(size: 10))
                        .foregroundColor(active ? PaletteUI.accent : PaletteUI.muted)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(active ? PaletteUI.accent.opacity(0.09) : PaletteUI.card)
                .cornerRadius(7)
                .overlay(RoundedRectangle(cornerRadius: 7)
                    .stroke(active ? PaletteUI.accent.opacity(0.6) : PaletteUI.border, lineWidth: active ? 1.4 : 0.8))
                .contentShape(Rectangle())
                .onTapGesture { store.changeVessel(v) }
            }
        }
    }

    private var tagSection: some View {
        VStack(alignment: .leading, spacing: 7) {
            SectionTitle("吊牌题字")
            TextField("4–6 字最佳，如：前程顺遂", text: $store.current.cardSubtitle)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 12))
                .onChange(of: store.current.cardSubtitle) { newValue in
                    if newValue.count > 8 {
                        store.current.cardSubtitle = String(newValue.prefix(8))
                    }
                    store.save()
                }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(tagSuggestions, id: \.self) { phrase in
                        Button {
                            store.current.cardSubtitle = phrase
                            store.save()
                        } label: {
                            Text(phrase)
                                .font(.system(size: 10))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3.5)
                                .background(store.current.cardSubtitle == phrase
                                            ? PaletteUI.accent.opacity(0.14)
                                            : PaletteUI.card)
                                .foregroundColor(store.current.cardSubtitle == phrase
                                                 ? PaletteUI.accent : PaletteUI.muted)
                                .cornerRadius(10)
                                .overlay(RoundedRectangle(cornerRadius: 10)
                                    .stroke(PaletteUI.border, lineWidth: 0.7))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            Text("竖排宋体显示在牛皮纸吊牌上，最多 8 字；短语按当前花材联想")
                .font(.system(size: 10))
                .foregroundColor(PaletteUI.muted)
        }
    }

    /// 题字推荐：当前花材的联想短语优先，补以经典吉祥话，去重取前 10 个
    private var tagSuggestions: [String] {
        var ordered: [String] = []
        var seen = Set<String>()
        for f in store.current.flowers {
            let p = f.kind.suggestedTag
            if seen.insert(p).inserted { ordered.append(p) }
            if ordered.count >= 6 { break }
        }
        for p in ["前程顺遂", "安然自若", "好运常伴", "平安喜乐",
                  "幸福安康", "财源茂盛", "吉星高照", "步步高升"] {
            if seen.insert(p).inserted { ordered.append(p) }
            if ordered.count >= 10 { break }
        }
        return ordered
    }

    private var cardSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle("心意卡片")
            Text("写一段附言，连同花束与吊牌导出成 3:4 高清卡片图，可直接发给朋友。附言只出现在卡片上，不会放上桌面吊牌。")
                .font(.system(size: 10))
                .foregroundColor(PaletteUI.muted)
                .fixedSize(horizontal: false, vertical: true)
            TextEditor(text: cardMessageBinding)
                .font(.system(size: 12))
                .frame(height: 64)
                .padding(4)
                .background(PaletteUI.card)
                .cornerRadius(6)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(PaletteUI.border, lineWidth: 0.8))
            HStack(spacing: 8) {
                Button {
                    CardExporter.copyToPasteboard(store.current)
                    store.toast = "卡片图已复制，可直接粘贴"
                } label: {
                    Label("复制卡片图", systemImage: "doc.on.doc")
                        .font(.system(size: 11, weight: .medium))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SoftButtonStyle())

                Button {
                    if CardExporter.saveWithPanel(store.current) {
                        store.toast = "卡片已保存"
                    }
                } label: {
                    Label("保存 PNG", systemImage: "square.and.arrow.down")
                        .font(.system(size: 11, weight: .medium))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SoftButtonStyle())
            }
        }
    }

    private var cardMessageBinding: Binding<String> {
        Binding(
            get: { store.current.cardMessage ?? "" },
            set: { newValue in
                let trimmed = String(newValue.prefix(80))
                store.current.cardMessage = trimmed.isEmpty ? nil : trimmed
                store.save()
            }
        )
    }

    private var widgetSection: some View {
        VStack(alignment: .leading, spacing: 9) {
            SectionTitle("桌面组件")
            HStack(spacing: 6) {
                ForEach(WidgetSize.allCases) { s in
                    Button(s.displayName) {
                        store.current.size = s
                        store.save()
                    }
                    .font(.system(size: 11, weight: store.current.size == s ? .semibold : .regular))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 5)
                    .background(store.current.size == s ? PaletteUI.accent.opacity(0.12) : PaletteUI.card)
                    .foregroundColor(store.current.size == s ? PaletteUI.accent : PaletteUI.ink)
                    .cornerRadius(6)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(PaletteUI.border, lineWidth: 0.8))
                    .buttonStyle(.plain)
                }
            }
            HStack(spacing: 6) {
                ForEach(WidgetLevelMode.allCases) { m in
                    Button(m.displayName) {
                        store.current.levelMode = m
                        store.save()
                    }
                    .font(.system(size: 11, weight: store.current.levelMode == m ? .semibold : .regular))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 5)
                    .background(store.current.levelMode == m ? PaletteUI.accent.opacity(0.12) : PaletteUI.card)
                    .foregroundColor(store.current.levelMode == m ? PaletteUI.accent : PaletteUI.ink)
                    .cornerRadius(6)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(PaletteUI.border, lineWidth: 0.8))
                    .buttonStyle(.plain)
                }
            }
            HStack(spacing: 6) {
                ForEach(BackdropTone.allCases) { t in
                    Button(t.displayName) {
                        store.current.backdrop = t
                        store.save()
                    }
                    .font(.system(size: 10, weight: store.current.backdrop == t ? .semibold : .regular))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 5)
                    .background(store.current.backdrop == t ? PaletteUI.accent.opacity(0.12) : PaletteUI.card)
                    .foregroundColor(store.current.backdrop == t ? PaletteUI.accent : PaletteUI.ink)
                    .cornerRadius(6)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(PaletteUI.border, lineWidth: 0.8))
                    .buttonStyle(.plain)
                }
            }
            Toggle("微风轻摆动画", isOn: $store.current.swayEnabled)
                .font(.system(size: 11))
                .onChange(of: store.current.swayEnabled) { _ in store.save() }
            Toggle("每日花语自动切换", isOn: Binding(
                get: { store.dailyRotation },
                set: { store.setDailyRotation($0) }))
                .font(.system(size: 11))
        }
    }

    private var deployedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle("桌面上的组件（\(store.deployed.count)）")
            if store.deployed.isEmpty {
                Text("还没有组件。点右上角「放到桌面」，花束就会出现在桌面上。")
                    .font(.system(size: 10))
                    .foregroundColor(PaletteUI.muted)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ForEach(store.deployed) { item in
                    HStack(spacing: 6) {
                        Image(nsImage: ThumbnailFactory.flower(item.flowers.first?.kind ?? .rose,
                                                               variant: item.flowers.first?.variant ?? 0,
                                                               size: CGSize(width: 30, height: 30)))
                            .resizable().frame(width: 26, height: 26)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(item.name)
                                .font(.system(size: 11, weight: .medium))
                                .lineLimit(1)
                            Text("\(item.size.displayName) · \(item.levelMode.displayName)")
                                .font(.system(size: 9))
                                .foregroundColor(PaletteUI.muted)
                        }
                        Spacer()
                        Button("定位") { store.focusWidget(item.id) }
                            .font(.system(size: 10))
                            .buttonStyle(.plain)
                            .foregroundColor(PaletteUI.accent)
                        Button("移除") { store.removeWidget(item.id) }
                            .font(.system(size: 10))
                            .buttonStyle(.plain)
                            .foregroundColor(PaletteUI.clay)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(item.id == store.current.id ? PaletteUI.accent.opacity(0.07) : PaletteUI.card)
                    .cornerRadius(6)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(PaletteUI.border, lineWidth: 0.7))
                    .contentShape(Rectangle())
                    .onTapGesture {
                        store.current = item
                        store.selectedFlowerId = nil
                    }
                }
            }
        }
    }
}

struct SectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold, design: .serif))
            .foregroundColor(PaletteUI.ink)
    }
}

struct SoftButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 11, weight: .medium))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(configuration.isPressed ? PaletteUI.border : PaletteUI.card)
            .foregroundColor(PaletteUI.ink)
            .cornerRadius(6)
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(PaletteUI.border, lineWidth: 0.8))
    }
}

// MARK: - 风格灵感弹窗

struct PresetSheet: View {
    @ObservedObject var store: StudioStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("风格灵感")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                Button("关闭") { store.showingPresets = false }
                    .buttonStyle(SoftButtonStyle())
            }
            Text("选一个配方，之后仍可自由增减花材、换瓶、调色。")
                .font(.system(size: 11))
                .foregroundColor(PaletteUI.muted)

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if !store.favorites.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            SectionTitle("我的收藏（\(store.favorites.count)）")
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(store.favorites) { fav in
                                        VStack(spacing: 4) {
                                            ZStack(alignment: .topTrailing) {
                                                RoundedRectangle(cornerRadius: 6).fill(PaletteUI.card)
                                                ArrangementCanvas(arrangement: fav,
                                                                  interactive: false,
                                                                  animates: false)
                                                .frame(width: 110, height: 150)
                                                Button {
                                                    store.removeFavorite(fav.id)
                                                } label: {
                                                    Image(systemName: "xmark.circle.fill")
                                                        .font(.system(size: 13))
                                                        .foregroundColor(PaletteUI.muted)
                                                }
                                                .buttonStyle(.plain)
                                                .padding(4)
                                            }
                                            .frame(width: 116, height: 156)
                                            .overlay(RoundedRectangle(cornerRadius: 6)
                                                .stroke(PaletteUI.border, lineWidth: 0.8))
                                            VStack(alignment: .leading, spacing: 1) {
                                                Text(fav.name)
                                                    .font(.system(size: 11, weight: .medium))
                                                    .lineLimit(1)
                                                Text(fav.cardSubtitle)
                                                    .font(.system(size: 9))
                                                    .foregroundColor(PaletteUI.muted)
                                                    .lineLimit(1)
                                            }
                                            .frame(width: 116, alignment: .leading)
                                        }
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            store.applyFavorite(fav)
                                            store.showingPresets = false
                                        }
                                        .help("点击使用这束收藏")
                                    }
                                }
                                .padding(.vertical, 2)
                            }
                        }
                        Divider().background(PaletteUI.border)
                    }

                    SectionTitle("首期十款 · 白瓷瓶花语系列")
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(ArrangementEngine.presets, id: \.name) { preset in
                            VStack(spacing: 6) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8).fill(PaletteUI.card)
                                    ArrangementCanvas(
                                        arrangement: ArrangementEngine.makeArrangement(from: preset),
                                        interactive: false,
                                        animates: false
                                    )
                                    .frame(width: 180, height: 240)
                                }
                                .frame(width: 190, height: 250)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(PaletteUI.border, lineWidth: 1))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("今日花语 · \(preset.meaning)")
                                        .font(.system(size: 12, weight: .semibold))
                                    Text(preset.subtitle)
                                        .font(.system(size: 10))
                                        .foregroundColor(PaletteUI.muted)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(8)
                            .background(PaletteUI.card)
                            .cornerRadius(10)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(PaletteUI.border, lineWidth: 0.8))
                            .contentShape(Rectangle())
                            .onTapGesture {
                                store.applyPreset(preset)
                                store.showingPresets = false
                            }
                        }
                    }
                }
            }
        }
        .padding(18)
        .frame(width: 680, height: 620)
        .background(PaletteUI.bg)
    }
}
