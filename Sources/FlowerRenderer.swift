import Foundation
import AppKit

// MARK: - 绘图辅助

enum DrawUtils {
    static func fillGradient(_ ctx: CGContext, from p1: CGPoint, to p2: CGPoint,
                             colors: [NSColor], locations: [CGFloat] = [0, 1]) {
        guard let path = ctx.path else { return }
        let space = CGColorSpaceCreateDeviceRGB()
        let cgColors = colors.map { $0.cgColor } as CFArray
        if let grad = CGGradient(colorsSpace: space, colors: cgColors, locations: locations) {
            ctx.saveGState()
            ctx.clip()
            ctx.drawLinearGradient(grad, start: p1, end: p2, options: [])
            ctx.restoreGState()
        }
        ctx.addPath(path)
    }

    static func radialGradient(_ ctx: CGContext, center: CGPoint, radius: CGFloat,
                               colors: [NSColor], locations: [CGFloat] = [0, 1]) {
        guard let path = ctx.path else { return }
        let space = CGColorSpaceCreateDeviceRGB()
        let cgColors = colors.map { $0.cgColor } as CFArray
        if let grad = CGGradient(colorsSpace: space, colors: cgColors, locations: locations) {
            ctx.saveGState()
            ctx.clip()
            ctx.drawRadialGradient(grad, startCenter: center, startRadius: 0,
                                   endCenter: center, endRadius: radius, options: [])
            ctx.restoreGState()
        }
        ctx.addPath(path)
    }

    /// 花瓣路径：从底部 (0,0) 向上长到 (-width..width, -length)，顶端圆润可带微缺
    static func petalPath(_ ctx: CGContext, width: CGFloat, length: CGFloat,
                          roundness: CGFloat = 0.85, notch: CGFloat = 0) {
        let hw = width / 2
        ctx.beginPath()
        ctx.move(to: CGPoint(x: 0, y: 0))
        ctx.addCurve(to: CGPoint(x: -hw, y: -length * 0.55),
                     control1: CGPoint(x: -hw * 1.05, y: -length * 0.12),
                     control2: CGPoint(x: -hw * 1.15, y: -length * 0.42))
        ctx.addCurve(to: CGPoint(x: -hw * (1 - roundness * 0.6), y: -length),
                     control1: CGPoint(x: -hw, y: -length * (0.78 + roundness * 0.15)),
                     control2: CGPoint(x: -hw * 0.72, y: -length))
        if notch > 0 {
            ctx.addCurve(to: CGPoint(x: 0, y: -length + notch),
                         control1: CGPoint(x: -hw * 0.3, y: -length - notch * 0.25),
                         control2: CGPoint(x: -hw * 0.12, y: -length + notch))
            ctx.addCurve(to: CGPoint(x: hw * (1 - roundness * 0.6), y: -length),
                         control1: CGPoint(x: hw * 0.12, y: -length + notch),
                         control2: CGPoint(x: hw * 0.3, y: -length - notch * 0.25))
        } else {
            ctx.addCurve(to: CGPoint(x: hw * (1 - roundness * 0.6), y: -length),
                         control1: CGPoint(x: -hw * 0.1, y: -length - length * 0.06),
                         control2: CGPoint(x: hw * 0.1, y: -length - length * 0.06))
        }
        ctx.addCurve(to: CGPoint(x: hw, y: -length * 0.55),
                     control1: CGPoint(x: hw * 0.72, y: -length),
                     control2: CGPoint(x: hw, y: -length * (0.78 + roundness * 0.15)))
        ctx.addCurve(to: CGPoint(x: 0, y: 0),
                     control1: CGPoint(x: hw * 1.15, y: -length * 0.42),
                     control2: CGPoint(x: hw * 1.05, y: -length * 0.12))
        ctx.closePath()
    }

    static func softShadow(_ ctx: CGContext, center: CGPoint, rx: CGFloat, ry: CGFloat,
                           alpha: CGFloat = 0.16) {
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -2), blur: ry * 0.9,
                      color: NSColor(calibratedWhite: 0.12, alpha: alpha).cgColor)
        ctx.setFillColor(NSColor(calibratedWhite: 0.12, alpha: alpha * 0.35).cgColor)
        ctx.beginPath()
        ctx.addEllipse(in: CGRect(x: center.x - rx, y: center.y - ry,
                                  width: rx * 2, height: ry * 2))
        ctx.fillPath()
        ctx.restoreGState()
    }

    static func deterministicRandom(_ seed: Int) -> Double {
        var x = UInt64(bitPattern: Int64(seed &* 2654435761 &+ 1013904223))
        x ^= x >> 30
        x = x &* 0xBF58476D1CE4E5B9
        x ^= x >> 27
        return Double(x % 10000) / 10000.0
    }
}

// MARK: - 花枝几何

struct StemGeometry {
    var root: CGPoint
    var head: CGPoint
    var cp1: CGPoint
    var cp2: CGPoint
    var tiltAngle: CGFloat

