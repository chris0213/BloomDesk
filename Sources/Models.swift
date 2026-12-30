import Foundation
import AppKit

// MARK: - 花材种类

enum FlowerKind: String, Codable, CaseIterable, Identifiable {
    case rose
    case peony
    case tulip
    case delphinium
    case chamomile
    case sunflower
    case hydrangea
    case gypsophila
    case carnation
    case calla
    case lily
    case eucalyptus
    case fern
    case poppy
    // 2026-12 扩充：花店常见真花
    case gardenRose
    case carnationPink
    case hydrangeaBlue
    case gerbera
    case lisianthus
    case alstroemeria
    case iris
    case gladiolus
    case anthurium
    case orchid
    case protea
    case waxflower
    case chrysBall
    case daisy
    case bellflower
    case solidago
    case statice
    case monstera
    case palmLeaf

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .rose: return "珊瑚芍药"
        case .peony: return "粉芍药"
        case .tulip: return "红郁金香"
        case .delphinium: return "蓝飞燕草"
        case .chamomile: return "洋甘菊"
        case .sunflower: return "金槌花"
        case .hydrangea: return "洋牡丹"
        case .gypsophila: return "满天星"
        case .carnation: return "酒红大丽花"
        case .calla: return "紫银莲花"
        case .lily: return "香水百合"
        case .eucalyptus: return "尤加利"
        case .fern: return "尤加利"
        case .poppy: return "紫银莲花"
        case .gardenRose: return "红玫瑰"
        case .carnationPink: return "康乃馨"
        case .hydrangeaBlue: return "绣球"
        case .gerbera: return "非洲菊"
        case .lisianthus: return "洋桔梗"
        case .alstroemeria: return "六出花"
        case .iris: return "鸢尾"
        case .gladiolus: return "剑兰"
        case .anthurium: return "红掌"
        case .orchid: return "蝴蝶兰"
        case .protea: return "针垫花"
        case .waxflower: return "澳洲腊梅"
        case .chrysBall: return "乒乓菊"
        case .daisy: return "小雏菊"
        case .bellflower: return "桔梗"
        case .solidago: return "黄莺"
        case .statice: return "勿忘我"
        case .monstera: return "龟背叶"
        case .palmLeaf: return "散尾葵"
        }
    }

    /// 花材的花语（花店常用寓意，一句话）
    var language: String {
        FlowerLanguage.table[self]?.0 ?? "美好祝福"
    }

    /// 由该花材联想到的四字吊牌短语
    var suggestedTag: String {
        FlowerLanguage.table[self]?.1 ?? "花开吉祥"
    }

    var category: String {
        switch self {
        case .rose, .peony, .tulip, .carnation, .calla, .lily, .poppy,
             .gardenRose, .carnationPink, .gerbera, .lisianthus, .iris,
             .anthurium, .orchid, .protea, .bellflower:
            return "主花"
        case .delphinium, .sunflower, .hydrangea, .chamomile,
             .alstroemeria, .gladiolus, .waxflower, .chrysBall, .daisy,
             .solidago, .statice, .hydrangeaBlue:
            return "配花"
        case .gypsophila, .eucalyptus, .fern, .monstera, .palmLeaf:
            return "叶材"
        }
    }

    /// 花头在标准画布中的基准半径（pt）
    var baseRadius: CGFloat {
        switch self {
        case .rose: return 27
        case .peony: return 32
        case .tulip: return 22
        case .delphinium: return 15
        case .chamomile: return 16
        case .sunflower: return 29
        case .hydrangea: return 30
        case .gypsophila: return 18
        case .carnation: return 25
        case .calla: return 24
        case .lily: return 30
        case .eucalyptus: return 24
        case .fern: return 26
        case .poppy: return 25
        case .gardenRose: return 26
        case .carnationPink: return 28
        case .hydrangeaBlue: return 34
        case .gerbera: return 28
        case .lisianthus: return 26
        case .alstroemeria: return 24
        case .iris: return 26
        case .gladiolus: return 16
        case .anthurium: return 26
        case .orchid: return 18
        case .protea: return 28
        case .waxflower: return 14
        case .chrysBall: return 24
        case .daisy: return 16
        case .bellflower: return 20
        case .solidago: return 14
        case .statice: return 14
        case .monstera: return 30
        case .palmLeaf: return 26
        }
    }

    var stemColor: NSColor {
        switch self {
        case .eucalyptus: return NSColor(calibratedRed: 0.42, green: 0.54, blue: 0.49, alpha: 1)
        case .delphinium, .gypsophila: return NSColor(calibratedRed: 0.38, green: 0.52, blue: 0.34, alpha: 1)
        default: return NSColor(calibratedRed: 0.30, green: 0.47, blue: 0.29, alpha: 1)
        }
    }

    /// 每种花的精选色板（主色 / 深色 / 高光 / 花心）
    var palettes: [FlowerPalette] {
        switch self {
        case .rose:
            return [
                FlowerPalette("绯红", "#D6453C", "#9C2321", "#F28B7A", "#E8B56B"),
                FlowerPalette("珊瑚", "#E97A5C", "#B84C37", "#F8B49B", "#F0C57A"),
                FlowerPalette("浅粉", "#F1A9B0", "#C86E7C", "#FAD5D8", "#F2D28B"),
                FlowerPalette("奶白", "#F6EFE2", "#D7C9B2", "#FFFDF7", "#E6BE6A"),
                FlowerPalette("酒红", "#8E2632", "#57121D", "#C05B63", "#D9A460")
            ]
        case .peony:
            return [
                FlowerPalette("樱粉", "#F2A8B3", "#CC6B7E", "#FCD8DC", "#F0C86E"),
                FlowerPalette("杏桃", "#F4B38E", "#D4805B", "#FCD8BE", "#E9B96A"),
                FlowerPalette("乳白", "#F8F3E8", "#D8CDBB", "#FFFFFF", "#E8C070"),
                FlowerPalette("玫瑰红", "#C94154", "#8E2133", "#EA8290", "#EDC272")
            ]
        case .tulip:
            return [
                FlowerPalette("奶油黄", "#F4CF76", "#D8A343", "#FCE8AE", "#D79A3C"),
                FlowerPalette("珊瑚粉", "#EC8B82", "#C45B57", "#F9BEB5", "#D9A45A"),
                FlowerPalette("纯红", "#D33B39", "#9A2022", "#F0776D", "#E0B05B"),
                FlowerPalette("象牙白", "#F7F1E6", "#D8CBB8", "#FFFFFF", "#E3C478")
            ]
        case .delphinium:
            return [
                FlowerPalette("矢车菊蓝", "#3F68B8", "#274687", "#7A9BDD", "#F4E4A8"),
                FlowerPalette("雾紫", "#7B67B0", "#544284", "#B2A3DA", "#F2E3A6"),
                FlowerPalette("淡蓝", "#7FA6D8", "#5278AE", "#BBD2F0", "#F7EBC0")
            ]
        case .chamomile:
            return [
                FlowerPalette("白", "#FAF6EC", "#DED5C2", "#FFFFFF", "#E7B142"),
                FlowerPalette("浅黄", "#F7E7A8", "#D9BF6B", "#FFF5CF", "#D99B36")
            ]
        case .sunflower:
            return [
                FlowerPalette("金黄", "#F0B63C", "#C5831E", "#F9D573", "#6B4424"),
                FlowerPalette("琥珀", "#E08C38", "#AE5C1D", "#F3B96A", "#5C3A20")
            ]
        case .hydrangea:
            return [
                FlowerPalette("雾蓝", "#8FAED4", "#6284B0", "#C2D6ED", "#EDE9D8"),
                FlowerPalette("淡紫", "#B9A6CE", "#8B76A8", "#DCD1EA", "#EFE9D6"),
                FlowerPalette("豆绿", "#B9CFA6", "#8AA774", "#D9E7CC", "#EDE8D0")
            ]
        case .gypsophila:
            return [
                FlowerPalette("雪白", "#FAF8F2", "#E1DBCD", "#FFFFFF", "#E8DCA8")
            ]
        case .carnation:
            return [
                FlowerPalette("波尔多红", "#A62E3D", "#6E1824", "#D56772", "#E8C587"),
                FlowerPalette("蜜桃", "#EE9A85", "#C56B59", "#FAC4B1", "#EDC580"),
                FlowerPalette("柔粉", "#F0B4C0", "#C98090", "#FAD7DF", "#EBC884")
            ]
        case .calla:
            return [
                FlowerPalette("象牙", "#F8F4EA", "#D9CEBB", "#FFFFFF", "#E8B648"),
                FlowerPalette("墨绿", "#4E6E58", "#2F4A37", "#7E9B84", "#E5B247")
            ]
        case .lily:
            return [
                FlowerPalette("纯白", "#FAF6ED", "#DCD2C0", "#FFFFFF", "#D9A044"),
                FlowerPalette("粉百合", "#F2BEC4", "#CC8893", "#FBE0E2", "#D9A24B")
            ]
        case .eucalyptus:
            return [
                FlowerPalette("灰蓝绿", "#8FAFA0", "#688A7B", "#B8D0C4", "#8FAFA0"),
                FlowerPalette("橄榄绿", "#8AA672", "#658050", "#B2C79E", "#8AA672")
            ]
        case .fern:
            return [
                FlowerPalette("森绿", "#5E8A5A", "#3B6239", "#8AB384", "#5E8A5A")
            ]
        case .poppy:
            return [
                FlowerPalette("朱红", "#E35A3E", "#AB3322", "#F59477", "#3B2B26"),
                FlowerPalette("橙粉", "#EE8D6A", "#C55B3C", "#F9BEA2", "#3B2B26")
            ]
        case .gardenRose:
            return [
                FlowerPalette("正红", "#C22F35", "#7E1420", "#E8727A", "#E8B56B"),
                FlowerPalette("香槟", "#E8C9A8", "#C09A72", "#F7E6D2", "#D9A460")
            ]
        case .carnationPink:
            return [
                FlowerPalette("粉", "#EFA6B4", "#C77186", "#F9D2DB", "#EBC884"),
                FlowerPalette("红", "#D64550", "#96212E", "#EE8790", "#EBC884")
            ]
        case .hydrangeaBlue:
            return [
                FlowerPalette("天蓝", "#8FB8E4", "#5E88BC", "#C6DDF2", "#EDE9D8"),
                FlowerPalette("粉紫", "#D8A6D4", "#A876A6", "#EFD2EC", "#EDE9D8")
            ]
        case .gerbera:
            return [
                FlowerPalette("橙", "#E8762C", "#B04E14", "#F7B077", "#3B2B26"),
                FlowerPalette("红", "#D8392F", "#961C1A", "#EF7C6E", "#3B2B26")
            ]
        case .lisianthus:
            return [
                FlowerPalette("白", "#F6F1E6", "#D6CBB6", "#FFFFFF", "#E3C478"),
                FlowerPalette("淡紫", "#C4B2DC", "#9682B4", "#E0D6EE", "#E8D48A")
            ]
        case .alstroemeria:
            return [
                FlowerPalette("黄", "#EFC94C", "#C69A22", "#F8E5A0", "#7A5A24"),
                FlowerPalette("粉橙", "#F0A08C", "#C56B58", "#F9CBBB", "#7A5A24")
            ]
        case .iris:
            return [
                FlowerPalette("紫", "#6B4FA8", "#46317A", "#A48FD4", "#E8D48A")
            ]
        case .gladiolus:
            return [
                FlowerPalette("粉", "#EFA1B4", "#C56B80", "#F8CCD8", "#5B7A42")
            ]
        case .anthurium:
            return [
                FlowerPalette("红", "#C9302E", "#8E1416", "#EA7A70", "#F4D488")
            ]
        case .orchid:
            return [
                FlowerPalette("白", "#F8F4EC", "#D8CDBC", "#FFFFFF", "#E8B648")
            ]
        case .protea:
            return [
                FlowerPalette("粉", "#E88B96", "#BE5F6E", "#F5C2C9", "#3B2B26")
            ]
        case .waxflower:
            return [
                FlowerPalette("粉", "#E98FA0", "#C06074", "#F6C4CF", "#F0D080")
            ]
        case .chrysBall:
            return [
                FlowerPalette("绿", "#9DBE5E", "#6F9138", "#C8DD9A", "#9DBE5E")
            ]
        case .daisy:
            return [
                FlowerPalette("白", "#FAF8F0", "#DCD6C4", "#FFFFFF", "#E7B142")
            ]
        case .bellflower:
            return [
                FlowerPalette("紫蓝", "#8C7FD4", "#5F55A8", "#C0B8E8", "#EFE9D6")
            ]
        case .solidago:
            return [
                FlowerPalette("金黄", "#E8B62C", "#B98A14", "#F5D572", "#E8B62C")
            ]
        case .statice:
            return [
                FlowerPalette("紫", "#9A6FC4", "#6F4A98", "#C8AEE0", "#EFE9D6")
            ]
        case .monstera:
            return [
                FlowerPalette("森绿", "#4E8A50", "#2F6233", "#7FB382", "#4E8A50")
            ]
        case .palmLeaf:
            return [
                FlowerPalette("绿", "#5E9455", "#3C6B36", "#8CBF82", "#5E9455")
            ]
        }
    }
}

