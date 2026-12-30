import AppKit

// MARK: - 心意卡片导出
// 把当前花束（含吊牌）+ 附言合成为一张 3:4 高清卡片图，
// 可复制到剪贴板或保存为 PNG，便于发给朋友。纯本地，无网络。

enum CardExporter {
    static let cardWidth: CGFloat = 1200
    static let cardHeight: CGFloat = 1600

    /// 渲染一张卡片图（像素尺寸随本机 Retina 倍率，通常为 2400×3200）
    static func render(_ arrangement: Arrangement) -> NSImage {
        var copy = arrangement
        // 卡片自带奶油纸底，忽略用户在桌面组件上选择的背景色调
        copy.backdrop = .clear
        copy.swayEnabled = false

        let view = CardView(frame: NSRect(x: 0, y: 0, width: cardWidth, height: cardHeight))
        view.arrangement = copy
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else {
            return NSImage(size: view.bounds.size)
        }
        view.cacheDisplay(in: view.bounds, to: rep)
        let image = NSImage(size: view.bounds.size)
        image.addRepresentation(rep)
        return image
    }

    static func pngData(_ arrangement: Arrangement) -> Data? {
        let image = render(arrangement)
        guard let tiff = image.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff) else { return nil }
        return rep.representation(using: .png, properties: [:])
    }

    static func copyToPasteboard(_ arrangement: Arrangement) {
        let image = render(arrangement)
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.writeObjects([image])
    }

    @discardableResult
    static func saveWithPanel(_ arrangement: Arrangement) -> Bool {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        panel.canCreateDirectories = true
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        let safeName = arrangement.name
            .components(separatedBy: CharacterSet(charactersIn: "/\\?%*|\"<>:"))
            .joined(separator: "_")
        panel.nameFieldStringValue = "花笺-\(safeName)-\(formatter.string(from: Date())).png"
        panel.message = "导出心意卡片 PNG（3:4 高清）"
        guard panel.runModal() == .OK, let url = panel.url,
              let data = pngData(arrangement) else { return false }
        do {
            try data.write(to: url)
            return true
        } catch {
            let alert = NSAlert()
            alert.alertStyle = .warning
            alert.messageText = "保存失败"
            alert.informativeText = error.localizedDescription
            alert.runModal()
            return false
        }
    }
}

// MARK: - 卡片视图（翻转坐标，与工作室画布一致）

private final class CardView: NSView {
    var arrangement: Arrangement!

    override var isFlipped: Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        let W = CardExporter.cardWidth
        let H = CardExporter.cardHeight

