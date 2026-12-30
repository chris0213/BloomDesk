import Foundation
import AppKit

enum VesselRenderer {

    static func draw(_ ctx: CGContext, vessel: VesselKind, mouth: CGPoint) {
        switch vessel {
        case .cobaltVase: drawCobaltVase(ctx, mouth: mouth)
        case .terracottaVase: drawTerracottaVase(ctx, mouth: mouth)
        case .ivoryRibbedVase: drawIvoryRibbedVase(ctx, mouth: mouth)
        case .glassVase: drawGlassVase(ctx, mouth: mouth)
        case .kraftBouquet: drawBouquet(ctx, mouth: mouth, kraft: true)
        case .linenBouquet: drawBouquet(ctx, mouth: mouth, kraft: false)
        case .stoneCylinder: drawStoneCylinder(ctx, mouth: mouth)
        case .wovenBasket: drawWovenBasket(ctx, mouth: mouth)
        case .celadonVase: drawCobaltVase(ctx, mouth: mouth)
        case .koreanBouquet: drawBouquet(ctx, mouth: mouth, kraft: false)
        case .koreanPink, .koreanSage: drawBouquet(ctx, mouth: mouth, kraft: false)
        }
    }

    private static func drawCobaltVase(_ ctx: CGContext, mouth: CGPoint) {
        let cx = mouth.x
        let top = mouth.y
        let bottom: CGFloat = 505
        let neck: CGFloat = 28
        let belly: CGFloat = 48

        // 瓶身轮廓
        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx - neck, y: top))
        ctx.addCurve(to: CGPoint(x: cx - belly, y: top + 72),
                     control1: CGPoint(x: cx - neck - 6, y: top + 18),
                     control2: CGPoint(x: cx - belly, y: top + 34))
        ctx.addCurve(to: CGPoint(x: cx - belly * 0.72, y: bottom),
                     control1: CGPoint(x: cx - belly, y: top + 132),
                     control2: CGPoint(x: cx - belly * 0.9, y: bottom - 20))
        ctx.addLine(to: CGPoint(x: cx + belly * 0.72, y: bottom))
        ctx.addCurve(to: CGPoint(x: cx + belly, y: top + 72),
                     control1: CGPoint(x: cx + belly * 0.9, y: bottom - 20),
                     control2: CGPoint(x: cx + belly, y: top + 132))
        ctx.addCurve(to: CGPoint(x: cx + neck, y: top),
                     control1: CGPoint(x: cx + belly, y: top + 34),
                     control2: CGPoint(x: cx + neck + 6, y: top + 18))
        ctx.closePath()

        let deep = NSColor(hex: "#0F3378")
        let mid = NSColor(hex: "#1B4FA8")
        let light = NSColor(hex: "#3C72C9")
        DrawUtils.fillGradient(ctx, from: CGPoint(x: cx - belly, y: top + 60),
                               to: CGPoint(x: cx + belly, y: top + 90),
                               colors: [deep, mid, light, mid, deep],
                               locations: [0, 0.22, 0.42, 0.72, 1])
        ctx.setStrokeColor(NSColor(calibratedWhite: 0.18, alpha: 0.35).cgColor)
        ctx.setLineWidth(0.8)
        ctx.strokePath()

        // 釉面竖向高光
        ctx.saveGState()
        ctx.setFillColor(NSColor.white.withAlphaComponent(0.22).cgColor)
        ctx.beginPath()
        ctx.addEllipse(in: CGRect(x: cx - belly * 0.68, y: top + 32, width: 10, height: 112))
        ctx.fillPath()
        ctx.setFillColor(NSColor.white.withAlphaComponent(0.10).cgColor)
        ctx.beginPath()
        ctx.addEllipse(in: CGRect(x: cx - belly * 0.48, y: top + 48, width: 4, height: 78))
        ctx.fillPath()
        ctx.restoreGState()

        drawRim(ctx, cx: cx, y: top, rx: neck, ry: 7,
                outer: NSColor(hex: "#143C87"), inner: NSColor(hex: "#0A2458"))
    }

    private static func drawTerracottaVase(_ ctx: CGContext, mouth: CGPoint) {
        let cx = mouth.x
        let top = mouth.y
        let bottom: CGFloat = 505
        let neck: CGFloat = 32
        let belly: CGFloat = 52

        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx - neck, y: top))
        ctx.addCurve(to: CGPoint(x: cx - belly, y: top + 88),
                     control1: CGPoint(x: cx - neck - 4, y: top + 16),
                     control2: CGPoint(x: cx - belly, y: top + 42))
        ctx.addCurve(to: CGPoint(x: cx - belly * 0.62, y: bottom),
                     control1: CGPoint(x: cx - belly, y: top + 140),
                     control2: CGPoint(x: cx - belly * 0.85, y: bottom - 14))
        ctx.addLine(to: CGPoint(x: cx + belly * 0.62, y: bottom))
        ctx.addCurve(to: CGPoint(x: cx + belly, y: top + 88),
                     control1: CGPoint(x: cx + belly * 0.85, y: bottom - 14),
                     control2: CGPoint(x: cx + belly, y: top + 140))
        ctx.addCurve(to: CGPoint(x: cx + neck, y: top),
                     control1: CGPoint(x: cx + belly, y: top + 42),
                     control2: CGPoint(x: cx + neck + 4, y: top + 16))
        ctx.closePath()

        DrawUtils.fillGradient(ctx, from: CGPoint(x: cx - belly, y: top + 60),
                               to: CGPoint(x: cx + belly, y: top + 90),
                               colors: [NSColor(hex: "#8E4A2F"), NSColor(hex: "#C4734E"),
                                        NSColor(hex: "#D98D64"), NSColor(hex: "#B26340"),
                                        NSColor(hex: "#7C3E27")],
                               locations: [0, 0.22, 0.42, 0.74, 1])

        // 陶土颗粒质感
        for i in 0..<70 {
            let rx = (DrawUtils.deterministicRandom(i * 17 + 3) - 0.5) * belly * 1.55
            let ry = top + 20 + DrawUtils.deterministicRandom(i * 29 + 7) * (bottom - top - 30)
            let r = 0.5 + DrawUtils.deterministicRandom(i * 11) * 0.9
            ctx.beginPath()
            ctx.addEllipse(in: CGRect(x: cx + rx - r, y: ry - r, width: r * 2, height: r * 2))
            ctx.setFillColor(NSColor(calibratedWhite: 0.25, alpha: 0.14).cgColor)
            ctx.fillPath()
        }
        drawRim(ctx, cx: cx, y: top, rx: neck, ry: 6,
                outer: NSColor(hex: "#B76B48"), inner: NSColor(hex: "#6E3622"))
    }

    private static func drawIvoryRibbedVase(_ ctx: CGContext, mouth: CGPoint) {
        let cx = mouth.x
        let top = mouth.y
        let bottom: CGFloat = 505
        let w: CGFloat = 40

        let path = CGMutablePath()
        ctx.beginPath()
        path.move(to: CGPoint(x: cx - w * 0.88, y: top))
        path.addCurve(to: CGPoint(x: cx - w, y: top + 30),
                      control1: CGPoint(x: cx - w * 0.95, y: top + 8),
                      control2: CGPoint(x: cx - w, y: top + 16))
        path.addLine(to: CGPoint(x: cx - w * 0.86, y: bottom - 8))
        path.addQuadCurve(to: CGPoint(x: cx, y: bottom),
                          control: CGPoint(x: cx - w * 0.8, y: bottom))
        path.addQuadCurve(to: CGPoint(x: cx + w * 0.86, y: bottom - 8),
                          control: CGPoint(x: cx + w * 0.8, y: bottom))
        path.addLine(to: CGPoint(x: cx + w, y: top + 30))
        path.addCurve(to: CGPoint(x: cx + w * 0.88, y: top),
                      control1: CGPoint(x: cx + w, y: top + 16),
                      control2: CGPoint(x: cx + w * 0.95, y: top + 8))
        path.closeSubpath()

        ctx.addPath(path)
        DrawUtils.fillGradient(ctx, from: CGPoint(x: cx - w, y: top + 60),
                               to: CGPoint(x: cx + w, y: top + 60),
                               colors: [NSColor(hex: "#D6CBB8"), NSColor(hex: "#F7F2E8"),
                                        NSColor(hex: "#FFFDF8"), NSColor(hex: "#E4D9C6"),
                                        NSColor(hex: "#C8BCA8")],
                               locations: [0, 0.2, 0.42, 0.75, 1])

        // 竖纹棱线
        ctx.saveGState()
        ctx.addPath(path)
        ctx.clip()
        for i in -6...6 {
            let x = cx + CGFloat(i) * 12
            ctx.setStrokeColor(NSColor(calibratedWhite: 0.55, alpha: 0.45).cgColor)
            ctx.setLineWidth(2.2)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: x, y: top))
            ctx.addLine(to: CGPoint(x: x, y: bottom))
            ctx.strokePath()
            ctx.setStrokeColor(NSColor(hex: "#BDB09A").withAlphaComponent(0.32).cgColor)
            ctx.setLineWidth(1.0)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: x + 2.2, y: top))
            ctx.addLine(to: CGPoint(x: x + 2.2, y: bottom))
            ctx.strokePath()
        }
        ctx.restoreGState()
        drawRim(ctx, cx: cx, y: top, rx: w * 0.88, ry: 6,
                outer: NSColor(hex: "#F2ECE0"), inner: NSColor(hex: "#CFC3AE"))
    }

    private static func drawGlassVase(_ ctx: CGContext, mouth: CGPoint) {
        let cx = mouth.x
        let top = mouth.y
        let bottom: CGFloat = 505
        let w: CGFloat = 44

        let path = CGMutablePath()
        ctx.beginPath()
        path.move(to: CGPoint(x: cx - w * 0.82, y: top))
        path.addCurve(to: CGPoint(x: cx - w, y: top + 44),
                      control1: CGPoint(x: cx - w * 0.9, y: top + 12),
                      control2: CGPoint(x: cx - w, y: top + 26))
        path.addCurve(to: CGPoint(x: cx - w * 0.78, y: bottom),
                      control1: CGPoint(x: cx - w, y: top + 120),
                      control2: CGPoint(x: cx - w * 0.9, y: bottom - 12))
        path.addLine(to: CGPoint(x: cx + w * 0.78, y: bottom))
        path.addCurve(to: CGPoint(x: cx + w, y: top + 44),
                      control1: CGPoint(x: cx + w * 0.9, y: bottom - 12),
                      control2: CGPoint(x: cx + w, y: top + 120))
        path.addCurve(to: CGPoint(x: cx + w * 0.82, y: top),
                      control1: CGPoint(x: cx + w, y: top + 26),
                      control2: CGPoint(x: cx + w * 0.9, y: top + 12))
        path.closeSubpath()

        ctx.addPath(path)
        DrawUtils.fillGradient(ctx, from: CGPoint(x: cx - w, y: top + 60),
                               to: CGPoint(x: cx + w, y: top + 60),
                               colors: [NSColor(calibratedRed: 0.72, green: 0.80, blue: 0.78, alpha: 0.34),
                                        NSColor(calibratedRed: 0.95, green: 0.98, blue: 0.97, alpha: 0.20),
                                        NSColor(calibratedRed: 0.68, green: 0.78, blue: 0.76, alpha: 0.30)])
        ctx.setStrokeColor(NSColor(calibratedWhite: 0.72, alpha: 0.85).cgColor)
        ctx.setLineWidth(1.4)
        ctx.strokePath()

        // 水面线
        ctx.setStrokeColor(NSColor(calibratedRed: 0.55, green: 0.68, blue: 0.66, alpha: 0.45).cgColor)
        ctx.setLineWidth(1.0)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx - w * 0.92, y: top + 92))
        ctx.addLine(to: CGPoint(x: cx + w * 0.92, y: top + 92))
        ctx.strokePath()

        // 玻璃高光
        ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.75).cgColor)
        ctx.setLineWidth(4)
        ctx.setLineCap(.round)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx - w * 0.66, y: top + 26))
        ctx.addCurve(to: CGPoint(x: cx - w * 0.72, y: bottom - 36),
                     control1: CGPoint(x: cx - w * 0.84, y: top + 70),
                     control2: CGPoint(x: cx - w * 0.84, y: bottom - 70))
        ctx.strokePath()
        ctx.setLineWidth(1.8)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx + w * 0.62, y: top + 40))
        ctx.addLine(to: CGPoint(x: cx + w * 0.58, y: bottom - 46))
        ctx.strokePath()

        drawRim(ctx, cx: cx, y: top, rx: w * 0.82, ry: 6,
                outer: NSColor(calibratedWhite: 0.85, alpha: 0.7),
                inner: NSColor(calibratedRed: 0.62, green: 0.72, blue: 0.7, alpha: 0.35))
    }

    private static func drawBouquet(_ ctx: CGContext, mouth: CGPoint, kraft: Bool) {
        let cx = mouth.x
        let top = mouth.y
        let paperLight = kraft ? NSColor(hex: "#D9B48A") : NSColor(hex: "#F2EBDD")
        let paperMid = kraft ? NSColor(hex: "#C39B6E") : NSColor(hex: "#E3D9C6")
        let paperDark = kraft ? NSColor(hex: "#A87D52") : NSColor(hex: "#CFC3AC")
        let ribbon = kraft ? NSColor(hex: "#B9332F") : NSColor(hex: "#8E7F68")

        // 后层包装纸（左右张开的尖角）
        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx - 74, y: top - 10))
        ctx.addLine(to: CGPoint(x: cx - 22, y: top + 50))
        ctx.addLine(to: CGPoint(x: cx - 58, y: 520))
        ctx.addLine(to: CGPoint(x: cx - 4, y: 432))
        ctx.addLine(to: CGPoint(x: cx - 74, y: top - 10))
        ctx.closePath()
        ctx.setFillColor(paperDark.cgColor)
        ctx.fillPath()

        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx + 74, y: top - 10))
        ctx.addLine(to: CGPoint(x: cx + 22, y: top + 50))
        ctx.addLine(to: CGPoint(x: cx + 58, y: 520))
        ctx.addLine(to: CGPoint(x: cx + 4, y: 432))
        ctx.addLine(to: CGPoint(x: cx + 74, y: top - 10))
        ctx.closePath()
        ctx.setFillColor(paperDark.cgColor)
        ctx.fillPath()

        // 前层折纸（锥形包裹）
        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx - 70, y: top - 2))
        ctx.addLine(to: CGPoint(x: cx - 12, y: top + 62))
        ctx.addLine(to: CGPoint(x: cx + 12, y: top + 62))
        ctx.addLine(to: CGPoint(x: cx + 70, y: top - 2))
        ctx.addLine(to: CGPoint(x: cx + 26, y: 434))
        ctx.addLine(to: CGPoint(x: cx - 26, y: 434))
        ctx.closePath()
        DrawUtils.fillGradient(ctx, from: CGPoint(x: cx - 90, y: top + 100),
                               to: CGPoint(x: cx + 90, y: top + 100),
                               colors: [paperMid, paperLight, paperLight, paperMid])
        ctx.setStrokeColor(paperDark.withAlphaComponent(0.45).cgColor)
        ctx.setLineWidth(0.7)
        ctx.strokePath()

        // 折痕
        ctx.setStrokeColor(paperDark.withAlphaComponent(0.38).cgColor)
        ctx.setLineWidth(0.8)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx - 70, y: top - 2))
        ctx.addLine(to: CGPoint(x: cx - 26, y: 434))
        ctx.strokePath()
        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx + 70, y: top - 2))
        ctx.addLine(to: CGPoint(x: cx + 26, y: 434))
        ctx.strokePath()

        // 下摆两片纸尾
        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx - 26, y: 434))
        ctx.addLine(to: CGPoint(x: cx - 40, y: 514))
        ctx.addLine(to: CGPoint(x: cx, y: 495))
        ctx.addLine(to: CGPoint(x: cx + 40, y: 514))
        ctx.addLine(to: CGPoint(x: cx + 26, y: 434))
        ctx.closePath()
        ctx.setFillColor(paperLight.cgColor)
        ctx.fillPath()
        ctx.setStrokeColor(paperDark.withAlphaComponent(0.3).cgColor)
        ctx.strokePath()

        // 蝴蝶结丝带
        let tieY: CGFloat = 430
        ctx.setFillColor(ribbon.cgColor)
        ctx.beginPath()
        ctx.addPath(CGPath(roundedRect: CGRect(x: cx - 30, y: tieY - 6, width: 60, height: 12),
                           cornerWidth: 4, cornerHeight: 4, transform: nil))
        ctx.fillPath()

        // 左环
        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx - 4, y: tieY))
        ctx.addCurve(to: CGPoint(x: cx - 38, y: tieY - 20),
                     control1: CGPoint(x: cx - 18, y: tieY - 22),
                     control2: CGPoint(x: cx - 42, y: tieY - 22))
        ctx.addCurve(to: CGPoint(x: cx - 4, y: tieY),
                     control1: CGPoint(x: cx - 34, y: tieY - 2),
                     control2: CGPoint(x: cx - 14, y: tieY + 2))
        ctx.closePath()
        ctx.setFillColor(ribbon.blended(withFraction: 0.12, of: .white)?.cgColor ?? ribbon.cgColor)
        ctx.fillPath()
        // 右环
        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx + 4, y: tieY))
        ctx.addCurve(to: CGPoint(x: cx + 38, y: tieY - 20),
                     control1: CGPoint(x: cx + 18, y: tieY - 22),
                     control2: CGPoint(x: cx + 42, y: tieY - 22))
        ctx.addCurve(to: CGPoint(x: cx + 4, y: tieY),
                     control1: CGPoint(x: cx + 34, y: tieY - 2),
                     control2: CGPoint(x: cx + 14, y: tieY + 2))
        ctx.closePath()
        ctx.fillPath()
        // 飘带
        for side: CGFloat in [-1, 1] {
            ctx.beginPath()
            ctx.move(to: CGPoint(x: cx + side * 5, y: tieY + 3))
            ctx.addLine(to: CGPoint(x: cx + side * 22, y: tieY + 34))
            ctx.addLine(to: CGPoint(x: cx + side * 13, y: tieY + 31))
            ctx.addLine(to: CGPoint(x: cx + side * 1, y: tieY + 4))
            ctx.closePath()
            ctx.setFillColor(ribbon.cgColor)
            ctx.fillPath()
        }
        ctx.beginPath()
        ctx.addEllipse(in: CGRect(x: cx - 6, y: tieY - 6, width: 12, height: 12))
        ctx.setFillColor(ribbon.blended(withFraction: 0.2, of: .black)?.cgColor ?? ribbon.cgColor)
        ctx.fillPath()
    }

    private static func drawStoneCylinder(_ ctx: CGContext, mouth: CGPoint) {
        let cx = mouth.x
        let top = mouth.y
        let bottom: CGFloat = 505
        let w: CGFloat = 44

        let rect = CGRect(x: cx - w, y: top, width: w * 2, height: bottom - top)
        ctx.beginPath()
        ctx.addPath(CGPath(roundedRect: rect, cornerWidth: 4, cornerHeight: 4, transform: nil))
        DrawUtils.fillGradient(ctx, from: CGPoint(x: cx - w, y: top + 60),
                               to: CGPoint(x: cx + w, y: top + 60),
                               colors: [NSColor(hex: "#A6A29A"), NSColor(hex: "#D6D2C9"),
                                        NSColor(hex: "#E7E3DA"), NSColor(hex: "#B7B2A9")],
                               locations: [0, 0.25, 0.5, 1])

        ctx.saveGState()
        ctx.beginPath()
        ctx.addPath(CGPath(roundedRect: rect, cornerWidth: 4, cornerHeight: 4, transform: nil))
        ctx.clip()
        for i in 0..<90 {
            let x = cx - w + DrawUtils.deterministicRandom(i * 23 + 1) * w * 2
            let y = top + DrawUtils.deterministicRandom(i * 37 + 5) * (bottom - top)
            let r = 0.4 + DrawUtils.deterministicRandom(i * 13) * 1.1
            ctx.beginPath()
            ctx.addEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
            ctx.setFillColor(NSColor(calibratedWhite: i % 2 == 0 ? 0.65 : 0.25, alpha: 0.28).cgColor)
            ctx.fillPath()
        }
        ctx.restoreGState()
        drawRim(ctx, cx: cx, y: top, rx: w, ry: 7,
                outer: NSColor(hex: "#D4D0C7"), inner: NSColor(hex: "#8A867E"))
    }

    private static func drawWovenBasket(_ ctx: CGContext, mouth: CGPoint) {
        let cx = mouth.x
        let top = mouth.y
        let bottom: CGFloat = 500
        let topW: CGFloat = 52
        let botW: CGFloat = 42

        let path = CGMutablePath()
        ctx.beginPath()
        path.move(to: CGPoint(x: cx - topW, y: top))
        path.addLine(to: CGPoint(x: cx - botW, y: bottom))
        path.addQuadCurve(to: CGPoint(x: cx + botW, y: bottom), control: CGPoint(x: cx, y: bottom + 8))
        path.addLine(to: CGPoint(x: cx + topW, y: top))
        path.closeSubpath()

        ctx.addPath(path)
        DrawUtils.fillGradient(ctx, from: CGPoint(x: cx - topW, y: top + 60),
                               to: CGPoint(x: cx + topW, y: top + 60),
                               colors: [NSColor(hex: "#9C7246"), NSColor(hex: "#CFA776"),
                                        NSColor(hex: "#E0BC8C"), NSColor(hex: "#B5895B")])

        // 编织纹理
        ctx.saveGState()
        ctx.addPath(path)
        ctx.clip()
        for row in 0..<12 {
            let y = top + 8 + CGFloat(row) * 14
            ctx.setStrokeColor(NSColor(hex: "#8F653D").withAlphaComponent(0.42).cgColor)
            ctx.setLineWidth(2.2)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: cx - topW - 4, y: y))
            ctx.addLine(to: CGPoint(x: cx + topW + 4, y: y))
            ctx.strokePath()
            ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.22).cgColor)
            ctx.setLineWidth(1.0)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: cx - topW - 4, y: y + 2.4))
            ctx.addLine(to: CGPoint(x: cx + topW + 4, y: y + 2.4))
            ctx.strokePath()
            for col in 0..<9 {
                let x = cx - topW + CGFloat(col) * 13 + (row % 2 == 0 ? 0 : 6)
                ctx.setStrokeColor(NSColor(hex: "#8F653D").withAlphaComponent(0.28).cgColor)
                ctx.setLineWidth(1.6)
                ctx.beginPath()
                ctx.move(to: CGPoint(x: x, y: y - 7))
                ctx.addLine(to: CGPoint(x: x + 3, y: y + 7))
                ctx.strokePath()
            }
        }
        ctx.restoreGState()
        // 口沿粗编
        ctx.setStrokeColor(NSColor(hex: "#B88C5E").cgColor)
        ctx.setLineWidth(7)
        ctx.beginPath()
        ctx.addEllipse(in: CGRect(x: cx - topW, y: top - 5, width: topW * 2, height: 12))
        ctx.strokePath()
        drawRim(ctx, cx: cx, y: top, rx: topW - 4, ry: 4,
                outer: NSColor(hex: "#CFA776"), inner: NSColor(hex: "#6E4C2B"))
    }

    private static func drawRim(_ ctx: CGContext, cx: CGFloat, y: CGFloat,
                                rx: CGFloat, ry: CGFloat,
                                outer: NSColor, inner: NSColor) {
        ctx.beginPath()
        ctx.addEllipse(in: CGRect(x: cx - rx, y: y - ry, width: rx * 2, height: ry * 2))
        ctx.setFillColor(outer.cgColor)
        ctx.fillPath()
        ctx.beginPath()
        ctx.addEllipse(in: CGRect(x: cx - rx + 3, y: y - ry + 1.6,
                                  width: (rx - 3) * 2, height: (ry - 1.6) * 2))
        ctx.setFillColor(inner.cgColor)
        ctx.fillPath()
    }
}
