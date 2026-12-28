import AppKit

/// 花材在花艺设计中的角色：主花 / 配花 / 线性花材 / 填充花材 / 叶材
enum FlowerRole: Int, Codable {
    case focal, secondary, line, filler, green
}

struct FlowerSpec: Equatable {
    var kind: FlowerKind
    var variant: Int = 0
    var role: FlowerRole = .secondary
}

/// 花艺造型风格——每种风格有独立的几何参数（疏密、高低、对称性、留白）
enum ArrangementStyle {
    case frenchLoose      // 法式自然松散
    case japaneseMinimal  // 日式极简留白
    case modernElegant    // 现代高级感
    case cottage          // 清新田园
    case symmetrical      // 优雅对称
    case linearArt        // 线性艺术
    case monoTone         // 高级单色系
    case seasonal         // 季节主题
}

struct StylePreset {
    var name: String
    /// 简短寓意，印在瓶身
    var meaning: String
    var subtitle: String
    var vessel: VesselKind
    var flowers: [FlowerSpec]
    var backdrop: BackdropTone
    var structure: ArrangementStyle = .modernElegant
    /// 摄影级整图预设（存在时桌面组件直接展示整图 + 代码吊牌）
    var heroImage: String? = nil
    var tagAnchor: StoredPoint? = nil
}

// MARK: - 花艺构图引擎

enum ArrangementEngine {

    // MARK: - 首期 10 款预设
    // 每款一种独立花艺风格：主花聚焦、配花环绕、线性花材破形、填充花材补白、叶材反向平衡；
    // 花头之间通过碰撞分离保留呼吸空间。