// MARK: - 花材花语与吊牌联想

enum FlowerLanguage {
    /// （花语一句话，四字吊牌短语）
    static let table: [FlowerKind: (String, String)] = [
        .rose: ("温柔的思念", "相思情长"),
        .peony: ("富贵与娇羞", "富贵温柔"),
        .tulip: ("热烈的告白", "爱意热烈"),
        .delphinium: ("轻盈与正义", "青云直上"),
        .chamomile: ("苦难中的力量", "坚韧安然"),
        .sunflower: ("永恒的幸福", "金玉满堂"),
        .hydrangea: ("富贵美满", "花开富贵"),
        .gypsophila: ("真心与欢喜", "满心欢喜"),
        .carnation: ("感激与华丽", "大吉大利"),
        .calla: ("期待与希望", "未来可期"),
        .lily: ("纯洁与美满", "百年好合"),
        .eucalyptus: ("恩赐与回忆", "平安顺遂"),
        .fern: ("生机与庇护", "枝叶扶疏"),
        .poppy: ("安慰与缅怀", "平安喜乐"),
        .gardenRose: ("炽热的爱", "爱意深长"),
        .carnationPink: ("感恩与温柔", "感念亲恩"),
        .hydrangeaBlue: ("团聚与美满", "团团圆圆"),
        .gerbera: ("阳光与坚毅", "向阳而生"),
        .lisianthus: ("真诚不变的爱", "真心如一"),
        .alstroemeria: ("友谊与健康", "喜乐安康"),
        .iris: ("光明与思念", "前程光明"),
        .gladiolus: ("节节高升", "步步高升"),
        .anthurium: ("热情与宏图", "鸿运当头"),
        .orchid: ("高洁与幸福", "幸福自来"),
        .protea: ("野性与胜利", "勇立潮头"),
        .waxflower: ("高洁坚贞", "傲骨迎寒"),
        .chrysBall: ("圆满长久", "圆圆满满"),
        .daisy: ("天真与希望", "天真烂漫"),
        .bellflower: ("永恒的爱", "矢志不渝"),
        .solidago: ("美好开端", "飞黄腾达"),
        .statice: ("永恒的情谊", "友谊长存"),
        .monstera: ("健康长寿", "长寿安康"),
        .palmLeaf: ("生机与腾达", "腾达向上"),
    ]
}

