import Foundation
import AppKit
import CoreGraphics

// MARK: - 照片级花艺合成渲染器

private struct PhotoFlowerSpec {
    let asset: String
    let stemAsset: String?
    let headSize: CGSize
    let stemWidth: CGFloat
    let stemColor: NSColor
    let angle: CGFloat
    /// 整枝素材在原图中的花茎轴向相对「竖直向上」的旋转偏移（横向棕榈叶=90）
    var axisOffsetDeg: CGFloat = 0
    /// 茎根切口在素材图中的归一化锚点
    var anchor: CGPoint = CGPoint(x: 0.5, y: 1.0)
    /// 锚点到梢端的轴向长度占原图轴向边长的比例
    var axisLengthFraction: CGFloat = 1.0
}

private struct PhotoVesselSpec {
    let asset: String
    /// 真实瓶口/开口中心在抠图素材中的归一化锚点
    let mouthAnchor: CGPoint
    /// 容器在 400×560 画布中的渲染高度
    let targetHeight: CGFloat
    /// 花材排布收拢半宽（构图用，可比真实瓶口大）
    let spreadHalfWidth: CGFloat
    /// 真实瓶口半宽（瓶口暗影/遮挡用）
    let openingHalfWidth: CGFloat
    let rimColor: NSColor
    /// 吊牌挂孔在画布中的位置（nil 时按瓶口自动推算）
    var tagHole: CGPoint? = nil
    /// 是否在照片瓶口上再叠一层手绘陶瓷唇口（照片级素材通常不需要）
    var paintedRim: Bool = false
    /// 是否在瓶口画内凹暗影（照片自带深色内腔时可关）
    var mouthShadow: Bool = true
}

enum PhotoRenderer {
    static let canvasWidth: CGFloat = 400
    static let canvasHeight: CGFloat = 560

    private static var imageCache: [String: NSImage] = [:]

    private static func resourceURL(_ name: String) -> URL? {
        if let res = Bundle.main.resourceURL {
            let p = res.appendingPathComponent("Assets/png/\(name).png")
            if FileManager.default.fileExists(atPath: p.path) { return p }
        }
        // 开发/命令行探针回退：Sources/PhotoRenderer.swift -> ../Assets/png
        let dev = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appendingPathComponent("../Assets/png/\(name).png")
            .standardized
        return FileManager.default.fileExists(atPath: dev.path) ? dev : nil
    }

    private static func image(_ name: String) -> NSImage? {
        if let c = imageCache[name] { return c }
        guard let url = resourceURL(name),
              let src = NSImage(contentsOf: url) else { return nil }
        imageCache[name] = src
        return src
    }