    static let presets: [StylePreset] = [
        StylePreset(
            name: "好运常伴", meaning: "好运常伴",
            subtitle: "法式松散 · 芍药/康乃馨/桔梗/满天星",
            vessel: .linenBouquet,
            flowers: [
                FlowerSpec(kind: .peony, role: .focal),
                FlowerSpec(kind: .peony, role: .focal),
                FlowerSpec(kind: .carnationPink, role: .secondary),
                FlowerSpec(kind: .lisianthus, role: .secondary),
                FlowerSpec(kind: .waxflower, role: .line),
                FlowerSpec(kind: .gypsophila, role: .filler),
                FlowerSpec(kind: .gypsophila, role: .filler),
                FlowerSpec(kind: .eucalyptus, role: .green),
                FlowerSpec(kind: .eucalyptus, role: .green)
            ],
            backdrop: .clear, structure: .frenchLoose,
            heroImage: "hero_luck",
            tagAnchor: StoredPoint(x: 232, y: 401)
        ),
        StylePreset(
            name: "花开富贵", meaning: "财源茂盛",
            subtitle: "对称花艺 · 玫瑰/非洲菊/金槌花",
            vessel: .terracottaVase,
            flowers: [
                FlowerSpec(kind: .gardenRose, role: .focal),
                FlowerSpec(kind: .gardenRose, role: .focal),
                FlowerSpec(kind: .gerbera, role: .focal),
                FlowerSpec(kind: .rose, role: .secondary),
                FlowerSpec(kind: .rose, role: .secondary),
                FlowerSpec(kind: .sunflower, role: .line),
                FlowerSpec(kind: .sunflower, role: .line),
                FlowerSpec(kind: .sunflower, role: .line),
                FlowerSpec(kind: .eucalyptus, role: .green),
                FlowerSpec(kind: .eucalyptus, role: .green)
            ],
            backdrop: .clear, structure: .symmetrical,
            heroImage: "hero_rich",
            tagAnchor: StoredPoint(x: 265, y: 358)
        ),
        StylePreset(
            name: "步步高升", meaning: "事业登高",
            subtitle: "线性艺术 · 飞燕草/剑兰/绣球",
            vessel: .cobaltVase,
            flowers: [
                FlowerSpec(kind: .delphinium, role: .line),
                FlowerSpec(kind: .delphinium, role: .line),
                FlowerSpec(kind: .gladiolus, role: .line),
                FlowerSpec(kind: .hydrangeaBlue, role: .focal),
                FlowerSpec(kind: .hydrangeaBlue, role: .focal),
                FlowerSpec(kind: .lisianthus, role: .secondary),
                FlowerSpec(kind: .lisianthus, role: .secondary),
                FlowerSpec(kind: .eucalyptus, role: .green)
            ],
            backdrop: .clear, structure: .linearArt,
            heroImage: "hero_rise",
            tagAnchor: StoredPoint(x: 230, y: 366)
        ),
        StylePreset(
            name: "岁岁平安", meaning: "平安喜乐",
            subtitle: "日式留白 · 百合/桔梗/散尾葵",
            vessel: .ivoryRibbedVase,
            flowers: [
                FlowerSpec(kind: .lily, role: .focal),
                FlowerSpec(kind: .lisianthus, role: .secondary),
                FlowerSpec(kind: .palmLeaf, role: .line),
                FlowerSpec(kind: .gypsophila, role: .filler),
                FlowerSpec(kind: .eucalyptus, role: .green)
            ],
            backdrop: .clear, structure: .japaneseMinimal,
            heroImage: "hero_peace",
            tagAnchor: StoredPoint(x: 235, y: 425)
        ),
        StylePreset(
            name: "幸福满枝", meaning: "幸福安康",
            subtitle: "清新田园 · 珊瑚芍药/康乃馨/六出花/雏菊",
            vessel: .kraftBouquet,
            flowers: [
                FlowerSpec(kind: .rose, role: .focal),
                FlowerSpec(kind: .rose, role: .focal),
                FlowerSpec(kind: .carnationPink, role: .secondary),
                FlowerSpec(kind: .carnationPink, role: .secondary),
                FlowerSpec(kind: .alstroemeria, role: .line),
                FlowerSpec(kind: .daisy, role: .filler),
                FlowerSpec(kind: .daisy, role: .filler),
                FlowerSpec(kind: .chamomile, role: .filler),
                FlowerSpec(kind: .eucalyptus, role: .green)
            ],
            backdrop: .clear, structure: .cottage,
            heroImage: "hero_happy",
            tagAnchor: StoredPoint(x: 331, y: 437)
        ),
        StylePreset(
            name: "心向暖阳", meaning: "积极进取",
            subtitle: "现代质感 · 乒乓菊/金槌花/黄莺/龟背叶",
            vessel: .terracottaVase,
            flowers: [
                FlowerSpec(kind: .chrysBall, role: .focal),
                FlowerSpec(kind: .chrysBall, role: .focal),
                FlowerSpec(kind: .gerbera, role: .focal),
                FlowerSpec(kind: .sunflower, role: .secondary),
                FlowerSpec(kind: .sunflower, role: .secondary),
                FlowerSpec(kind: .sunflower, role: .secondary),
                FlowerSpec(kind: .solidago, role: .line),
                FlowerSpec(kind: .monstera, role: .green),
                FlowerSpec(kind: .eucalyptus, role: .green)
            ],
            backdrop: .clear, structure: .modernElegant,
            heroImage: "hero_sun",
            tagAnchor: StoredPoint(x: 257, y: 407)
        ),
        StylePreset(
            name: "宁静致远", meaning: "内心安定",
            subtitle: "单色系 · 绣球/鸢尾/桔梗/银莲花",
            vessel: .cobaltVase,
            flowers: [
                FlowerSpec(kind: .hydrangeaBlue, role: .focal),
                FlowerSpec(kind: .hydrangeaBlue, role: .focal),
                FlowerSpec(kind: .iris, role: .secondary),
                FlowerSpec(kind: .iris, role: .secondary),
                FlowerSpec(kind: .calla, role: .line),
                FlowerSpec(kind: .bellflower, role: .filler),
                FlowerSpec(kind: .bellflower, role: .filler),
                FlowerSpec(kind: .palmLeaf, role: .green)
            ],
            backdrop: .clear, structure: .monoTone,
            heroImage: "hero_calm",
            tagAnchor: StoredPoint(x: 248, y: 399)
        ),
        StylePreset(
            name: "鸿运当头", meaning: "吉星高照",
            subtitle: "岁朝主题 · 红掌/郁金香/玫瑰/尤加利",
            vessel: .terracottaVase,
            flowers: [
                FlowerSpec(kind: .anthurium, role: .focal),
                FlowerSpec(kind: .anthurium, role: .focal),
                FlowerSpec(kind: .gardenRose, role: .secondary),
                FlowerSpec(kind: .tulip, role: .secondary),
                FlowerSpec(kind: .tulip, role: .secondary),
                FlowerSpec(kind: .tulip, role: .line),
                FlowerSpec(kind: .carnation, role: .secondary),
                FlowerSpec(kind: .eucalyptus, role: .green),
                FlowerSpec(kind: .eucalyptus, role: .green)
            ],
            backdrop: .clear, structure: .seasonal,
            heroImage: "hero_red",
            tagAnchor: StoredPoint(x: 241, y: 413)
        ),
        StylePreset(
            name: "春风得意", meaning: "前程顺遂",
            subtitle: "法式松散 · 芍药/飞燕草/雏菊/腊梅",
            vessel: .kraftBouquet,
            flowers: [
                FlowerSpec(kind: .peony, role: .focal),
                FlowerSpec(kind: .lisianthus, role: .focal),
                FlowerSpec(kind: .daisy, role: .secondary),
                FlowerSpec(kind: .daisy, role: .secondary),
                FlowerSpec(kind: .delphinium, role: .line),
                FlowerSpec(kind: .waxflower, role: .filler),
                FlowerSpec(kind: .gypsophila, role: .filler),
                FlowerSpec(kind: .eucalyptus, role: .green)
            ],
            backdrop: .clear, structure: .frenchLoose,
            heroImage: "hero_spring",
            tagAnchor: StoredPoint(x: 154, y: 409)
        ),
        StylePreset(
            name: "岁月静好", meaning: "安然自若",
            subtitle: "日式留白 · 银莲花/鸢尾/满天星",
            vessel: .linenBouquet,
            flowers: [
                FlowerSpec(kind: .calla, role: .focal),
                FlowerSpec(kind: .calla, role: .focal),
                FlowerSpec(kind: .iris, role: .line),
                FlowerSpec(kind: .bellflower, role: .secondary),
                FlowerSpec(kind: .gypsophila, role: .filler),
                FlowerSpec(kind: .lily, role: .focal),
                FlowerSpec(kind: .palmLeaf, role: .green)
            ],
            backdrop: .clear, structure: .japaneseMinimal,
            heroImage: "hero_anran",
            tagAnchor: StoredPoint(x: 252, y: 415)
        )
    ]

