import Foundation
import AppKit
import SwiftUI

final class ArrangementCanvasView: NSView {
    var arrangement: Arrangement
    var interactive: Bool = true
    var animates: Bool = false
    var onSelect: ((UUID?) -> Void)?
    var onEdit: ((Arrangement) -> Void)?

    private var selectedId: UUID?
    private var draggingId: UUID?
    private var swayTime: CGFloat = 0
    private var timer: Timer?

    init(arrangement: Arrangement, interactive: Bool = true, animates: Bool = false) {
        self.arrangement = arrangement
        self.interactive = interactive
        self.animates = animates
        super.init(frame: .zero)
        wantsLayer = true
        layer?.backgroundColor = .clear
        setupTimer()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    override var isFlipped: Bool { true }

    deinit { timer?.invalidate() }

    func update(arrangement: Arrangement, selectedId: UUID? = nil, animates: Bool? = nil) {
        self.arrangement = arrangement
        self.selectedId = selectedId
        if let a = animates { self.animates = a }
        setupTimer()
        needsDisplay = true
    }

    private func setupTimer() {
        if animates {
            if timer == nil {
                timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
                    guard let self = self, self.window != nil else { return }
                    self.swayTime += 0.055
                    self.needsDisplay = true
                }
            }
        } else {
            timer?.invalidate()
            timer = nil
            swayTime = 0
        }
    }

    override var acceptsFirstResponder: Bool { interactive }

    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        let sway: CGFloat = animates ? swayTime : 0
        PhotoRenderer.draw(arrangement, in: ctx, targetSize: bounds.size, sway: sway)

        // 选中花头高亮环
        if interactive, let sid = selectedId,
           let f = arrangement.flowers.first(where: { $0.id == sid }) {
            let geo = FlowerRenderer.geometry(for: f, vessel: arrangement.vessel, sway: sway)
            let r = f.kind.baseRadius * CGFloat(f.scale) * 1.22 + 6
            ctx.saveGState()
            ctx.setStrokeColor(NSColor(hex: "#1B4FA8").withAlphaComponent(0.85).cgColor)
            ctx.setLineWidth(1.4)
            ctx.setLineDash(phase: 0, lengths: [4, 3])
            ctx.addEllipse(in: CGRect(x: geo.head.x - r, y: geo.head.y - r, width: r * 2, height: r * 2))
            ctx.strokePath()
            ctx.restoreGState()
        }
    }

    // MARK: 坐标转换

    private func logicalPoint(from event: NSEvent) -> CGPoint {
        let p = convert(event.locationInWindow, from: nil)
        let scale = min(bounds.width / FlowerRenderer.canvasWidth,
                        bounds.height / FlowerRenderer.canvasHeight)
        let ox = (bounds.width - FlowerRenderer.canvasWidth * scale) / 2
        let oy = (bounds.height - FlowerRenderer.canvasHeight * scale) / 2
        return CGPoint(x: (p.x - ox) / scale, y: (p.y - oy) / scale)
    }

    private func hitTestFlower(at logical: CGPoint) -> UUID? {
        let sway: CGFloat = animates ? swayTime : 0
        for f in arrangement.flowers.sorted(by: { $0.layer > $1.layer }) {
            let geo = FlowerRenderer.geometry(for: f, vessel: arrangement.vessel, sway: sway)
            let r = f.kind.baseRadius * CGFloat(f.scale) * 1.15 + 5
            let dx = logical.x - geo.head.x
            let dy = logical.y - geo.head.y
            if dx * dx + dy * dy <= r * r {
                return f.id
            }
        }
        return nil
    }

    override func mouseDown(with event: NSEvent) {
        guard interactive else { return }
        becomeFirstResponder()
        let p = logicalPoint(from: event)
        if let hit = hitTestFlower(at: p) {
            selectedId = hit
            draggingId = hit
            onSelect?(hit)
            needsDisplay = true
        } else {
            selectedId = nil
            onSelect?(nil)
            needsDisplay = true
        }
    }

    override func mouseDragged(with event: NSEvent) {
        guard interactive, let did = draggingId else { return }
        let p = logicalPoint(from: event)
        let mouth = arrangement.vessel.mouthPoint
        let half = arrangement.vessel.mouthHalfWidth
        guard let idx = arrangement.flowers.firstIndex(where: { $0.id == did }) else { return }
        var f = arrangement.flowers[idx]
        let newHeadX = max(-2.8, min(2.8, (p.x - mouth.x) / half))
        let newHeadY = max(0.12, min(1.35, (mouth.y - p.y) / 230))
        f.headX = Double(newHeadX)
        f.headY = Double(newHeadY)
        f.rootX = Double(max(-0.7, min(0.7, newHeadX * 0.32)))
        f.tilt = Double(newHeadX * 18)
        arrangement.flowers[idx] = f
        onEdit?(arrangement)
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        draggingId = nil
    }

    override func scrollWheel(with event: NSEvent) {
        guard interactive, let sid = selectedId,
              let idx = arrangement.flowers.firstIndex(where: { $0.id == sid }) else { return }
        let delta = -event.deltaY * 0.004
        arrangement.flowers[idx].scale = Double(max(0.55, min(1.75,
            CGFloat(arrangement.flowers[idx].scale) + delta)))
        onEdit?(arrangement)
        needsDisplay = true
    }

    override func keyDown(with event: NSEvent) {
        guard interactive else { return }
        if event.keyCode == 51 || event.keyCode == 117 { // Delete / Backspace
            deleteSelected()
        } else {
            super.keyDown(with: event)
        }
    }

    func deleteSelected() {
        guard let sid = selectedId else { return }
        arrangement.flowers.removeAll { $0.id == sid }
        selectedId = nil
        onSelect?(nil)
        onEdit?(arrangement)
        needsDisplay = true
    }

    func deleteSelectedIfAny() {
        if selectedId != nil { deleteSelected() }
    }
}

struct ArrangementCanvas: NSViewRepresentable {
    let arrangement: Arrangement
    var selectedId: UUID?
    var interactive: Bool = true
    var animates: Bool = false
    var onSelect: ((UUID?) -> Void)?
    var onEdit: ((Arrangement) -> Void)?

    func makeNSView(context: Context) -> ArrangementCanvasView {
        let v = ArrangementCanvasView(arrangement: arrangement,
                                      interactive: interactive, animates: animates)
        v.onSelect = onSelect
        v.onEdit = onEdit
        return v
    }

    func updateNSView(_ nsView: ArrangementCanvasView, context: Context) {
        nsView.onSelect = onSelect
        nsView.onEdit = onEdit
        nsView.update(arrangement: arrangement, selectedId: selectedId, animates: animates)
    }
}