struct FlowerPalette: Codable, Identifiable, Equatable {
    var name: String
    var main: String
    var dark: String
    var light: String
    var center: String

    init(_ name: String, _ main: String, _ dark: String, _ light: String, _ center: String) {
        self.name = name
        self.main = main
        self.dark = dark
        self.light = light
        self.center = center
    }

    var id: String { name + main }

    func color(_ hex: String) -> NSColor {
        NSColor(hex: hex)
    }
    var mainColor: NSColor { color(main) }
    var darkColor: NSColor { color(dark) }
    var lightColor: NSColor { color(light) }
    var centerColor: NSColor { color(center) }
}

// MARK: - 容器

enum VesselKind: String, Codable, CaseIterable, Identifiable {
    case cobaltVase
    case terracottaVase
    case ivoryRibbedVase
    case glassVase
    case celadonVase
    case stoneCylinder
    case wovenBasket
    case kraftBouquet
    case linenBouquet
    case koreanBouquet
    case koreanPink
    case koreanSage

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cobaltVase: return "霁蓝釉瓶"
        case .terracottaVase: return "粗陶圆罐"
        case .ivoryRibbedVase: return "奶油竖纹瓶"
        case .glassVase: return "圆肚玻璃缸"
        case .celadonVase: return "青瓷玉壶春"
        case .stoneCylinder: return "洞石圆筒"
        case .wovenBasket: return "藤编提篮"
        case .kraftBouquet: return "牛皮纸花束"
        case .linenBouquet: return "法式亚麻花束"
        case .koreanBouquet: return "韩式柔雾花束"
        case .koreanPink: return "韩式粉雾花束"
        case .koreanSage: return "韩式绿雾花束"
        }
    }

    var isBouquet: Bool {
        switch self {
        case .kraftBouquet, .linenBouquet, .koreanBouquet, .koreanPink, .koreanSage:
            return true
        default:
            return false
        }
    }

    /// 瓶口中心在标准画布 (400 x 560) 中的坐标
    var mouthPoint: CGPoint {
        isBouquet ? CGPoint(x: 200, y: 300) : CGPoint(x: 200, y: 336)
    }

    /// 花材排布用的瓶口半宽（影响花束收拢幅度）
    var mouthHalfWidth: CGFloat {
        switch self {
        case .cobaltVase: return 34
        case .terracottaVase: return 38
        case .ivoryRibbedVase: return 36
        case .glassVase: return 40
        case .celadonVase: return 28
        case .stoneCylinder: return 30
        case .wovenBasket: return 52
        case .kraftBouquet: return 46
        case .linenBouquet: return 44
        case .koreanBouquet: return 50
        case .koreanPink, .koreanSage: return 50
        }
    }

    var bottomY: CGFloat {
        isBouquet ? 520 : 505
    }
}