    static func makeArrangement(from preset: StylePreset, size: WidgetSize = .medium,
                                level: WidgetLevelMode = .floating) -> Arrangement {
        Arrangement(
            name: preset.name,
            cardTitle: "今日花语",
            cardSubtitle: preset.meaning,
            showCard: true,
            vessel: preset.vessel,
            flowers: compose(preset.flowers, vessel: preset.vessel, style: preset.structure),
            styleName: preset.name,
            size: size,
            levelMode: level,
            backdrop: preset.backdrop,
            heroImage: preset.heroImage,
            tagAnchor: preset.tagAnchor
        )
    }

    // MARK: - 角色分层构图

    private struct StyleParams {
        var spread: Double       // 横向展开系数
        var height: Double       // 纵向拉伸系数
        var asym: Double         // 不对称偏置
        var gap: Double          // 花头间距系数（>1 留白更多）
        var focalY: ClosedRange<Double>
        var secY: ClosedRange<Double>
        var lineY: ClosedRange<Double>
        var fillY: ClosedRange<Double>
    }

    private static func styleParams(_ style: ArrangementStyle) -> StyleParams {
        switch style {
        case .frenchLoose:
            return StyleParams(spread: 1.08, height: 0.96, asym: 0.30, gap: 0.88,
                               focalY: 0.30...0.60, secY: 0.20...0.68, lineY: 0.82...1.26, fillY: 0.14...0.56)
        case .japaneseMinimal:
            return StyleParams(spread: 0.96, height: 1.06, asym: 0.48, gap: 1.02,
                               focalY: 0.34...0.58, secY: 0.24...0.58, lineY: 0.92...1.36, fillY: 0.16...0.46)
        case .modernElegant:
            return StyleParams(spread: 0.86, height: 0.88, asym: 0.10, gap: 0.86,
                               focalY: 0.30...0.58, secY: 0.24...0.64, lineY: 0.76...1.12, fillY: 0.16...0.52)
        case .cottage:
            return StyleParams(spread: 1.00, height: 0.88, asym: 0.18, gap: 0.74,
                               focalY: 0.28...0.56, secY: 0.22...0.66, lineY: 0.72...1.08, fillY: 0.12...0.58)
        case .symmetrical:
            return StyleParams(spread: 0.90, height: 0.84, asym: 0.00, gap: 0.82,
                               focalY: 0.30...0.56, secY: 0.24...0.62, lineY: 0.76...1.10, fillY: 0.16...0.52)
        case .linearArt:
            return StyleParams(spread: 0.74, height: 1.16, asym: 0.26, gap: 0.96,
                               focalY: 0.28...0.52, secY: 0.20...0.56, lineY: 0.95...1.40, fillY: 0.14...0.44)
        case .monoTone:
            return StyleParams(spread: 0.96, height: 0.94, asym: 0.14, gap: 0.90,
                               focalY: 0.30...0.60, secY: 0.24...0.66, lineY: 0.80...1.18, fillY: 0.16...0.54)
        case .seasonal:
            return StyleParams(spread: 1.02, height: 0.92, asym: 0.22, gap: 0.84,
                               focalY: 0.30...0.58, secY: 0.22...0.64, lineY: 0.80...1.20, fillY: 0.14...0.54)
        }
    }