        // 1. 奶油纸底
        ctx.setFillColor(NSColor(hex: "#FAF5EA").cgColor)
        ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))

        // 顶部柔和光晕，模拟花店柔光（起始半径必须为 0，否则内圈会出现实色圆盘）
        if let glow = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [
            NSColor.white.withAlphaComponent(0.45).cgColor,
            NSColor.white.withAlphaComponent(0.0).cgColor
        ] as CFArray, locations: [0, 1]) {
            ctx.drawRadialGradient(glow,
                                   startCenter: CGPoint(x: W / 2, y: 330), startRadius: 0,
                                   endCenter: CGPoint(x: W / 2, y: 330), endRadius: 720,
                                   options: [])
        }

        // 2. 双层墨绿细线框
        ctx.setStrokeColor(NSColor(hex: "#203F34").withAlphaComponent(0.55).cgColor)
        ctx.setLineWidth(2)
        ctx.stroke(CGRect(x: 36, y: 36, width: W - 72, height: H - 72))
        ctx.setStrokeColor(NSColor(hex: "#203F34").withAlphaComponent(0.28).cgColor)
        ctx.setLineWidth(0.8)
        ctx.stroke(CGRect(x: 48, y: 48, width: W - 96, height: H - 96))

        drawHeader(ctx, width: W)

        // 3. 花束本体（PhotoRenderer 在 720×1008 区域内等比绘制 400×560 画布）
        ctx.saveGState()
        ctx.translateBy(x: 240, y: 226)
        PhotoRenderer.draw(arrangement, in: ctx, targetSize: CGSize(width: 720, height: 1008))
        ctx.restoreGState()

        drawMessageBlock(width: W)
        drawFooter(ctx, width: W, height: H)
        drawSeal(ctx)
    }

    // MARK: 页眉

    private func drawHeader(_ ctx: CGContext, width W: CGFloat) {
        let center = NSMutableParagraphStyle()
        center.alignment = .center

        let titleFont = NSFont(name: "Songti SC Bold", size: 52)
            ?? NSFont(name: "Songti SC", size: 52)
            ?? NSFont.systemFont(ofSize: 48, weight: .semibold)
        ("花 笺" as NSString).draw(in: CGRect(x: 0, y: 84, width: W, height: 66),
                                  withAttributes: [
                                    .font: titleFont,
                                    .foregroundColor: NSColor(hex: "#203F34"),
                                    .paragraphStyle: center
                                  ])

        let latinFont = NSFont(name: "Avenir-Medium", size: 19)
            ?? NSFont.systemFont(ofSize: 18, weight: .medium)
        ("B L O O M D E S K" as NSString).draw(in: CGRect(x: 0, y: 158, width: W, height: 28),
                                              withAttributes: [
                                                .font: latinFont,
                                                .foregroundColor: NSColor(hex: "#7C8774"),
                                                .kern: 4,
                                                .paragraphStyle: center
                                              ])

        // 装饰分隔线 + 菱形
        ctx.setStrokeColor(NSColor(hex: "#203F34").withAlphaComponent(0.45).cgColor)
        ctx.setLineWidth(1.2)
        ctx.move(to: CGPoint(x: 470, y: 212))
        ctx.addLine(to: CGPoint(x: 578, y: 212))
        ctx.move(to: CGPoint(x: 622, y: 212))
        ctx.addLine(to: CGPoint(x: 730, y: 212))
        ctx.strokePath()
        ctx.setFillColor(NSColor(hex: "#B04A3A").cgColor)
        let diamond = NSBezierPath()
        diamond.move(to: CGPoint(x: 600, y: 205))
        diamond.line(to: CGPoint(x: 607, y: 212))
        diamond.line(to: CGPoint(x: 600, y: 219))
        diamond.line(to: CGPoint(x: 593, y: 212))
        diamond.close()
        diamond.fill()
    }

    // MARK: 祝福语 + 附言

    private func drawMessageBlock(width W: CGFloat) {
        let center = NSMutableParagraphStyle()
        center.alignment = .center
        center.lineBreakMode = .byWordWrapping

        let phrase = arrangement.cardSubtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        var cursorY: CGFloat = 1250

        if !phrase.isEmpty {
            let phraseFont = NSFont(name: "Songti SC Bold", size: 42)
                ?? NSFont(name: "Songti SC", size: 42)
                ?? NSFont.systemFont(ofSize: 38, weight: .semibold)
            (phrase as NSString).draw(in: CGRect(x: 120, y: cursorY, width: W - 240, height: 58),
                                      withAttributes: [
                                        .font: phraseFont,
                                        .foregroundColor: NSColor(hex: "#203F34"),
                                        .paragraphStyle: center
                                      ])
            cursorY += 66
        }

        let message = (arrangement.cardMessage ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !message.isEmpty else { return }

        // 附言区域 y: 1320...1484（页脚分隔线在 1490），最多 164pt 高；
        // 从 24pt 起逐号缩小，直到整段文字完整落入区域
        let maxWidth: CGFloat = 880
        let maxHeight: CGFloat = 164
        let para = NSMutableParagraphStyle()
        para.alignment = .center
        para.lineSpacing = 8
        para.lineBreakMode = .byWordWrapping

        var fontSize: CGFloat = 24
        var font = NSFont(name: "Songti SC", size: fontSize)
            ?? NSFont.systemFont(ofSize: fontSize)
        var textHeight: CGFloat = 0
        while fontSize > 15 {
            font = NSFont(name: "Songti SC", size: fontSize)
                ?? NSFont.systemFont(ofSize: fontSize)
            let rect = (message as NSString).boundingRect(
                with: CGSize(width: maxWidth, height: CGFloat.greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                attributes: [.font: font, .paragraphStyle: para])
            textHeight = ceil(rect.height)
            if textHeight <= maxHeight { break }
            fontSize -= 1
        }

        (message as NSString).draw(
            in: CGRect(x: (W - maxWidth) / 2, y: 1320, width: maxWidth, height: maxHeight),
            withAttributes: [
                .font: font,
                .foregroundColor: NSColor(hex: "#46534B"),
                .paragraphStyle: para
            ])
    }

    // MARK: 页脚

    private func drawFooter(_ ctx: CGContext, width W: CGFloat, height H: CGFloat) {
        let y: CGFloat = H - 92
        ctx.setStrokeColor(NSColor(hex: "#203F34").withAlphaComponent(0.22).cgColor)
        ctx.setLineWidth(0.8)
        ctx.move(to: CGPoint(x: 180, y: y - 18))
        ctx.addLine(to: CGPoint(x: W - 180, y: y - 18))
        ctx.strokePath()

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy 年 M 月 d 日"
        let text = "花笺 BloomDesk · 桌面花艺工作室 · \(formatter.string(from: Date()))"
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        (text as NSString).draw(in: CGRect(x: 0, y: y, width: W, height: 26),
                               withAttributes: [
                                .font: NSFont.systemFont(ofSize: 16, weight: .regular),
                                .foregroundColor: NSColor(hex: "#8A9184"),
                                .paragraphStyle: style
                               ])
    }

    // MARK: 朱红印章

    private func drawSeal(_ ctx: CGContext) {
        let rect = CGRect(x: 1056, y: 1452, width: 56, height: 56)
        let path = NSBezierPath(roundedRect: rect, xRadius: 7, yRadius: 7)
        NSColor(hex: "#B04A3A").setFill()
        path.fill()
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        ("笺" as NSString).draw(in: CGRect(x: rect.minX, y: rect.minY + 9,
                                          width: rect.width, height: 40),
                               withAttributes: [
                                .font: NSFont(name: "Songti SC Bold", size: 32)
                                    ?? NSFont.systemFont(ofSize: 30, weight: .bold),
                                .foregroundColor: NSColor(hex: "#FBF3E4"),
                                .paragraphStyle: style
                               ])
    }
}