// MARK: - 花枝排布

struct FlowerPlacement: Codable, Identifiable, Equatable {
    var id: UUID
    var kind: FlowerKind
    var variant: Int
    /// 花茎在瓶口内的落点，相对瓶口半宽 (-0.8 ... 0.8)
    var rootX: Double
    /// 花头横坐标，相对瓶口半宽 (-2.8 ... 2.8)
    var headX: Double
    /// 花头高于瓶口的距离，相对标准高度 230pt (0.15 ... 1.25)
    var headY: Double
    /// 花头倾斜角度（度）
    var tilt: Double
    /// 花头缩放
    var scale: Double
    /// 层次：0 后层 / 1 中层 / 2 前层
    var layer: Int
    /// 轻摆相位
    var phase: Double

    init(kind: FlowerKind, variant: Int = 0, rootX: Double, headX: Double,
         headY: Double, tilt: Double = 0, scale: Double = 1,
         layer: Int = 1, phase: Double = Double.random(in: 0...6.28)) {
        self.id = UUID()
        self.kind = kind
        self.variant = variant
        self.rootX = rootX
        self.headX = headX
        self.headY = headY
        self.tilt = tilt
        self.scale = scale
        self.layer = layer
        self.phase = phase
    }
}

// MARK: - 组件尺寸与层级