    /// 轻盈、可互相穿插的花材（线性/填充/叶材），碰撞约束放宽
    private static func isAiry(_ kind: FlowerKind) -> Bool {
        switch kind {
        case .gypsophila, .chamomile, .daisy, .waxflower, .solidago, .statice,
             .eucalyptus, .fern, .palmLeaf, .monstera, .delphinium, .gladiolus,
             .orchid, .bellflower, .alstroemeria:
            return true
        default:
            return false
        }
    }

    /// 旧存档没有角色信息时按花材推断
    static func inferredRole(_ kind: FlowerKind) -> FlowerRole {
        switch kind {
        case .delphinium, .gladiolus, .solidago, .statice, .orchid, .alstroemeria, .iris, .calla:
            return .line
        case .gypsophila, .chamomile, .daisy, .waxflower, .bellflower:
            return .filler
        case .eucalyptus, .fern, .palmLeaf, .monstera:
            return .green
        case .peony, .gardenRose, .rose, .gerbera, .hydrangeaBlue, .hydrangea, .lily,
             .anthurium, .protea, .chrysBall, .tulip, .carnation:
            return .focal
        default:
            return .secondary
        }
    }

    /// 按花艺角色 + 风格几何生成构图
    static func compose(_ specs: [FlowerSpec], vessel: VesselKind,
                        style: ArrangementStyle = .modernElegant) -> [FlowerPlacement] {
        let seed = Int(Date().timeIntervalSince1970 * 1000) % 100000
        let p = styleParams(style)
        // 花束包装的纸筒很高，花必须从纸筒上沿伸出：抬高并压缩纵向分布
        let wrap = vessel.isBouquet
        let yBase = wrap ? 0.04 : 0.0
        let yScale = wrap ? 0.72 : 1.0
        var ri = 0
        func rnd() -> Double { ri += 1; return DrawUtils.deterministicRandom(seed + ri * 97) }
        func place(_ s: FlowerSpec, _ hx: Double, _ hy: Double, _ layer: Int,
                   _ scale: Double) -> FlowerPlacement {
            FlowerPlacement(kind: s.kind, variant: s.variant,
                            rootX: max(-0.4, min(0.4, hx * 0.14)),
                            headX: hx, headY: yBase + hy * yScale * p.height,
                            tilt: hx * 14, scale: scale, layer: layer)
        }

        let focal = specs.filter { $0.role == .focal }
        let secondary = specs.filter { $0.role == .secondary }
        let lines = specs.filter { $0.role == .line }
        let fillers = specs.filter { $0.role == .filler }
        let greens = specs.filter { $0.role == .green }

        var placed: [FlowerPlacement] = []

        // 1. 主花：视觉焦点，略低于中心、彼此轻叠
        if !focal.isEmpty {
            let n = focal.count
            for (i, s) in focal.enumerated() {
                let t = n == 1 ? (rnd() - 0.5) * 0.3 : Double(i) / Double(n - 1) - 0.5
                let hx = t * 0.66 + p.asym * 0.18 + (rnd() - 0.5) * 0.10
                let hy = p.focalY.lowerBound + (p.focalY.upperBound - p.focalY.lowerBound) * (0.25 + rnd() * 0.6)
                placed.append(place(s, hx, hy, 1, 1.0 + rnd() * 0.18))
            }
        }
        // 2. 配花：环绕主花外圈，高度略抬升
        if !secondary.isEmpty {
            let n = secondary.count
            for (i, s) in secondary.enumerated() {
                let t = n == 1 ? (rnd() - 0.5) : Double(i) / Double(n - 1) - 0.5
                let hx = (t >= 0 ? 1 : -1) * (0.52 + abs(t) * 0.8) + p.asym * 0.25 + (rnd() - 0.5) * 0.12
                let hy = p.secY.lowerBound + (p.secY.upperBound - p.secY.lowerBound) * (0.2 + rnd() * 0.65)
                placed.append(place(s, hx * p.spread, hy, 1, 0.84 + rnd() * 0.2))
            }
        }
        // 3. 线性花材：向上向外延伸轮廓，向不对称方向偏移
        if !lines.isEmpty {
            let n = lines.count
            for (i, s) in lines.enumerated() {
                let t = n == 1 ? 0.35 : Double(i) / Double(n - 1) - 0.5
                let hx = (t * 0.9 + p.asym * 0.7) * p.spread + (rnd() - 0.5) * 0.14
                let hy = p.lineY.lowerBound + (p.lineY.upperBound - p.lineY.lowerBound) * (0.15 + rnd() * 0.75)
                placed.append(place(s, hx, hy, 0, 0.9 + rnd() * 0.18))
            }
        }
        // 4. 填充花材：轻撒在主配花外围
        if !fillers.isEmpty {
            let n = fillers.count
            for (i, s) in fillers.enumerated() {
                let t = n == 1 ? (rnd() - 0.5) * 0.7 : Double(i) / Double(n - 1) - 0.5
                let hx = (t * 1.55 + p.asym * 0.3) * p.spread + (rnd() - 0.5) * 0.2
                let hy = p.fillY.lowerBound + (p.fillY.upperBound - p.fillY.lowerBound) * (0.15 + rnd() * 0.75)
                placed.append(place(s, hx, hy, 2, 0.7 + rnd() * 0.22))
            }
        }
        // 5. 叶材：与线性花材反向伸展，平衡构图、低垂出瓶沿
        if !greens.isEmpty {
            let n = greens.count
            for (i, s) in greens.enumerated() {
                let t = n == 1 ? -0.4 : Double(i) / Double(n - 1) - 0.5
                let hx = (t * 2.1 - p.asym * 0.9) * p.spread + (rnd() - 0.5) * 0.16
                let hy = 0.16 + rnd() * 0.5
                placed.append(place(s, hx, hy, 0, 0.86 + rnd() * 0.22))
            }
        }

        separateHeads(&placed, gap: p.gap, ux: Double(vessel.mouthHalfWidth) * 1.05)
        for i in placed.indices {
            placed[i].headX = max(-1.5, min(1.5, placed[i].headX))
            placed[i].headY = max(0.08, min(wrap ? 1.5 : 1.42, placed[i].headY))
            placed[i].tilt = placed[i].headX * 14
        }
        return placed
    }