    private static let flowers: [FlowerKind: PhotoFlowerSpec] = [
        .rose:       PhotoFlowerSpec(asset: "coral_peony", stemAsset: nil,
                                    headSize: CGSize(width: 96, height: 102), stemWidth: 3.2,
                                    stemColor: NSColor(hex: "#4E6B3A"), angle: 0),
        .peony:      PhotoFlowerSpec(asset: "pink_peony_open", stemAsset: nil,
                                    headSize: CGSize(width: 104, height: 100), stemWidth: 32,
                                    stemColor: NSColor(hex: "#56703B"), angle: 0),
        .tulip:      PhotoFlowerSpec(asset: "red_tulip_open", stemAsset: nil,
                                    headSize: CGSize(width: 84, height: 84), stemWidth: 34,
                                    stemColor: NSColor(hex: "#4C7033"), angle: 0),
        .delphinium: PhotoFlowerSpec(asset: "blue_delphinium", stemAsset: nil,
                                    headSize: CGSize(width: 62, height: 130), stemWidth: 22,
                                    stemColor: NSColor(hex: "#5B7A42"), angle: 0),
        .chamomile:  PhotoFlowerSpec(asset: "chamomile_head", stemAsset: nil,
                                    headSize: CGSize(width: 102, height: 92), stemWidth: 34,
                                    stemColor: NSColor(hex: "#5F7A40"), angle: 0),
        .sunflower:  PhotoFlowerSpec(asset: "craspedia_ball", stemAsset: nil,
                                    headSize: CGSize(width: 46, height: 46), stemWidth: 22,
                                    stemColor: NSColor(hex: "#5E7A3C"), angle: 0),
        .hydrangea:  PhotoFlowerSpec(asset: "white_ranunculus", stemAsset: nil,
                                    headSize: CGSize(width: 82, height: 86), stemWidth: 3.0,
                                    stemColor: NSColor(hex: "#537041"), angle: 0),
        .gypsophila: PhotoFlowerSpec(asset: "baby_breath", stemAsset: nil,
                                    headSize: CGSize(width: 96, height: 150), stemWidth: 2.6,
                                    stemColor: NSColor(hex: "#5C8A48"), angle: 0),
        .carnation:  PhotoFlowerSpec(asset: "burgundy_dahlia", stemAsset: nil,
                                    headSize: CGSize(width: 98, height: 106), stemWidth: 3.2,
                                    stemColor: NSColor(hex: "#4A6334"), angle: 0),
        .calla:      PhotoFlowerSpec(asset: "calla_lily", stemAsset: nil,
                                    headSize: CGSize(width: 100, height: 62), stemWidth: 3.0,
                                    stemColor: NSColor(hex: "#4B6836"), angle: 0),
        .eucalyptus: PhotoFlowerSpec(asset: "eucalyptus", stemAsset: nil,
                                    headSize: CGSize(width: 72, height: 158), stemWidth: 2.6,
                                    stemColor: NSColor(hex: "#6C8578"), angle: 0),
        // 兼容旧存档中已存在的花材类型
        .lily:       PhotoFlowerSpec(asset: "lily_oriental", stemAsset: nil,
                                    headSize: CGSize(width: 92, height: 88), stemWidth: 3.0,
                                    stemColor: NSColor(hex: "#537041"), angle: 0),
        .fern:       PhotoFlowerSpec(asset: "eucalyptus", stemAsset: nil,
                                    headSize: CGSize(width: 68, height: 150), stemWidth: 2.6,
                                    stemColor: NSColor(hex: "#6C8578"), angle: 0),
        .poppy:      PhotoFlowerSpec(asset: "purple_anemone", stemAsset: nil,
                                    headSize: CGSize(width: 88, height: 96), stemWidth: 3.0,
                                    stemColor: NSColor(hex: "#4B6836"), angle: 0),
        // 2026-12 扩充花材
        .gardenRose:    PhotoFlowerSpec(asset: "garden_rose", stemAsset: nil,
                                        headSize: CGSize(width: 88, height: 86), stemWidth: 3.2,
                                        stemColor: NSColor(hex: "#4A6334"), angle: 0),
        .carnationPink: PhotoFlowerSpec(asset: "carnation", stemAsset: nil,
                                        headSize: CGSize(width: 92, height: 86), stemWidth: 3.2,
                                        stemColor: NSColor(hex: "#4E6B3A"), angle: 0),
        .hydrangeaBlue: PhotoFlowerSpec(asset: "hydrangea", stemAsset: nil,
                                        headSize: CGSize(width: 108, height: 110), stemWidth: 3.4,
                                        stemColor: NSColor(hex: "#537041"), angle: 0),
        .gerbera:       PhotoFlowerSpec(asset: "gerbera", stemAsset: nil,
                                        headSize: CGSize(width: 92, height: 90), stemWidth: 3.2,
                                        stemColor: NSColor(hex: "#4C7033"), angle: 0),
        .lisianthus:    PhotoFlowerSpec(asset: "lisianthus", stemAsset: nil,
                                        headSize: CGSize(width: 84, height: 82), stemWidth: 3.0,
                                        stemColor: NSColor(hex: "#4E6B3A"), angle: 0),
        .alstroemeria:  PhotoFlowerSpec(asset: "alstroemeria", stemAsset: nil,
                                        headSize: CGSize(width: 82, height: 86), stemWidth: 3.0,
                                        stemColor: NSColor(hex: "#537041"), angle: 0),
        .iris:          PhotoFlowerSpec(asset: "iris", stemAsset: nil,
                                        headSize: CGSize(width: 80, height: 88), stemWidth: 3.4,
                                        stemColor: NSColor(hex: "#4A6334"), angle: 0),
        .gladiolus:     PhotoFlowerSpec(asset: "gladiolus", stemAsset: nil,
                                        headSize: CGSize(width: 64, height: 190), stemWidth: 3.4,
                                        stemColor: NSColor(hex: "#5B7A42"), angle: 0),
        .anthurium:     PhotoFlowerSpec(asset: "anthurium", stemAsset: nil,
                                        headSize: CGSize(width: 92, height: 78), stemWidth: 3.4,
                                        stemColor: NSColor(hex: "#4A6334"), angle: 0),
        .orchid:        PhotoFlowerSpec(asset: "orchid", stemAsset: nil,
                                        headSize: CGSize(width: 120, height: 150), stemWidth: 3.0,
                                        stemColor: NSColor(hex: "#5B7A42"), angle: 0),
        .protea:        PhotoFlowerSpec(asset: "protea", stemAsset: nil,
                                        headSize: CGSize(width: 92, height: 90), stemWidth: 3.4,
                                        stemColor: NSColor(hex: "#4A6334"), angle: 0),
        .waxflower:     PhotoFlowerSpec(asset: "waxflower", stemAsset: nil,
                                        headSize: CGSize(width: 84, height: 120), stemWidth: 2.6,
                                        stemColor: NSColor(hex: "#6B7A3E"), angle: 0),
        .chrysBall:     PhotoFlowerSpec(asset: "chrys_ball", stemAsset: nil,
                                        headSize: CGSize(width: 78, height: 78), stemWidth: 3.0,
                                        stemColor: NSColor(hex: "#4E6B3A"), angle: 0),
        .daisy:         PhotoFlowerSpec(asset: "daisy", stemAsset: nil,
                                        headSize: CGSize(width: 66, height: 68), stemWidth: 2.8,
                                        stemColor: NSColor(hex: "#5F7A40"), angle: 0),
        .bellflower:    PhotoFlowerSpec(asset: "bellflower", stemAsset: nil,
                                        headSize: CGSize(width: 74, height: 74), stemWidth: 3.0,
                                        stemColor: NSColor(hex: "#537041"), angle: 0),
        .solidago:      PhotoFlowerSpec(asset: "solidago", stemAsset: nil,
                                        headSize: CGSize(width: 96, height: 180), stemWidth: 2.8,
                                        stemColor: NSColor(hex: "#5E7A3C"), angle: 0),
        .statice:       PhotoFlowerSpec(asset: "statice", stemAsset: nil,
                                        headSize: CGSize(width: 96, height: 170), stemWidth: 2.6,
                                        stemColor: NSColor(hex: "#6C8578"), angle: 0),
        .monstera:      PhotoFlowerSpec(asset: "monstera_leaf", stemAsset: nil,
                                        headSize: CGSize(width: 104, height: 118), stemWidth: 3.4,
                                        stemColor: NSColor(hex: "#3C6B36"), angle: 0),
        .palmLeaf:      PhotoFlowerSpec(asset: "palm_leaf", stemAsset: nil,
                                        headSize: CGSize(width: 120, height: 90), stemWidth: 3.0,
                                        stemColor: NSColor(hex: "#3C6B36"), angle: 0,
                                        axisOffsetDeg: 90,
                                        anchor: CGPoint(x: 1.0, y: 0.5),
                                        axisLengthFraction: 0.97),
    ]