enum WidgetSize: String, Codable, CaseIterable, Identifiable {
    case small, medium, large

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .small: return "小"
        case .medium: return "中"
        case .large: return "大"
        }
    }

    var width: CGFloat {
        switch self {
        case .small: return 210
        case .medium: return 268
        case .large: return 340
        }
    }

    var height: CGFloat {
        switch self {
        case .small: return 294
        case .medium: return 376
        case .large: return 476
        }
    }
}

enum WidgetLevelMode: String, Codable, CaseIterable, Identifiable {
    case desktop
    case floating

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .desktop: return "贴合桌面"
        case .floating: return "悬浮置顶"
        }
    }
}

enum BackdropTone: String, Codable, CaseIterable, Identifiable {
    case clear
    case paper
    case warm
    case mist
    case sky

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .clear: return "透明"
        case .paper: return "纸白"
        case .warm: return "米杏"
        case .mist: return "浅灰"
        case .sky: return "淡蓝"
        }
    }

    var nsColor: NSColor? {
        switch self {
        case .clear: return nil
        case .paper: return NSColor(calibratedRed: 0.985, green: 0.980, blue: 0.965, alpha: 0.94)
        case .warm: return NSColor(calibratedRed: 0.965, green: 0.941, blue: 0.902, alpha: 0.94)
        case .mist: return NSColor(calibratedRed: 0.930, green: 0.930, blue: 0.922, alpha: 0.94)
        case .sky: return NSColor(calibratedRed: 0.906, green: 0.941, blue: 0.965, alpha: 0.94)
        }
    }
}