    /// 花头碰撞分离：保证「留有呼吸空间」，轻盈花材允许穿插
    private static func separateHeads(_ list: inout [FlowerPlacement], gap: Double, ux: Double) {
        let uy = 195.0
        for _ in 0..<4 {
            var moved = false
            for i in 0..<list.count {
                for j in (i + 1)..<list.count {
                    let ri = Double(list[i].kind.baseRadius) * list[i].scale
                    let rj = Double(list[j].kind.baseRadius) * list[j].scale
                    let soft = (isAiry(list[i].kind) || isAiry(list[j].kind)) ? 0.6 : 1.0
                    let minD = (ri + rj) * gap * soft
                    let dx = (list[i].headX - list[j].headX) * ux
                    let dy = (list[i].headY - list[j].headY) * uy
                    let d = max(hypot(dx, dy), 0.01)
                    guard d < minD else { continue }
                    let push = (minD - d) / 2
                    let nx = dx / d, ny = dy / d
                    list[i].headX += nx / ux * push
                    list[j].headX -= nx / ux * push
                    list[i].headY += ny / uy * push
                    list[j].headY -= ny / uy * push
                    moved = true
                }
            }
            if !moved { break }
        }
    }

    private static func style(for arrangement: Arrangement) -> ArrangementStyle {
        presets.first { $0.name == arrangement.styleName }?.structure ?? .modernElegant
    }