    /// 整枝形态的花材（带自身茎叶），像尤加利一样从瓶口整枝伸出绘制
    private static let branchKinds: Set<FlowerKind> = [
        .eucalyptus, .fern, .delphinium,
        .gladiolus, .orchid, .solidago, .statice, .palmLeaf, .gypsophila, .waxflower
    ]

    private static let vessels: [VesselKind: PhotoVesselSpec] = [
        // 花器（照片级抠图，锚点按各素材实际瓶口标定）
        .cobaltVase:       PhotoVesselSpec(asset: "cobalt_vase",
                                           mouthAnchor: CGPoint(x: 0.50, y: 0.075),
                                           targetHeight: 188, spreadHalfWidth: 34, openingHalfWidth: 14,
                                           rimColor: NSColor(hex: "#10367C"),
                                           tagHole: CGPoint(x: 224, y: 352)),
        .terracottaVase:   PhotoVesselSpec(asset: "terracotta_vase",
                                           mouthAnchor: CGPoint(x: 0.50, y: 0.105),
                                           targetHeight: 194, spreadHalfWidth: 38, openingHalfWidth: 24,
                                           rimColor: NSColor(hex: "#A6653D"),
                                           tagHole: CGPoint(x: 234, y: 355)),
        .ivoryRibbedVase:  PhotoVesselSpec(asset: "ivory_ribbed_vase",
                                           mouthAnchor: CGPoint(x: 0.50, y: 0.10),
                                           targetHeight: 193, spreadHalfWidth: 36, openingHalfWidth: 18,
                                           rimColor: NSColor(hex: "#E4DCC9"),
                                           tagHole: CGPoint(x: 232, y: 352)),
        .glassVase:        PhotoVesselSpec(asset: "glass_vase",
                                           mouthAnchor: CGPoint(x: 0.50, y: 0.135),
                                           targetHeight: 201, spreadHalfWidth: 40, openingHalfWidth: 46,
                                           rimColor: NSColor(hex: "#B9CDD6"),
                                           tagHole: CGPoint(x: 246, y: 358)),
        .celadonVase:      PhotoVesselSpec(asset: "celadon_vase",
                                           mouthAnchor: CGPoint(x: 0.50, y: 0.035),
                                           targetHeight: 180, spreadHalfWidth: 28, openingHalfWidth: 10,
                                           rimColor: NSColor(hex: "#A9CDB4"),
                                           tagHole: CGPoint(x: 228, y: 352)),
        .stoneCylinder:    PhotoVesselSpec(asset: "stone_cylinder",
                                           mouthAnchor: CGPoint(x: 0.50, y: 0.045),
                                           targetHeight: 182, spreadHalfWidth: 30, openingHalfWidth: 17,
                                           rimColor: NSColor(hex: "#D4C7B2"),
                                           tagHole: CGPoint(x: 232, y: 350)),
        .wovenBasket:      PhotoVesselSpec(asset: "woven_basket",
                                           mouthAnchor: CGPoint(x: 0.50, y: 0.47),
                                           targetHeight: 328, spreadHalfWidth: 52, openingHalfWidth: 44,
                                           rimColor: NSColor(hex: "#CFA776"),
                                           tagHole: CGPoint(x: 292, y: 356),
                                           mouthShadow: false),
        // 花束包装
        .kraftBouquet:     PhotoVesselSpec(asset: "kraft_paper",
                                           mouthAnchor: CGPoint(x: 0.50, y: 0.285),
                                           targetHeight: 322, spreadHalfWidth: 46, openingHalfWidth: 34,
                                           rimColor: NSColor(hex: "#C39B6E"),
                                           tagHole: CGPoint(x: 240, y: 326)),
        .linenBouquet:     PhotoVesselSpec(asset: "linen_wrap",
                                           mouthAnchor: CGPoint(x: 0.50, y: 0.16),
                                           targetHeight: 274, spreadHalfWidth: 44, openingHalfWidth: 26,
                                           rimColor: NSColor(hex: "#D8C7AC"),
                                           tagHole: CGPoint(x: 246, y: 326)),
        .koreanBouquet:    PhotoVesselSpec(asset: "korean_wrap",
                                           mouthAnchor: CGPoint(x: 0.50, y: 0.20),
                                           targetHeight: 288, spreadHalfWidth: 50, openingHalfWidth: 48,
                                           rimColor: NSColor(hex: "#EADFC8"),
                                           tagHole: CGPoint(x: 262, y: 330)),
        .koreanPink:       PhotoVesselSpec(asset: "korean_pink",
                                           mouthAnchor: CGPoint(x: 0.50, y: 0.20),
                                           targetHeight: 288, spreadHalfWidth: 50, openingHalfWidth: 48,
                                           rimColor: NSColor(hex: "#D8A7B1"),
                                           tagHole: CGPoint(x: 262, y: 330)),
        .koreanSage:       PhotoVesselSpec(asset: "korean_sage",
                                           mouthAnchor: CGPoint(x: 0.50, y: 0.20),
                                           targetHeight: 288, spreadHalfWidth: 50, openingHalfWidth: 48,
                                           rimColor: NSColor(hex: "#A9B79A"),
                                           tagHole: CGPoint(x: 262, y: 330)),
    ]