struct StoredPoint: Codable, Equatable {
    var x: Double
    var y: Double
}

// MARK: - 作品 / 桌面组件

struct Arrangement: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var cardTitle: String
    var cardSubtitle: String
    var showCard: Bool
    var vessel: VesselKind
    var flowers: [FlowerPlacement]
    var styleName: String
    var size: WidgetSize
    var levelMode: WidgetLevelMode
    var origin: StoredPoint?
    var backdrop: BackdropTone
    var swayEnabled: Bool
    var createdAt: Date
    /// 摄影级整图预设（AI 花艺场景图）；存在时组件直接展示整图 + 吊牌
    var heroImage: String?
    /// 吊牌挂孔在 400×560 画布上的位置（随整图构图标定）
    var tagAnchor: StoredPoint?
    /// 较长的附言：不显示在桌面吊牌上，仅用于导出的心意卡片
    var cardMessage: String?

    init(id: UUID = UUID(), name: String = "未命名花束", cardTitle: String = "For Mum",
         cardSubtitle: String = "just because", showCard: Bool = false,
         vessel: VesselKind = .cobaltVase, flowers: [FlowerPlacement] = [],
         styleName: String = "自定义", size: WidgetSize = .medium,
         levelMode: WidgetLevelMode = .desktop, origin: StoredPoint? = nil,
         backdrop: BackdropTone = .clear, swayEnabled: Bool = true,
         createdAt: Date = Date(), heroImage: String? = nil,
         tagAnchor: StoredPoint? = nil, cardMessage: String? = nil) {
        self.id = id
        self.name = name
        self.cardTitle = cardTitle
        self.cardSubtitle = cardSubtitle
        self.showCard = showCard
        self.vessel = vessel
        self.flowers = flowers
        self.styleName = styleName
        self.size = size
        self.levelMode = levelMode
        self.origin = origin
        self.backdrop = backdrop
        self.swayEnabled = swayEnabled
        self.createdAt = createdAt
        self.heroImage = heroImage
        self.tagAnchor = tagAnchor
        self.cardMessage = cardMessage
    }
}

// MARK: - NSColor 十六进制扩展

extension NSColor {
    convenience init(hex: String) {
        let s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var value: UInt64 = 0
        Scanner(string: s).scanHexInt64(&value)
        let r = CGFloat((value >> 16) & 0xFF) / 255.0
        let g = CGFloat((value >> 8) & 0xFF) / 255.0
        let b = CGFloat(value & 0xFF) / 255.0
        self.init(calibratedRed: r, green: g, blue: b, alpha: 1.0)
    }
}