    private static func specs(from arrangement: Arrangement) -> [FlowerSpec] {
        arrangement.flowers.map { FlowerSpec(kind: $0.kind, variant: $0.variant,
                                             role: inferredRole($0.kind)) }
    }

    /// 原地重排构图（保留花材与风格）
    static func reshuffle(_ arrangement: Arrangement) -> Arrangement {
        var copy = arrangement
        copy.flowers = compose(specs(from: arrangement), vessel: arrangement.vessel,
                               style: style(for: arrangement))
        return copy
    }

    /// 增添一支花后重新构图
    static func adding(_ flower: FlowerSpec, to arrangement: Arrangement) -> Arrangement {
        var copy = arrangement
        var specs = specs(from: arrangement)
        var f = flower
        if f.role == .secondary && specs.contains(where: { $0.role == .focal }) {
            f.role = inferredRole(flower.kind)
        }
        specs.append(f)
        if specs.count > 14 { specs.removeFirst() }
        copy.flowers = compose(specs, vessel: arrangement.vessel, style: style(for: arrangement))
        return copy
    }

    /// 随机灵感：沿用某个风格家族的花材与造型，保证配色与设计逻辑统一
    static func randomInspiration() -> Arrangement {
        let base = presets.randomElement()!
        var specs = base.flowers
        if Int.random(in: 0...1) == 1, let dup = specs.first(where: { $0.role == .focal }) {
            specs.append(dup)
        }
        let vessel = base.vessel
        let names = ["随手一束", "今日灵感", "窗边花事", "小小欢喜", "午后花束"]

        return Arrangement(
            name: names.randomElement()!,
            cardTitle: "今日花语",
            cardSubtitle: base.meaning,
            vessel: vessel,
            flowers: compose(specs, vessel: vessel, style: base.structure),
            styleName: "随机灵感",
            // 默认透明底；继承该风格的摄影级 hero 与吊牌锚点
            backdrop: .clear,
            heroImage: base.heroImage,
            tagAnchor: base.tagAnchor
        )
    }

    /// 更换容器，保留花材并重新适配瓶口
    static func changingVessel(_ arrangement: Arrangement, to vessel: VesselKind) -> Arrangement {
        var copy = arrangement
        copy.vessel = vessel
        copy.flowers = compose(specs(from: arrangement), vessel: vessel, style: style(for: arrangement))
        return copy
    }
}

// MARK: - 缩略图生成

enum ThumbnailFactory {
    private static var cache: [String: NSImage] = [:]

    static func flower(_ kind: FlowerKind, variant: Int = 0, size: CGSize = CGSize(width: 56, height: 56)) -> NSImage {
        let key = "p_\(kind.rawValue)_\(Int(size.width))"
        if let img = cache[key] { return img }
        let img = PhotoRenderer.makeThumbnail(PhotoRenderer.flowerAsset(for: kind), size: size)
        cache[key] = img
        return img
    }

    static func vessel(_ kind: VesselKind, size: CGSize = CGSize(width: 56, height: 72)) -> NSImage {
        let key = "pv_\(kind.rawValue)_\(Int(size.width))"
        if let img = cache[key] { return img }
        let img: NSImage
        if let asset = PhotoRenderer.vesselAsset(for: kind) {
            img = PhotoRenderer.makeThumbnail(asset, size: size)
        } else {
            img = NSImage(size: size)
            img.lockFocus()
            if let ctx = NSGraphicsContext.current?.cgContext {
                let s = min(size.width / 130, size.height / 230)
                ctx.translateBy(x: (size.width - 130 * s) / 2, y: (size.height - 230 * s) / 2)
                ctx.scaleBy(x: s, y: s)
                ctx.translateBy(x: -135, y: -290)
                VesselRenderer.draw(ctx, vessel: kind, mouth: kind.mouthPoint)
            }
            img.unlockFocus()
        }
        cache[key] = img
        return img
    }
}