    static func flowerAsset(for kind: FlowerKind) -> String {
        flowers[kind]?.asset ?? "coral_peony"
    }

    static func vesselAsset(for vessel: VesselKind) -> String? {
        vessels[vessel]?.asset
    }

    static func makeThumbnail(_ asset: String, size: CGSize) -> NSImage {
        let out = NSImage(size: size)
        guard let src = image(asset) else { return out }
        let imgW = src.size.width, imgH = src.size.height
        let s = min((size.width - 6) / imgW, (size.height - 6) / imgH)
        let w = imgW * s, h = imgH * s
        let r = CGRect(x: (size.width - w) / 2, y: (size.height - h) / 2, width: w, height: h)
        out.lockFocus()
        src.draw(in: r)
        out.unlockFocus()
        return out
    }

    private static func drawImage(_ name: String, center: CGPoint, size: CGSize,
                                  rotation: CGFloat = 0, alpha: CGFloat = 1, in ctx: CGContext) {
        guard let img = image(name) else { return }
        ctx.saveGState()
        ctx.setAlpha(alpha)
        ctx.translateBy(x: center.x, y: center.y)
        if rotation != 0 { ctx.rotate(by: rotation) }
        img.draw(in: CGRect(x: -size.width / 2, y: -size.height / 2,
                            width: size.width, height: size.height))
        ctx.restoreGState()
    }