    func point(at t: CGFloat) -> CGPoint {
        let u = 1 - t
        return CGPoint(
            x: u*u*u*root.x + 3*u*u*t*cp1.x + 3*u*t*t*cp2.x + t*t*t*head.x,
            y: u*u*u*root.y + 3*u*u*t*cp1.y + 3*u*t*t*cp2.y + t*t*t*head.y
        )
    }

    func tangent(at t: CGFloat) -> CGFloat {
        let u = 1 - t
        let dx = 3*u*u*(cp1.x - root.x) + 6*u*t*(cp2.x - cp1.x) + 3*t*t*(head.x - cp2.x)
        let dy = 3*u*u*(cp1.y - root.y) + 6*u*t*(cp2.y - cp1.y) + 3*t*t*(head.y - cp2.y)
        return atan2(dy, dx)
    }
}

// MARK: - 主渲染器

enum FlowerRenderer {
    static let canvasWidth: CGFloat = 400
    static let canvasHeight: CGFloat = 560

    static func geometry(for f: FlowerPlacement, vessel: VesselKind, sway: CGFloat = 0) -> StemGeometry {
        let mouth = vessel.mouthPoint
        let half = vessel.mouthHalfWidth
        let swayOffset = sin(sway + f.phase) * 2.2 * CGFloat(f.headY)
        let root = CGPoint(x: mouth.x + CGFloat(f.rootX) * half, y: mouth.y + 14)
        let head = CGPoint(
            x: mouth.x + CGFloat(f.headX) * half + swayOffset,
            y: mouth.y - CGFloat(f.headY) * 230
        )
        let dx = head.x - root.x
        let dy = head.y - root.y
        let cp1 = CGPoint(x: root.x + dx * 0.16, y: root.y + dy * 0.52)
        let cp2 = CGPoint(x: head.x - dx * 0.22, y: head.y - dy * 0.28)
        let tilt = (CGFloat(f.tilt) * .pi / 180) + atan2(dx, -dy) * 0.35 + swayOffset * 0.006
        return StemGeometry(root: root, head: head, cp1: cp1, cp2: cp2, tiltAngle: tilt)
    }

    static func draw(_ arrangement: Arrangement, in ctx: CGContext,
                     targetSize: CGSize, sway: CGFloat = 0) {
        let scale = min(targetSize.width / canvasWidth, targetSize.height / canvasHeight)
        let offsetX = (targetSize.width - canvasWidth * scale) / 2
        let offsetY = (targetSize.height - canvasHeight * scale) / 2

        ctx.saveGState()
        ctx.translateBy(x: offsetX, y: offsetY)
        ctx.scaleBy(x: scale, y: scale)

        // 背景
        if let tone = arrangement.backdrop.nsColor {
            ctx.setFillColor(tone.cgColor)
            ctx.fill(CGRect(x: 0, y: 0, width: canvasWidth, height: canvasHeight))
        }

        // 底部接触阴影
        let mouth = arrangement.vessel.mouthPoint
        DrawUtils.softShadow(ctx, center: CGPoint(x: 200, y: arrangement.vessel.bottomY + 7),
                             rx: arrangement.vessel.isBouquet ? 62 : 58, ry: 11, alpha: 0.16)

        // 按层次绘制花枝（后 → 中 → 前）
        let layers = [0, 1, 2]
        for layer in layers {
            let items = arrangement.flowers.enumerated().filter { $0.element.layer == layer }
            for (_, f) in items {
                let geo = geometry(for: f, vessel: arrangement.vessel, sway: sway)
                drawStem(ctx, flower: f, geo: geo)
                drawFlower(ctx, flower: f, geo: geo)
            }
        }

        // 容器（玻璃瓶需要在花枝之前画背面，这里统一画在前面并做透明处理）
        VesselRenderer.draw(ctx, vessel: arrangement.vessel, mouth: mouth)

        ctx.restoreGState()
    }

    // MARK: 花茎与叶

    private static func drawStem(_ ctx: CGContext, flower: FlowerPlacement, geo: StemGeometry) {
        let color = flower.kind.stemColor
        let width: CGFloat = flower.kind == .eucalyptus || flower.kind == .fern ? 2.3 : 3.1

        ctx.saveGState()
        ctx.setLineCap(.round)
        // 暗边
        ctx.setStrokeColor(color.withAlphaComponent(0.85).cgColor)
        ctx.setLineWidth(width + 0.7)
        ctx.addCurve(to: geo.head, control1: geo.cp1, control2: geo.cp2)
        ctx.strokePath()
        // 亮面
        ctx.setStrokeColor(color.withAlphaComponent(0.55)
            .blended(withFraction: 0.35, of: .white)?.cgColor ?? color.cgColor)
        ctx.setLineWidth(width * 0.45)
        ctx.translateBy(x: -0.7, y: 0)
        ctx.addCurve(to: geo.head, control1: geo.cp1, control2: geo.cp2)
        ctx.strokePath()
        ctx.restoreGState()

        // 沿途附加叶片
        switch flower.kind {
        case .rose, .peony, .tulip, .carnation, .calla, .lily, .poppy, .sunflower:
            drawStemLeaves(ctx, geo: geo, flower: flower)
        case .eucalyptus:
            drawEucalyptus(ctx, geo: geo, flower: flower)
        case .fern:
            drawFern(ctx, geo: geo, flower: flower)
        case .gypsophila:
            drawGypsophila(ctx, geo: geo, flower: flower)
        default:
            break
        }
    }

