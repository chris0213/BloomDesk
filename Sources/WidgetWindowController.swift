import Foundation
import AppKit

final class WidgetHostView: NSView {
    var canvas: ArrangementCanvasView
    var onEdit: (() -> Void)?
    var onRemove: (() -> Void)?
    var onChangeSize: ((WidgetSize) -> Void)?
    var onChangeLevel: ((WidgetLevelMode) -> Void)?
    var onToggleBackdrop: (() -> Void)?
    var onToggleSway: (() -> Void)?
    private var lastClick: TimeInterval = 0

    init(arrangement: Arrangement) {
        canvas = ArrangementCanvasView(arrangement: arrangement,
                                       interactive: false,
                                       animates: arrangement.swayEnabled)
        super.init(frame: .zero)
        wantsLayer = true
        layer?.backgroundColor = .clear
        addSubview(canvas)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    override func layout() {
        super.layout()
        canvas.frame = bounds
    }

    func update(_ arrangement: Arrangement) {
        canvas.update(arrangement: arrangement, animates: arrangement.swayEnabled)
        if let tone = arrangement.backdrop.nsColor {
            layer?.backgroundColor = tone.cgColor
            layer?.cornerRadius = 14
            wantsLayer = true
        } else {
            layer?.backgroundColor = .clear
            layer?.cornerRadius = 0
        }
    }

    override func mouseDown(with event: NSEvent) {
        let now = event.timestamp
        if now - lastClick < 0.35 {
            lastClick = 0
            onEdit?()
            return
        }
        lastClick = now
        window?.performDrag(with: event)
    }

    override func rightMouseDown(with event: NSEvent) {
        let menu = NSMenu()

        let edit = NSMenuItem(title: "编辑这束花", action: #selector(editAction), keyEquivalent: "")
        edit.target = self
        menu.addItem(edit)
        menu.addItem(.separator())

        let sizeMenu = NSMenu()
        for s in WidgetSize.allCases {
            let item = NSMenuItem(title: s.displayName, action: #selector(sizeAction(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = s
            sizeMenu.addItem(item)
        }
        let sizeItem = NSMenuItem(title: "尺寸", action: nil, keyEquivalent: "")
        sizeItem.submenu = sizeMenu
        menu.addItem(sizeItem)

        let levelMenu = NSMenu()
        for m in WidgetLevelMode.allCases {
            let item = NSMenuItem(title: m.displayName, action: #selector(levelAction(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = m
            levelMenu.addItem(item)
        }
        let levelItem = NSMenuItem(title: "层级", action: nil, keyEquivalent: "")
        levelItem.submenu = levelMenu
        menu.addItem(levelItem)

        let backdrop = NSMenuItem(title: "切换背景（透明 / 纸白 / 米杏 / 浅灰 / 淡蓝）",
                                  action: #selector(backdropAction), keyEquivalent: "")
        backdrop.target = self
        menu.addItem(backdrop)

        let sway = NSMenuItem(title: "切换微风动画", action: #selector(swayAction), keyEquivalent: "")
        sway.target = self
        menu.addItem(sway)
        menu.addItem(.separator())

        let remove = NSMenuItem(title: "从桌面移除", action: #selector(removeAction), keyEquivalent: "")
        remove.target = self
        menu.addItem(remove)

        NSMenu.popUpContextMenu(menu, with: event, for: self)
    }

    @objc private func editAction() { onEdit?() }
    @objc private func removeAction() { onRemove?() }
    @objc private func sizeAction(_ sender: NSMenuItem) {
        if let s = sender.representedObject as? WidgetSize { onChangeSize?(s) }
    }
    @objc private func levelAction(_ sender: NSMenuItem) {
        if let m = sender.representedObject as? WidgetLevelMode { onChangeLevel?(m) }
    }
    @objc private func backdropAction() { onToggleBackdrop?() }
    @objc private func swayAction() { onToggleSway?() }
}

final class WidgetWindowController: NSWindowController, NSWindowDelegate {
    let arrangementID: UUID
    private var arrangement: Arrangement
    private var host: WidgetHostView
    var onMove: ((UUID, StoredPoint) -> Void)?
    var onEdit: ((UUID) -> Void)?
    var onRemove: ((UUID) -> Void)?
    var onUpdate: ((Arrangement) -> Void)?

    init(arrangement: Arrangement, cascadeIndex: Int = 0) {
        self.arrangementID = arrangement.id
        self.arrangement = arrangement
        let size = NSSize(width: arrangement.size.width, height: arrangement.size.height)

        let win = NSWindow(contentRect: NSRect(origin: .zero, size: size),
                           styleMask: [.borderless, .nonactivatingPanel],
                           backing: .buffered, defer: false)
        win.isOpaque = false
        win.backgroundColor = .clear
        win.hasShadow = false
        win.isMovableByWindowBackground = true
        win.isReleasedWhenClosed = false
        win.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        let host = WidgetHostView(arrangement: arrangement)
        win.contentView = host
        self.host = host

        super.init(window: win)
        win.delegate = self

        if let origin = arrangement.origin {
            win.setFrameOrigin(NSPoint(x: origin.x, y: origin.y))
        } else {
            let screen = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
            let x = screen.maxX - size.width - 36 - CGFloat(cascadeIndex % 4) * 34
            let y = screen.maxY - size.height - 46 - CGFloat(cascadeIndex % 4) * 28
            win.setFrameOrigin(NSPoint(x: x, y: y))
        }
        applyLevel(arrangement.levelMode)
        host.update(arrangement)
        bindHost()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    private func bindHost() {
        host.onEdit = { [weak self] in guard let self = self else { return }; self.onEdit?(self.arrangementID) }
        host.onRemove = { [weak self] in guard let self = self else { return }; self.onRemove?(self.arrangementID) }
        host.onChangeSize = { [weak self] s in
            guard let self = self else { return }
            self.arrangement.size = s
            self.onUpdate?(self.arrangement)
        }
        host.onChangeLevel = { [weak self] m in
            guard let self = self else { return }
            self.arrangement.levelMode = m
            self.applyLevel(m)
            self.onUpdate?(self.arrangement)
        }
        host.onToggleBackdrop = { [weak self] in
            guard let self = self else { return }
            let all = BackdropTone.allCases
            if let i = all.firstIndex(of: self.arrangement.backdrop) {
                self.arrangement.backdrop = all[(i + 1) % all.count]
            }
            self.host.update(self.arrangement)
            self.onUpdate?(self.arrangement)
        }
        host.onToggleSway = { [weak self] in
            guard let self = self else { return }
            self.arrangement.swayEnabled.toggle()
            self.host.update(self.arrangement)
            self.onUpdate?(self.arrangement)
        }
    }

    func applyLevel(_ mode: WidgetLevelMode) {
        switch mode {
        case .desktop:
            // 苹果原生小组件同款层级：位于桌面图标之上、普通窗口之下，
            // 既能贴合桌面又保持可点击拖动
            let iconLevel = CGWindowLevelForKey(.desktopIconWindow)
            window?.level = NSWindow.Level(rawValue: Int(iconLevel) + 1)
        case .floating:
            window?.level = .floating
        }
    }

    func update(_ arrangement: Arrangement) {
        self.arrangement = arrangement
        let newSize = NSSize(width: arrangement.size.width, height: arrangement.size.height)
        if let win = window, win.frame.size != newSize {
            let old = win.frame
            win.setFrame(NSRect(x: old.origin.x, y: old.origin.y + old.height - newSize.height,
                                width: newSize.width, height: newSize.height), display: true)
        }
        applyLevel(arrangement.levelMode)
        host.update(arrangement)
    }

    func bringToFront() {
        window?.orderFrontRegardless()
    }

    func windowDidMove(_ notification: Notification) {
        guard let win = window else { return }
        onMove?(arrangementID, StoredPoint(x: Double(win.frame.origin.x),
                                           y: Double(win.frame.origin.y)))
    }
}