    static func draw(_ arrangement: Arrangement, in ctx: CGContext,
                     targetSize: CGSize, sway: CGFloat = 0) {
        let scale = min(targetSize.width / canvasWidth, targetSize.height / canvasHeight)
        let offsetX = (targetSize.width - canvasWidth * scale) / 2
        let offsetY = (targetSize.height - canvasHeight * scale) / 2

        ctx.saveGState()
        ctx.translateBy(x: offsetX, y: offsetY)
        ctx.scaleBy(x: scale, y: scale)

        // 摄影级整图预设：AI 花艺场景图铺满画布，只叠加代码手绘牛皮纸吊牌
        if let hero = arrangement.heroImage, let heroImg = image(hero) {
            drawHero(heroImg, arrangement: arrangement, in: ctx)
            ctx.restoreGState()
            return
        }

        // 背景：摄影棚渐变（上亮下稳），不再是死板单色
        if let tone = arrangement.backdrop.nsColor {
            ctx.setFillColor(tone.cgColor)
            ctx.fill(CGRect(x: 0, y: 0, width: canvasWidth, height: canvasHeight))
            if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [
                NSColor.white.withAlphaComponent(0.07).cgColor,
                NSColor.black.withAlphaComponent(0.045).cgColor
            ] as CFArray, locations: [0, 1]) {
                ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: 0),
                                       end: CGPoint(x: 0, y: canvasHeight), options: [])
            }
        }

        let mouth = arrangement.vessel.mouthPoint
        let vSpec = vessels[arrangement.vessel]
        let half = vSpec?.spreadHalfWidth ?? arrangement.vessel.mouthHalfWidth
        let openHalf = vSpec?.openingHalfWidth ?? half

        // 底部接地阴影：大范围软影 + 贴瓶底紧影，物体真正「落」在桌面上
        DrawUtils.softShadow(ctx, center: CGPoint(x: 200, y: arrangement.vessel.bottomY + 9),
                             rx: arrangement.vessel.isBouquet ? 66 : 62, ry: 12, alpha: 0.13)
        DrawUtils.softShadow(ctx, center: CGPoint(x: 200, y: arrangement.vessel.bottomY + 4),
                             rx: arrangement.vessel.isBouquet ? 40 : 36, ry: 7, alpha: 0.20)

        // 1. 花瓶（照片素材或矢量回退）
        if let vs = vSpec, let img = image(vs.asset) {
            let h = vs.targetHeight
            let w = h * img.size.width / img.size.height
            let x = mouth.x - vs.mouthAnchor.x * w
            let y = mouth.y - vs.mouthAnchor.y * h
            img.draw(in: CGRect(x: x, y: y, width: w, height: h))
        } else {
            VesselRenderer.draw(ctx, vessel: arrangement.vessel, mouth: mouth)
        }

        // 花束包装：裁剪线收在真实开口处（锚点已对准素材的开口中心）
        let isWrap = arrangement.vessel.isBouquet
        let clipY: CGFloat = mouth.y + 3

        // 2. 瓶口内部暗影（茎从暗处长出）；花束包装与自带内腔的照片花器跳过
        if !isWrap, vSpec?.mouthShadow ?? true {
            ctx.saveGState()
            ctx.setFillColor(NSColor(calibratedWhite: 0.05, alpha: 0.30).cgColor)
            ctx.beginPath()
            ctx.addEllipse(in: CGRect(x: mouth.x - openHalf * 0.82, y: mouth.y - 3,
                                      width: openHalf * 1.64, height: 9))
            ctx.fillPath()
            ctx.restoreGState()
        }

        // 3. 按层绘制花枝：茎先、花头后；所有茎底都收束到伸出线内
        let stemBase = CGPoint(x: mouth.x, y: mouth.y + 8)
        // 已有真实叶材（整枝叶或龟背竹）时，不再给每根茎叠加程序小叶
        let hasFoliage = arrangement.flowers.contains {
            branchKinds.contains($0.kind) || $0.kind == .monstera
        }
        for layer in [0, 1, 2] {
            let items = arrangement.flowers.enumerated().filter { $0.element.layer == layer }
            for (_, f) in items {
                drawBranch(f, mouth: mouth, stemBase: stemBase, half: half,
                           sway: sway, clipY: clipY, showStemLeaf: !hasFoliage, in: ctx)
            }
        }

        // 4. 瓶口前缘遮挡：盖住所有茎底，形成真实插合（花束包装/照片花器跳过，照片自带唇口）
        if !isWrap {
            drawRimFront(ctx, mouth: mouth, half: openHalf, vSpec: vSpec, vessel: arrangement.vessel)
        }

        // 5. 瓶口处补几片自然伸出的真叶，柔化花与瓶的衔接（花束包装跳过）
        if !isWrap {
            drawCollarLeaves(ctx, mouth: mouth, half: half, arrangement: arrangement, sway: sway)
        }

        // 5.5 摄影棚收尾：仅在有实色背景时叠加窗光/暗角。
        // 透明模式下这些全屏渐变会变成蒙在用户壁纸上的「假背景」，必须跳过。
        if arrangement.backdrop.nsColor != nil {
            drawStudioFinish(ctx)
        }

        // 6. 牛皮纸竖排吊牌（「花笺」）：统一的寓意载体，摄影款与自定义款一致
        let tagText = arrangement.cardSubtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !tagText.isEmpty {
            let hole = vSpec?.tagHole ?? CGPoint(x: mouth.x + half * 0.92, y: mouth.y + 12)
            drawHangTag(ctx, tie: CGPoint(x: hole.x - 12, y: hole.y - 22),
                        hole: hole, text: tagText)
        }

        ctx.restoreGState()
    }

    /// 摄影棚收尾光效：左上柔和窗光 + 四周轻暗角，让不同来源的素材处于同一光线里
    private static func drawStudioFinish(_ ctx: CGContext) {
        ctx.saveGState()
        ctx.setBlendMode(.normal)
        // 左上窗光
        if let glow = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [
            NSColor.white.withAlphaComponent(0.10).cgColor,
            NSColor.white.withAlphaComponent(0.0).cgColor
        ] as CFArray, locations: [0, 1]) {
            ctx.drawRadialGradient(glow,
                                   startCenter: CGPoint(x: 120, y: 90), startRadius: 8,
                                   endCenter: CGPoint(x: 150, y: 170), endRadius: 380,
                                   options: [])
        }
        // 轻暗角
        if let vignette = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [
            NSColor.black.withAlphaComponent(0.0).cgColor,
            NSColor.black.withAlphaComponent(0.075).cgColor
        ] as CFArray, locations: [0.58, 1.0]) {
            ctx.drawRadialGradient(vignette,
                                   startCenter: CGPoint(x: 200, y: 268), startRadius: 120,
                                   endCenter: CGPoint(x: 200, y: 268), endRadius: 340,
                                   options: [.drawsAfterEndLocation])
        }
        ctx.restoreGState()
    }

    // MARK: - 摄影级整图 + 牛皮纸吊牌

    private static func drawHero(_ img: NSImage, arrangement: Arrangement, in ctx: CGContext) {
        // 抠图主体等比适配：最大 384×548，底边对齐 556（与抠图/锚点脚本同一规则）
        let iw = img.size.width, ih = img.size.height
        let s = min(384 / iw, 548 / ih)
        let dw = iw * s, dh = ih * s
        let dx = (canvasWidth - dw) / 2
        let dy: CGFloat = 556 - dh

        // 轻落地阴影（透明桌面上给主体一个落点，不是背景）
        DrawUtils.softShadow(ctx, center: CGPoint(x: 200, y: 552),
                             rx: dw * 0.30, ry: 9, alpha: 0.18)

        img.draw(in: CGRect(x: dx, y: dy, width: dw, height: dh))

        // 吊牌挂孔锚点：优先用该整图标定的画布位置，否则用玻璃缸口右沿默认值
        let hole = arrangement.tagAnchor.map { CGPoint(x: $0.x, y: $0.y) }
            ?? CGPoint(x: 252, y: 415)
        // 绳结固定点（瓶口/罐口右沿）
        let tie = CGPoint(x: hole.x - 12, y: hole.y - 22)
        drawHangTag(ctx, tie: tie, hole: hole, text: arrangement.cardSubtitle)
    }

    /// 瓶口麻绳 + 牛皮纸竖排寓意吊牌（「花笺」的实体化）
    private static func drawHangTag(_ ctx: CGContext, tie: CGPoint, hole: CGPoint, text: String) {
        // 1. 麻绳：从瓶口绳结到吊牌孔的自然弧线
        ctx.saveGState()
        ctx.setStrokeColor(NSColor(hex: "#8A6A42").withAlphaComponent(0.95).cgColor)
        ctx.setLineWidth(1.4)
        ctx.setLineCap(.round)
        ctx.beginPath()
        ctx.move(to: tie)
        ctx.addQuadCurve(to: hole,
                         control: CGPoint(x: (tie.x + hole.x) / 2 + 3,
                                          y: (tie.y + hole.y) / 2 + 4))
        ctx.strokePath()
        // 瓶口绳结
        ctx.setFillColor(NSColor(hex: "#7A5A34").cgColor)
        ctx.fillEllipse(in: CGRect(x: tie.x - 2.2, y: tie.y - 2.2, width: 4.4, height: 4.4))
        // 绳结绕口沿的一小段弧
        ctx.setStrokeColor(NSColor(hex: "#8A6A42").withAlphaComponent(0.8).cgColor)
        ctx.setLineWidth(1.1)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: tie.x - 9, y: tie.y - 1.5))
        ctx.addQuadCurve(to: CGPoint(x: tie.x + 2, y: tie.y),
                         control: CGPoint(x: tie.x - 4, y: tie.y + 3.5))
        ctx.strokePath()
        ctx.restoreGState()

        // 2. 吊牌本体（绕挂孔轻微倾斜）
        let tagW: CGFloat = 46, tagH: CGFloat = 96
        ctx.saveGState()
        ctx.translateBy(x: hole.x, y: hole.y)
        ctx.rotate(by: -0.09)

        let tagRect = CGRect(x: -tagW / 2, y: -8, width: tagW, height: tagH)
        let path = NSBezierPath(roundedRect: tagRect, xRadius: 5, yRadius: 5)
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: 2.5), blur: 5,
                      color: NSColor.black.withAlphaComponent(0.32).cgColor)
        NSColor(hex: "#E7D3A8").setFill()
        path.fill()
        ctx.restoreGState()

        // 牛皮纸纵向渐变
        ctx.saveGState()
        path.addClip()
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [
            NSColor(hex: "#F2E4C2").cgColor, NSColor(hex: "#D8BF91").cgColor
        ] as CFArray, locations: [0, 1]) {
            ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: -8),
                                   end: CGPoint(x: 0, y: tagH - 8), options: [])
        }
        // 纸面细颗粒（确定性散点，不用横线以免像作业本）
        ctx.setFillColor(NSColor(hex: "#8A6A42").withAlphaComponent(0.10).cgColor)
        for i in 0..<26 {
            let px = -tagW / 2 + 5 + CGFloat((i * 37) % Int(tagW - 10))
            let py = -4 + CGFloat((i * 53) % Int(tagH - 8))
            ctx.fillEllipse(in: CGRect(x: px, y: py, width: 0.9, height: 0.9))
        }
        ctx.restoreGState()

        NSColor(hex: "#A9885A").withAlphaComponent(0.85).setStroke()
        path.lineWidth = 0.9
        path.stroke()

        // 3. 挂孔金属气眼
        ctx.setFillColor(NSColor(hex: "#9C7C4E").cgColor)
        ctx.fillEllipse(in: CGRect(x: -3.1, y: -3.1, width: 6.2, height: 6.2))
        ctx.setFillColor(NSColor(hex: "#5C4527").cgColor)
        ctx.fillEllipse(in: CGRect(x: -1.5, y: -1.5, width: 3.0, height: 3.0))

        // 4. 竖排寓意文字（手札/翩翩手感字体，兜底苹方）
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let cjk = cleaned.unicodeScalars.contains { $0.value >= 0x4E00 && $0.value <= 0x9FFF }
        if cjk {
            // 必须用简体中文字形：HanziPen 系列是日文异体，会把简体字显示成错字
            let font = NSFont(name: "Songti SC Regular", size: 17)
                ?? NSFont(name: "STSong", size: 17)
                ?? NSFont.systemFont(ofSize: 16, weight: .regular)
            let chars = Array(cleaned)
            // 竖排均匀分布在挂孔下方，末字与牌底保留安全边距
            let topY: CGFloat = 11
            let bottomY: CGFloat = tagH - 12   // = 84
            let n = max(chars.count, 1)
            let step = min(font.pointSize + 0.5, (bottomY - topY) / CGFloat(n))
            let para = NSMutableParagraphStyle()
            para.alignment = .center
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: NSColor(hex: "#4A3520"),
                .paragraphStyle: para
            ]
            for (i, ch) in chars.enumerated() {
                let y = topY + CGFloat(i) * step
                String(ch).draw(in: CGRect(x: -tagW / 2, y: y, width: tagW, height: step + 3),
                                withAttributes: attrs)
            }
        } else {
            // 非中文：居中两行小字
            let font = NSFont(name: "SnellRoundhand-Bold", size: 15)
                ?? NSFont.systemFont(ofSize: 12, weight: .semibold)
            let para = NSMutableParagraphStyle()
            para.alignment = .center
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: NSColor(hex: "#5B4326"),
                .paragraphStyle: para
            ]
            cleaned.draw(in: CGRect(x: -tagW / 2 + 3, y: 20, width: tagW - 6, height: tagH - 26),
                         withAttributes: attrs)
        }
        ctx.restoreGState()
    }

    private static func drawBranch(_ f: FlowerPlacement, mouth: CGPoint,
                                   stemBase: CGPoint, half: CGFloat,
                                   sway: CGFloat, clipY: CGFloat,
                                   showStemLeaf: Bool, in ctx: CGContext) {
        guard let spec = flowers[f.kind] else { return }
        let s = CGFloat(f.scale)
        let swayOffset = sin(sway + f.phase) * 2.2 * CGFloat(f.headY)
        let head = CGPoint(
            x: mouth.x + CGFloat(f.headX) * half * 1.05 + swayOffset,
            y: mouth.y - CGFloat(f.headY) * 195
        )
        // 茎在瓶口处紧密收拢，向上自然发散
        let root = CGPoint(x: stemBase.x + CGFloat(f.rootX) * half * 0.30, y: stemBase.y)
        let tilt = CGFloat(f.tilt) * .pi / 180
        let dx = head.x - root.x
        let dy = head.y - root.y
        let lean = atan2(dx, -dy) * 0.55 + tilt * 0.35 + swayOffset * 0.004

        let headW = spec.headSize.width * s
        let headH = spec.headSize.height * s

        // 茎段统一裁剪在伸出线以上（花瓶=瓶口线，花束=纸筒上沿），避免画到容器表面
        ctx.saveGState()
        ctx.clip(to: CGRect(x: -40, y: -40, width: canvasWidth + 80, height: clipY + 40))

        if let stemAsset = spec.stemAsset {
            // 真实茎段：从瓶口内拉伸到花头下方
            let stemEnd = CGPoint(x: head.x - dx * 0.04, y: head.y + headH * 0.34)
            let len = hypot(stemEnd.x - root.x, stemEnd.y - root.y)
            let angle = atan2(stemEnd.x - root.x, stemEnd.y - root.y)
            let center = CGPoint(x: (root.x + stemEnd.x) / 2, y: (root.y + stemEnd.y) / 2)
            drawImage(stemAsset, center: center,
                      size: CGSize(width: spec.stemWidth * s, height: len + 10),
                      rotation: angle, in: ctx)
        } else if branchKinds.contains(f.kind), let sprite = image(spec.asset) {
            // 整枝带茎素材（尤加利、满天星、棕榈叶等）：保持原图宽高比，
            // 茎根锚定在瓶口，整枝沿茎轴方向自然伸展到花头位置
            let D = max(24, root.y - head.y)
            let targetLen = D + headH * 0.42
            let axisPx: CGFloat = abs(spec.axisOffsetDeg) > 45
                ? sprite.size.width * spec.axisLengthFraction
                : sprite.size.height * spec.axisLengthFraction
            let k = targetLen / max(1, axisPx)
            let drawW = sprite.size.width * k
            let drawH = sprite.size.height * k
            let beta = atan2(dx, D)
            let rot = beta + spec.axisOffsetDeg * .pi / 180
            // 复用函数开头的 clip 保存态：变换后在 return 前统一 restore
            ctx.translateBy(x: root.x, y: root.y)
            ctx.rotate(by: rot)
            // 让素材中的茎根锚点恰好落在瓶口 root
            let r = CGRect(x: -spec.anchor.x * drawW, y: -spec.anchor.y * drawH,
                           width: drawW, height: drawH)
            sprite.draw(in: r)
            ctx.restoreGState()  // 解除瓶口裁剪与变换
            return
        } else {
            // 花头专用素材：程序化真实绿茎（深色衬底 + 主茎 + 亮芯，做出圆柱体积）
            let cp1 = CGPoint(x: root.x + dx * 0.10, y: root.y + dy * 0.45)
            let cp2 = CGPoint(x: head.x - dx * 0.18, y: head.y - dy * 0.22)
            let stemEndY = head.y + headH * 0.25
            let stemPath = {
                ctx.beginPath()
                ctx.move(to: root)
                ctx.addCurve(to: CGPoint(x: head.x, y: stemEndY),
                             control1: cp1, control2: cp2)
            }
            ctx.saveGState()
            ctx.setLineCap(.round)
            // 注意：spec.stemWidth 是茎素材宽度的历史字段（可达 30+），
            // 程序化花茎统一用纤细花艺茎，避免画成粗绿管
            let stemW: CGFloat = 2.9 * s
            // 暗部衬边
            stemPath()
            ctx.setStrokeColor((spec.stemColor.shadow(withLevel: 0.38) ?? spec.stemColor)
                .withAlphaComponent(0.95).cgColor)
            ctx.setLineWidth(stemW + 1.5)
            ctx.strokePath()
            // 主茎
            stemPath()
            ctx.setStrokeColor(spec.stemColor.cgColor)
            ctx.setLineWidth(stemW)
            ctx.strokePath()
            // 受光亮芯
            stemPath()
            ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.22).cgColor)
            ctx.setLineWidth(max(0.7, stemW * 0.28))
            ctx.strokePath()
            // 茎上一片克制的小叶；若已有真实叶材则不再叠加程序小叶
            if showStemLeaf {
                let leafT: CGFloat = 0.42 + Double(f.phase).truncatingRemainder(dividingBy: 1) * 0.2
                let u = 1 - leafT
                let leafX = u*u*u*root.x + 3*u*u*leafT*cp1.x + 3*u*leafT*leafT*cp2.x + leafT*leafT*leafT*head.x
                let leafY = u*u*u*root.y + 3*u*u*leafT*cp1.y + 3*u*leafT*leafT*cp2.y + leafT*leafT*leafT*head.y
                drawLeaf(ctx, at: CGPoint(x: leafX, y: leafY),
                         angle: (f.phase > 3 ? 0.7 : -0.7) + lean,
                         size: CGSize(width: 17 * s, height: 8 * s),
                         color: spec.stemColor)
            }
            ctx.restoreGState()
        }
        ctx.restoreGState()  // 解除瓶口裁剪

        // 花头基本正对观者，仅轻微外倾；柔和投影制造花与花之间的层叠纵深
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: 3.2), blur: 7,
                      color: NSColor.black.withAlphaComponent(0.20).cgColor)
        drawImage(spec.asset, center: head, size: CGSize(width: headW, height: headH),
                  rotation: lean * 0.12 + spec.angle, in: ctx)
        ctx.restoreGState()
    }

    private static func drawLeaf(_ ctx: CGContext, at p: CGPoint, angle: CGFloat,
                                 size: CGSize, color: NSColor) {
        ctx.saveGState()
        ctx.translateBy(x: p.x, y: p.y)
        ctx.rotate(by: angle)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: 0, y: 0))
        ctx.addQuadCurve(to: CGPoint(x: size.width, y: 0),
                         control: CGPoint(x: size.width * 0.5, y: -size.height))
        ctx.addQuadCurve(to: CGPoint(x: 0, y: 0),
                         control: CGPoint(x: size.width * 0.5, y: size.height))
        ctx.setFillColor(color.withAlphaComponent(0.92).cgColor)
        ctx.fillPath()
        ctx.restoreGState()
    }

    private static func drawRimFront(_ ctx: CGContext, mouth: CGPoint, half: CGFloat,
                                     vSpec: PhotoVesselSpec?, vessel: VesselKind) {
        ctx.saveGState()
        if let vs = vSpec {
            // 照片级花器自带真实唇口，不再叠加程序化前缘
            if !vs.paintedRim { ctx.restoreGState(); return }
            // 前缘弧带：陶瓷唇口的体积（上亮下暗），遮住茎的下端
            let top = vs.rimColor.blended(withFraction: 0.28, of: NSColor.white) ?? vs.rimColor
            let bottom = vs.rimColor.shadow(withLevel: 0.14) ?? vs.rimColor
            let band = CGMutablePath()
            band.move(to: CGPoint(x: mouth.x - half, y: mouth.y - 2.5))
            band.addQuadCurve(to: CGPoint(x: mouth.x + half, y: mouth.y - 2.5),
                              control: CGPoint(x: mouth.x, y: mouth.y + 6.5))
            band.addQuadCurve(to: CGPoint(x: mouth.x - half, y: mouth.y - 2.5),
                              control: CGPoint(x: mouth.x, y: mouth.y + 1.5))
            band.closeSubpath()
            ctx.saveGState()
            ctx.addPath(band)
            ctx.clip()
            if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [
                top.cgColor, bottom.cgColor
            ] as CFArray, locations: [0, 1]) {
                ctx.drawLinearGradient(g,
                                       start: CGPoint(x: mouth.x, y: mouth.y - 3),
                                       end: CGPoint(x: mouth.x, y: mouth.y + 7), options: [])
            }
            ctx.restoreGState()
            // 唇口上沿细高光
            ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.35).cgColor)
            ctx.setLineWidth(0.8)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: mouth.x - half * 0.86, y: mouth.y - 1.6))
            ctx.addQuadCurve(to: CGPoint(x: mouth.x + half * 0.86, y: mouth.y - 1.6),
                             control: CGPoint(x: mouth.x, y: mouth.y + 2.2))
            ctx.strokePath()
        } else {
            // 矢量花器：用其瓶口色画前缘遮挡
            let rim: NSColor
            switch vessel {
            case .kraftBouquet: rim = NSColor(hex: "#C39B6E")
            case .linenBouquet: rim = NSColor(hex: "#E3D9C6")
            case .stoneCylinder: rim = NSColor(hex: "#D4D0C7")
            case .wovenBasket: rim = NSColor(hex: "#CFA776")
            default: rim = NSColor(hex: "#C8D4DC")
            }
            ctx.setFillColor(rim.cgColor)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: mouth.x - half, y: mouth.y - 2))
            ctx.addQuadCurve(to: CGPoint(x: mouth.x + half, y: mouth.y - 2),
                             control: CGPoint(x: mouth.x, y: mouth.y + 8))
            ctx.addQuadCurve(to: CGPoint(x: mouth.x - half, y: mouth.y - 2),
                             control: CGPoint(x: mouth.x, y: mouth.y + 2))
            ctx.closePath()
            ctx.fillPath()
        }
        ctx.restoreGState()
    }

    private static func drawCollarLeaves(_ ctx: CGContext, mouth: CGPoint, half: CGFloat,
                                         arrangement: Arrangement, sway: CGFloat) {
        // 用真实尤加利素材的一小段作瓶口点缀，覆盖花茎与瓶口的衔接
        let hasEucalyptus = arrangement.flowers.contains { $0.kind == .eucalyptus }
        if hasEucalyptus { return }
        let swayX = sin(sway) * 1.2
        drawImage("eucalyptus", center: CGPoint(x: mouth.x - half * 0.55 + swayX, y: mouth.y - 34),
                  size: CGSize(width: 38, height: 84), rotation: -0.42, alpha: 0.95, in: ctx)
    }
}