    private static func drawStemLeaves(_ ctx: CGContext, geo: StemGeometry, flower: FlowerPlacement) {
        let palette = safePalette(flower)
        let baseColor = flower.kind.stemColor
        let count = flower.kind == .tulip ? 2 : 3
        for i in 0..<count {
            let t = 0.28 + CGFloat(i) * 0.19
            let p = geo.point(at: t)
            let side: CGFloat = (i % 2 == 0) ? -1 : 1
            let angle = geo.tangent(at: t) + side * 0.85 + CGFloat(flower.tilt) * 0.004
            let len: CGFloat = flower.kind == .tulip ? 34 : 28
            let wid: CGFloat = flower.kind == .tulip ? 14 : 12

            ctx.saveGState()
            ctx.translateBy(x: p.x, y: p.y)
            ctx.rotate(by: angle)
            DrawUtils.petalPath(ctx, width: wid, length: len, roundness: 0.4, notch: 0)
            ctx.setFillColor(baseColor.blended(withFraction: 0.12, of: palette.mainColor)?.cgColor ?? baseColor.cgColor)
            ctx.fillPath()
            // 叶脉
            ctx.setStrokeColor(NSColor(calibratedWhite: 0.55, alpha: 0.35).cgColor)
            ctx.setLineWidth(0.8)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: 0, y: -2))
            ctx.addLine(to: CGPoint(x: 0, y: -len * 0.85))
            ctx.strokePath()
            ctx.restoreGState()
        }
    }

    private static func drawEucalyptus(_ ctx: CGContext, geo: StemGeometry, flower: FlowerPlacement) {
        let p = safePalette(flower)
        for i in 0..<7 {
            let t = 0.22 + CGFloat(i) * 0.105
            if t > 0.92 { break }
            let point = geo.point(at: t)
            for side: CGFloat in [-1, 1] {
                let angle = geo.tangent(at: t) + side * 1.15
                let r: CGFloat = (10.5 - CGFloat(i) * 0.7) * CGFloat(flower.scale)
                ctx.saveGState()
                ctx.translateBy(x: point.x, y: point.y)
                ctx.rotate(by: angle)
                ctx.beginPath()
                ctx.addEllipse(in: CGRect(x: -r * 0.85, y: -r * 2.0, width: r * 1.7, height: r * 2.0))
                ctx.setFillColor(p.mainColor.cgColor)
                ctx.fillPath()
                ctx.setStrokeColor(p.darkColor.withAlphaComponent(0.35).cgColor)
                ctx.setLineWidth(0.7)
                ctx.strokePath()
                // 白霜高光
                ctx.beginPath()
                ctx.addEllipse(in: CGRect(x: -r * 0.45, y: -r * 1.6, width: r * 0.65, height: r * 1.0))
                ctx.setFillColor(p.lightColor.withAlphaComponent(0.45).cgColor)
                ctx.fillPath()
                ctx.restoreGState()
            }
        }
    }

    private static func drawFern(_ ctx: CGContext, geo: StemGeometry, flower: FlowerPlacement) {
        let p = safePalette(flower)
        for i in 0..<11 {
            let t = 0.20 + CGFloat(i) * 0.068
            if t > 0.94 { break }
            let point = geo.point(at: t)
            let size = (17 - CGFloat(i) * 1.15) * CGFloat(flower.scale)
            for side: CGFloat in [-1, 1] {
                let angle = geo.tangent(at: t) + side * 1.05
                ctx.saveGState()
                ctx.translateBy(x: point.x, y: point.y)
                ctx.rotate(by: angle)
                DrawUtils.petalPath(ctx, width: size * 0.42, length: size, roundness: 0.2)
                ctx.setFillColor(p.mainColor.withAlphaComponent(0.92).cgColor)
                ctx.fillPath()
                ctx.restoreGState()
            }
        }
    }

    private static func drawGypsophila(_ ctx: CGContext, geo: StemGeometry, flower: FlowerPlacement) {
        let p = safePalette(flower)
        // 分叉细枝
        for i in 0..<9 {
            let t = 0.55 + CGFloat(i) * 0.05
            if t > 0.98 { break }
            let base = geo.point(at: t)
            let side: CGFloat = (i % 2 == 0) ? -1 : 1
            let tip = CGPoint(x: base.x + side * (14 + CGFloat(i % 3) * 7),
                              y: base.y - (12 + CGFloat(i % 4) * 6))
            ctx.setStrokeColor(flower.kind.stemColor.withAlphaComponent(0.75).cgColor)
            ctx.setLineWidth(1.0)
            ctx.beginPath()
            ctx.move(to: base)
            ctx.addLine(to: tip)
            ctx.strokePath()
            for j in 0..<3 {
                let bx = tip.x + CGFloat(j - 1) * 6 + (DrawUtils.deterministicRandom(i * 17 + j) - 0.5) * 4
                let by = tip.y + (DrawUtils.deterministicRandom(i * 31 + j) - 0.5) * 9
                let r: CGFloat = 2.6 + DrawUtils.deterministicRandom(i * 7 + j) * 1.4
                ctx.beginPath()
                ctx.addEllipse(in: CGRect(x: bx - r, y: by - r, width: r * 2, height: r * 2))
                ctx.setFillColor(p.mainColor.cgColor)
                ctx.fillPath()
                ctx.beginPath()
                ctx.addEllipse(in: CGRect(x: bx - 0.9, y: by - 0.9, width: 1.8, height: 1.8))
                ctx.setFillColor(p.centerColor.cgColor)
                ctx.fillPath()
            }
        }
    }

    // MARK: 花头分派

    private static func safePalette(_ f: FlowerPlacement) -> FlowerPalette {
        let list = f.kind.palettes
        return list[min(max(f.variant, 0), list.count - 1)]
    }

    private static func drawFlower(_ ctx: CGContext, flower: FlowerPlacement, geo: StemGeometry) {
        let p = safePalette(flower)
        let r = flower.kind.baseRadius * CGFloat(flower.scale)

        ctx.saveGState()
        ctx.translateBy(x: geo.head.x, y: geo.head.y)
        ctx.rotate(by: geo.tiltAngle)

        switch flower.kind {
        case .rose: drawRose(ctx, r: r, p: p)
        case .peony: drawPeony(ctx, r: r, p: p)
        case .tulip: drawTulip(ctx, r: r, p: p)
        case .delphinium: drawDelphinium(ctx, r: r, p: p)
        case .chamomile: drawDaisy(ctx, r: r, p: p, petals: 14, narrow: true)
        case .sunflower: drawSunflower(ctx, r: r, p: p)
        case .hydrangea: drawHydrangea(ctx, r: r, p: p)
        case .gypsophila: break // 已在细枝上绘制
        case .carnation: drawCarnation(ctx, r: r, p: p)
        case .calla: drawCalla(ctx, r: r, p: p)
        case .lily: drawLily(ctx, r: r, p: p)
        case .eucalyptus, .fern: break // 已沿茎绘制
        case .poppy: drawPoppy(ctx, r: r, p: p)
        // 扩充花材的矢量回退形态（正常情况走 PhotoRenderer 照片素材）
        case .gardenRose, .lisianthus: drawRose(ctx, r: r, p: p)
        case .carnationPink: drawCarnation(ctx, r: r, p: p)
        case .hydrangeaBlue, .chrysBall: drawHydrangea(ctx, r: r, p: p)
        case .gerbera, .protea: drawSunflower(ctx, r: r, p: p)
        case .alstroemeria, .orchid, .iris, .bellflower: drawLily(ctx, r: r, p: p)
        case .gladiolus: drawDelphinium(ctx, r: r, p: p)
        case .anthurium: drawCalla(ctx, r: r, p: p)
        case .waxflower: drawDaisy(ctx, r: r, p: p, petals: 5, narrow: false)
        case .daisy: drawDaisy(ctx, r: r, p: p, petals: 12, narrow: false)
        case .solidago, .statice, .monstera, .palmLeaf: break
        }
        ctx.restoreGState()
    }

    private static func drawRose(_ ctx: CGContext, r: CGFloat, p: FlowerPalette) {
        // 外层 3 圈宽松花瓣，内层 2 圈紧凑卷心
        let rings: [(count: Int, radius: CGFloat, size: CGFloat, lift: CGFloat, color: NSColor)] = [
            (7, r * 0.66, r * 0.92, r * 0.20, p.darkColor),
            (6, r * 0.50, r * 0.76, r * 0.14, p.mainColor),
            (5, r * 0.34, r * 0.58, r * 0.10, p.mainColor.blended(withFraction: 0.18, of: p.lightColor) ?? p.mainColor),
            (4, r * 0.20, r * 0.40, r * 0.06, p.lightColor.blended(withFraction: 0.35, of: p.mainColor) ?? p.lightColor),
            (3, r * 0.09, r * 0.24, r * 0.02, p.darkColor.blended(withFraction: 0.3, of: p.mainColor) ?? p.mainColor)
        ]
        for (ri, ring) in rings.enumerated() {
            for i in 0..<ring.count {
                let angle = (CGFloat(i) / CGFloat(ring.count)) * .pi * 2 + CGFloat(ri) * 0.55
                ctx.saveGState()
                ctx.rotate(by: angle)
                ctx.translateBy(x: 0, y: -ring.radius)
                DrawUtils.petalPath(ctx, width: ring.size * 0.95, length: ring.size,
                                    roundness: 0.92, notch: r * 0.045)
                DrawUtils.fillGradient(ctx, from: CGPoint(x: 0, y: 0),
                                       to: CGPoint(x: 0, y: -ring.size),
                                       colors: [ring.color, ring.color.blended(withFraction: 0.35, of: p.lightColor) ?? p.lightColor])
                ctx.setStrokeColor(p.darkColor.withAlphaComponent(0.25).cgColor)
                ctx.setLineWidth(0.6)
                ctx.strokePath()
                // 花瓣卷边高光
                ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.30).cgColor)
                ctx.setLineWidth(0.9)
                ctx.beginPath()
                ctx.move(to: CGPoint(x: -ring.size * 0.28, y: -ring.size * 0.88))
                ctx.addQuadCurve(to: CGPoint(x: ring.size * 0.28, y: -ring.size * 0.88),
                                 control: CGPoint(x: 0, y: -ring.size - ring.lift * 0.08))
                ctx.strokePath()
                ctx.restoreGState()
            }
        }
        // 卷心
        ctx.beginPath()
        ctx.addEllipse(in: CGRect(x: -r * 0.11, y: -r * 0.11, width: r * 0.22, height: r * 0.22))
        ctx.setFillColor(p.darkColor.withAlphaComponent(0.65).cgColor)
        ctx.fillPath()
    }

    private static func drawPeony(_ ctx: CGContext, r: CGFloat, p: FlowerPalette) {
        let rings: [(count: Int, radius: CGFloat, size: CGFloat, tone: NSColor)] = [
            (9, r * 0.56, r * 0.88, p.mainColor),
            (8, r * 0.40, r * 0.72, p.lightColor),
            (7, r * 0.25, r * 0.54, p.mainColor.blended(withFraction: 0.25, of: p.lightColor) ?? p.mainColor),
            (5, r * 0.12, r * 0.34, p.lightColor)
        ]
        for (ri, ring) in rings.enumerated() {
            for i in 0..<ring.count {
                let jitter = (DrawUtils.deterministicRandom(ri * 41 + i * 7) - 0.5) * 0.18
                let angle = (CGFloat(i) / CGFloat(ring.count)) * .pi * 2 + CGFloat(ri) * 0.42 + jitter
                ctx.saveGState()
                ctx.rotate(by: angle)
                ctx.translateBy(x: 0, y: -ring.radius)
                DrawUtils.petalPath(ctx, width: ring.size * 1.15, length: ring.size,
                                    roundness: 0.95, notch: r * 0.09)
                DrawUtils.fillGradient(ctx, from: CGPoint(x: 0, y: 0),
                                       to: CGPoint(x: 0, y: -ring.size),
                                       colors: [p.darkColor.blended(withFraction: 0.4, of: ring.tone) ?? ring.tone,
                                                ring.tone,
                                                ring.tone.blended(withFraction: 0.4, of: .white) ?? ring.tone],
                                       locations: [0, 0.55, 1])
                ctx.setStrokeColor(p.darkColor.withAlphaComponent(0.16).cgColor)
                ctx.setLineWidth(0.55)
                ctx.strokePath()
                ctx.restoreGState()
            }
        }
        // 金色花蕊
        for i in 0..<16 {
            let a = CGFloat(i) * .pi * 2 / 16
            let rr = r * (0.06 + DrawUtils.deterministicRandom(i * 13) * 0.12)
            let x = cos(a) * rr
            let y = sin(a) * rr
            ctx.beginPath()
            ctx.addEllipse(in: CGRect(x: x - 1.6, y: y - 1.6, width: 3.2, height: 3.2))
            ctx.setFillColor(p.centerColor.cgColor)
            ctx.fillPath()
        }
    }

    private static func drawTulip(_ ctx: CGContext, r: CGFloat, p: FlowerPalette) {
        // 后瓣
        ctx.saveGState()
        DrawUtils.petalPath(ctx, width: r * 1.45, length: r * 1.95, roundness: 0.55)
        DrawUtils.fillGradient(ctx, from: CGPoint(x: 0, y: 0), to: CGPoint(x: 0, y: -r * 2),
                               colors: [p.darkColor, p.mainColor])
        ctx.restoreGState()
        // 左右瓣
        for side: CGFloat in [-1, 1] {
            ctx.saveGState()
            ctx.translateBy(x: side * r * 0.22, y: r * 0.05)
            ctx.rotate(by: side * 0.18)
            DrawUtils.petalPath(ctx, width: r * 0.95, length: r * 1.75, roundness: 0.35)
            DrawUtils.fillGradient(ctx, from: CGPoint(x: 0, y: 0), to: CGPoint(x: 0, y: -r * 1.8),
                                   colors: [p.darkColor.blended(withFraction: 0.3, of: p.mainColor) ?? p.mainColor,
                                            p.lightColor])
            ctx.restoreGState()
        }
        // 前瓣
        ctx.saveGState()
        ctx.translateBy(x: 0, y: r * 0.12)
        DrawUtils.petalPath(ctx, width: r * 1.1, length: r * 1.55, roundness: 0.45)
        DrawUtils.fillGradient(ctx, from: CGPoint(x: 0, y: 0), to: CGPoint(x: 0, y: -r * 1.6),
                               colors: [p.mainColor, p.lightColor])
        ctx.setStrokeColor(p.darkColor.withAlphaComponent(0.22).cgColor)
        ctx.setLineWidth(0.6)
        ctx.strokePath()
        ctx.restoreGState()
    }

    private static func drawDelphinium(_ ctx: CGContext, r: CGFloat, p: FlowerPalette) {
        // 沿垂直方向的一串小花，从下往上渐小
        let count = 11
        for i in 0..<count {
            let t = CGFloat(i) / CGFloat(count - 1)
            let y = r * 2.1 - t * r * 4.0
            let side: CGFloat = (i % 2 == 0) ? -1 : 1
            let x = side * r * (0.32 + DrawUtils.deterministicRandom(i * 11) * 0.22)
            let size = r * (0.72 - t * 0.32)
            ctx.saveGState()
            ctx.translateBy(x: x, y: y)
            ctx.rotate(by: side * 0.35)
            for k in 0..<5 {
                ctx.saveGState()
                ctx.rotate(by: CGFloat(k) * .pi * 2 / 5 + 0.3)
                DrawUtils.petalPath(ctx, width: size * 0.72, length: size * 0.95, roundness: 0.75)
                ctx.setFillColor((k % 2 == 0 ? p.mainColor : p.lightColor).cgColor)
                ctx.fillPath()
                ctx.restoreGState()
            }
            ctx.beginPath()
            ctx.addEllipse(in: CGRect(x: -size * 0.16, y: -size * 0.16,
                                      width: size * 0.32, height: size * 0.32))
            ctx.setFillColor(p.centerColor.cgColor)
            ctx.fillPath()
            ctx.restoreGState()
        }
    }

    private static func drawDaisy(_ ctx: CGContext, r: CGFloat, p: FlowerPalette, petals: Int, narrow: Bool) {
        for i in 0..<petals {
            let jitter = (DrawUtils.deterministicRandom(i * 23) - 0.5) * 0.08
            ctx.saveGState()
            ctx.rotate(by: CGFloat(i) * .pi * 2 / CGFloat(petals) + jitter)
            let w = narrow ? r * 0.34 : r * 0.45
            DrawUtils.petalPath(ctx, width: w, length: r * 1.12, roundness: 0.5)
            DrawUtils.fillGradient(ctx, from: CGPoint(x: 0, y: 0), to: CGPoint(x: 0, y: -r * 1.12),
                                   colors: [p.darkColor, p.mainColor, p.lightColor],
                                   locations: [0, 0.4, 1])
            ctx.setStrokeColor(p.darkColor.withAlphaComponent(0.18).cgColor)
            ctx.setLineWidth(0.45)
            ctx.strokePath()
            ctx.restoreGState()
        }
        // 凸起花盘
        ctx.beginPath()
        ctx.addEllipse(in: CGRect(x: -r * 0.42, y: -r * 0.42, width: r * 0.84, height: r * 0.84))
        DrawUtils.radialGradient(ctx, center: .zero, radius: r * 0.42,
                                 colors: [p.lightColor, p.centerColor, p.centerColor.blended(withFraction: 0.35, of: .black) ?? p.centerColor],
                                 locations: [0, 0.65, 1])
        for i in 0..<22 {
            let a = CGFloat(i) * 2.39996
            let rr = sqrt(CGFloat(i) / 22) * r * 0.35
            let x = cos(a) * rr, y = sin(a) * rr
            ctx.beginPath()
            ctx.addEllipse(in: CGRect(x: x - 0.9, y: y - 0.9, width: 1.8, height: 1.8))
            ctx.setFillColor(NSColor.white.withAlphaComponent(0.35).cgColor)
            ctx.fillPath()
        }
    }

    private static func drawSunflower(_ ctx: CGContext, r: CGFloat, p: FlowerPalette) {
        for ring in 0..<2 {
            let count = ring == 0 ? 20 : 16
            let len = ring == 0 ? r * 1.25 : r * 1.05
            for i in 0..<count {
                ctx.saveGState()
                ctx.rotate(by: CGFloat(i) * .pi * 2 / CGFloat(count) + CGFloat(ring) * 0.19)
                DrawUtils.petalPath(ctx, width: r * 0.30, length: len, roundness: 0.15)
                let c = ring == 0 ? p.mainColor : p.lightColor
                DrawUtils.fillGradient(ctx, from: CGPoint(x: 0, y: 0), to: CGPoint(x: 0, y: -len),
                                       colors: [p.darkColor, c])
                ctx.restoreGState()
            }
        }
        let disc = r * 0.58
        ctx.beginPath()
        ctx.addEllipse(in: CGRect(x: -disc, y: -disc, width: disc * 2, height: disc * 2))
        DrawUtils.radialGradient(ctx, center: .zero, radius: disc,
                                 colors: [p.centerColor.blended(withFraction: 0.25, of: .white) ?? p.centerColor,
                                          p.centerColor,
                                          p.centerColor.blended(withFraction: 0.45, of: .black) ?? p.centerColor])
        for i in 0..<48 {
            let a = CGFloat(i) * 2.39996
            let rr = sqrt(CGFloat(i) / 48) * disc * 0.9
            let x = cos(a) * rr, y = sin(a) * rr
            ctx.beginPath()
            ctx.addEllipse(in: CGRect(x: x - 1.1, y: y - 1.1, width: 2.2, height: 2.2))
            ctx.setFillColor(NSColor(calibratedRed: 0.82, green: 0.61, blue: 0.28, alpha: 0.5).cgColor)
            ctx.fillPath()
        }
    }

    private static func drawHydrangea(_ ctx: CGContext, r: CGFloat, p: FlowerPalette) {
        let spots: [(CGFloat, CGFloat, CGFloat)] = [
            (0, 0, 1), (-0.55, -0.30, 0.9), (0.55, -0.30, 0.9),
            (-0.55, 0.32, 0.85), (0.55, 0.32, 0.85), (0, -0.62, 0.92),
            (0, 0.62, 0.86), (-0.88, 0, 0.78), (0.88, 0, 0.78),
            (-0.38, -0.78, 0.72), (0.38, -0.78, 0.72),
            (-0.38, 0.78, 0.7), (0.38, 0.78, 0.7),
            (-0.82, -0.55, 0.68), (0.82, -0.55, 0.68),
            (-0.82, 0.55, 0.66), (0.82, 0.55, 0.66),
            (-0.2, -0.22, 0.8), (0.22, 0.22, 0.78)
        ]
        for (i, s) in spots.enumerated() {
            let cx = s.0 * r, cy = s.1 * r, size = r * 0.36 * s.2
            ctx.saveGState()
            ctx.translateBy(x: cx, y: cy)
            ctx.rotate(by: DrawUtils.deterministicRandom(i * 19) * .pi * 2)
            let tone: NSColor = i % 3 == 0 ? p.lightColor : (i % 3 == 1 ? p.mainColor : p.darkColor.blended(withFraction: 0.45, of: p.mainColor) ?? p.mainColor)
            for k in 0..<4 {
                ctx.saveGState()
                ctx.rotate(by: CGFloat(k) * .pi / 2)
                DrawUtils.petalPath(ctx, width: size * 1.25, length: size * 1.2, roundness: 0.85)
                ctx.setFillColor(tone.cgColor)
                ctx.fillPath()
                ctx.setStrokeColor(p.darkColor.withAlphaComponent(0.14).cgColor)
                ctx.setLineWidth(0.4)
                ctx.strokePath()
                ctx.restoreGState()
            }
            ctx.beginPath()
            ctx.addEllipse(in: CGRect(x: -1.5, y: -1.5, width: 3, height: 3))
            ctx.setFillColor(p.centerColor.cgColor)
            ctx.fillPath()
            ctx.restoreGState()
        }
    }

    private static func drawCarnation(_ ctx: CGContext, r: CGFloat, p: FlowerPalette) {
        let rings: [(count: Int, rad: CGFloat, size: CGFloat, color: NSColor)] = [
            (9, r * 0.55, r * 0.85, p.darkColor),
            (8, r * 0.38, r * 0.68, p.mainColor),
            (6, r * 0.22, r * 0.48, p.lightColor)
        ]
        for (ri, ring) in rings.enumerated() {
            for i in 0..<ring.count {
                ctx.saveGState()
                ctx.rotate(by: CGFloat(i) * .pi * 2 / CGFloat(ring.count) + CGFloat(ri) * 0.38)
                ctx.translateBy(x: 0, y: -ring.rad)
                // 锯齿状花瓣顶边
                let hw = ring.size * 0.62
                ctx.beginPath()
                ctx.move(to: CGPoint(x: 0, y: 0))
                ctx.addCurve(to: CGPoint(x: -hw, y: -ring.size * 0.6),
                             control1: CGPoint(x: -hw * 0.9, y: -ring.size * 0.15),
                             control2: CGPoint(x: -hw * 1.05, y: -ring.size * 0.45))
                let teeth = 5
                for t in 0..<teeth {
                    let x1 = -hw + (CGFloat(t) + 0.5) * (2 * hw / CGFloat(teeth))
                    let x2 = -hw + (CGFloat(t) + 1) * (2 * hw / CGFloat(teeth))
                    ctx.addLine(to: CGPoint(x: x1, y: -ring.size * (1.0 + (t % 2 == 0 ? 0.06 : -0.06))))
                    ctx.addLine(to: CGPoint(x: x2, y: -ring.size * 0.9))
                }
                ctx.addCurve(to: CGPoint(x: 0, y: 0),
                             control1: CGPoint(x: hw * 1.05, y: -ring.size * 0.45),
                             control2: CGPoint(x: hw * 0.9, y: -ring.size * 0.15))
                ctx.closePath()
                ctx.setFillColor(ring.color.cgColor)
                ctx.fillPath()
                ctx.setStrokeColor(p.darkColor.withAlphaComponent(0.3).cgColor)
                ctx.setLineWidth(0.5)
                ctx.strokePath()
                ctx.restoreGState()
            }
        }
    }

    private static func drawCalla(_ ctx: CGContext, r: CGFloat, p: FlowerPalette) {
        // 喇叭形苞片
        ctx.beginPath()
        ctx.move(to: CGPoint(x: -r * 0.28, y: r * 0.65))
        ctx.addCurve(to: CGPoint(x: -r * 0.85, y: -r * 0.35),
                     control1: CGPoint(x: -r * 1.05, y: r * 0.15),
                     control2: CGPoint(x: -r * 1.0, y: -r * 0.45))
        ctx.addCurve(to: CGPoint(x: r * 0.62, y: -r * 1.25),
                     control1: CGPoint(x: -r * 0.55, y: -r * 1.15),
                     control2: CGPoint(x: r * 0.35, y: -r * 1.45))
        ctx.addCurve(to: CGPoint(x: r * 0.35, y: r * 0.65),
                     control1: CGPoint(x: r * 0.85, y: -r * 0.35),
                     control2: CGPoint(x: r * 0.55, y: r * 0.25))
        ctx.closePath()
        DrawUtils.fillGradient(ctx, from: CGPoint(x: -r, y: 0), to: CGPoint(x: r, y: -r),
                               colors: [p.darkColor, p.mainColor, p.lightColor])
        ctx.setStrokeColor(p.darkColor.withAlphaComponent(0.25).cgColor)
        ctx.setLineWidth(0.6)
        ctx.strokePath()
        // 肉穗
        ctx.setStrokeColor(p.centerColor.cgColor)
        ctx.setLineWidth(r * 0.18)
        ctx.setLineCap(.round)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: -r * 0.04, y: r * 0.45))
        ctx.addCurve(to: CGPoint(x: r * 0.18, y: -r * 0.85),
                     control1: CGPoint(x: -r * 0.1, y: -r * 0.1),
                     control2: CGPoint(x: r * 0.05, y: -r * 0.6))
        ctx.strokePath()
    }

    private static func drawLily(_ ctx: CGContext, r: CGFloat, p: FlowerPalette) {
        for i in 0..<6 {
            ctx.saveGState()
            ctx.rotate(by: CGFloat(i) * .pi / 3 + 0.25)
            DrawUtils.petalPath(ctx, width: r * 0.72, length: r * 1.45, roundness: 0.25)
            DrawUtils.fillGradient(ctx, from: CGPoint(x: 0, y: 0), to: CGPoint(x: 0, y: -r * 1.45),
                                   colors: [p.darkColor.blended(withFraction: 0.5, of: p.mainColor) ?? p.mainColor,
                                            p.mainColor, p.lightColor])
            ctx.setStrokeColor(p.darkColor.withAlphaComponent(0.2).cgColor)
            ctx.setLineWidth(0.45)
            ctx.strokePath()
            // 中脉
            ctx.setStrokeColor(p.darkColor.withAlphaComponent(0.18).cgColor)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: 0, y: -r * 0.1))
            ctx.addLine(to: CGPoint(x: 0, y: -r * 1.2))
            ctx.strokePath()
            ctx.restoreGState()
        }
        // 花蕊
        for i in 0..<6 {
            let a = CGFloat(i) * .pi / 3
            let ex = cos(a) * r * 0.34, ey = sin(a) * r * 0.34 - r * 0.12
            ctx.setStrokeColor(p.centerColor.withAlphaComponent(0.8).cgColor)
            ctx.setLineWidth(1.0)
            ctx.beginPath()
            ctx.move(to: .zero)
            ctx.addLine(to: CGPoint(x: ex, y: ey))
            ctx.strokePath()
            ctx.beginPath()
            ctx.addEllipse(in: CGRect(x: ex - 2.6, y: ey - 1.6, width: 5.2, height: 3.2))
            ctx.setFillColor((p.centerColor.blended(withFraction: 0.25, of: .brown) ?? p.centerColor).cgColor)
            ctx.fillPath()
        }
    }

    private static func drawPoppy(_ ctx: CGContext, r: CGFloat, p: FlowerPalette) {
        for i in 0..<4 {
            ctx.saveGState()
            ctx.rotate(by: CGFloat(i) * .pi / 2 + 0.4)
            DrawUtils.petalPath(ctx, width: r * 1.35, length: r * 1.05, roundness: 0.95, notch: r * 0.08)
            DrawUtils.fillGradient(ctx, from: CGPoint(x: 0, y: 0), to: CGPoint(x: 0, y: -r * 1.1),
                                   colors: [p.darkColor, p.mainColor, p.lightColor],
                                   locations: [0, 0.45, 1])
            ctx.restoreGState()
        }
        ctx.beginPath()
        ctx.addEllipse(in: CGRect(x: -r * 0.28, y: -r * 0.28, width: r * 0.56, height: r * 0.56))
        ctx.setFillColor(p.centerColor.cgColor)
        ctx.fillPath()
        for i in 0..<12 {
            let a = CGFloat(i) * .pi / 6
            let ex = cos(a) * r * 0.36, ey = sin(a) * r * 0.36
            ctx.setStrokeColor(NSColor.black.withAlphaComponent(0.75).cgColor)
            ctx.setLineWidth(1.0)
            ctx.beginPath()
            ctx.move(to: .zero)
            ctx.addLine(to: CGPoint(x: ex, y: ey))
            ctx.strokePath()
        }
    }
}
