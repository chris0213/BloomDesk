import Foundation
import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var store: StudioStore!
    private var mainWindow: NSWindow?
    private var statusItem: NSStatusItem?
    private var widgets: [UUID: WidgetWindowController] = [:]
    private var widgetsHidden = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        store = StudioStore()

        store.onDeploy = { [weak self] arrangement in
            self?.deploy(arrangement)
        }
        store.onFocusWidget = { [weak self] id in
            guard let self = self, let c = self.widgets[id] else { return }
            self.widgetsHidden = false
            c.bringToFront()
            if let item = self.store.deployed.first(where: { $0.id == id }) {
                self.store.current = item
                self.store.selectedFlowerId = nil
            }
        }
        store.onRemoveWidget = { [weak self] id in
            self?.widgets[id]?.close()
            self?.widgets.removeValue(forKey: id)
        }

        setupMainWindow()
        setupStatusBar()

        // 恢复已保存的桌面组件；首次启动自动放一束到桌面
        if store.deployed.isEmpty {
            store.toggleDeploy()
        } else {
            for (i, item) in store.deployed.enumerated() {
                deploy(item, cascadeIndex: i)
            }
        }

        // 常驻运行时跨天检测「每日花语」切换
        Timer.scheduledTimer(withTimeInterval: 600, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let before = self.store.current.id
            let beforeName = self.store.current.name
            self.store.applyDailyRotationIfNeeded()
            if self.store.current.name != beforeName || self.store.current.id != before {
                self.rebuildMenu()
            }
        }

        NSApp.activate(ignoringOtherApps: true)
        mainWindow?.makeKeyAndOrderFront(nil)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    // MARK: 主窗口

    private func setupMainWindow() {
        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1120, height: 740),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered, defer: false
        )
        win.title = "花笺 BloomDesk"
        win.center()
        win.minSize = NSSize(width: 1060, height: 700)
        win.backgroundColor = NSColor(hex: "#F5F2EB")
        win.contentView = NSHostingView(rootView: StudioView(store: store))
        win.isReleasedWhenClosed = false
        mainWindow = win
    }

    private func openMainWindow() {
        if mainWindow == nil { setupMainWindow() }
        NSApp.activate(ignoringOtherApps: true)
        mainWindow?.makeKeyAndOrderFront(nil)
    }

    // MARK: 菜单栏

    private func setupStatusBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem?.button {
            button.image = menuBarIcon()
            button.image?.isTemplate = true
            button.toolTip = "花笺 BloomDesk"
        }
        rebuildMenu()
    }

    private func menuBarIcon() -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let img = NSImage(size: size)
        img.lockFocus()
        let ctx = NSGraphicsContext.current!.cgContext
        ctx.setStrokeColor(NSColor.black.cgColor)
        ctx.setLineWidth(1.4)
        ctx.setLineCap(.round)
        // 极简花瓶 + 三枝花
        ctx.addEllipse(in: CGRect(x: 6.5, y: 2, width: 5, height: 5))
        ctx.strokePath()
        ctx.move(to: CGPoint(x: 9, y: 7))
        ctx.addLine(to: CGPoint(x: 9, y: 11.5))
        ctx.strokePath()
        ctx.move(to: CGPoint(x: 9, y: 11.5))
        ctx.addCurve(to: CGPoint(x: 5.5, y: 16), control1: CGPoint(x: 9, y: 13.5), control2: CGPoint(x: 5.5, y: 14))
        ctx.addLine(to: CGPoint(x: 12.5, y: 16))
        ctx.addCurve(to: CGPoint(x: 9, y: 11.5), control1: CGPoint(x: 12.5, y: 14), control2: CGPoint(x: 9, y: 13.5))
        ctx.strokePath()
        for (x, y) in [(5.0, 13.0), (13.0, 13.5), (9.0, 14.5)] {
            ctx.addEllipse(in: CGRect(x: x - 1.6, y: y - 1.6, width: 3.2, height: 3.2))
            ctx.fillPath()
        }
        img.unlockFocus()
        return img
    }

    private func rebuildMenu() {
        let menu = NSMenu()
        menu.addItem(withTitle: "打开花艺设计台", action: #selector(openStudio), keyEquivalent: "")
        menu.addItem(withTitle: "换一束随机灵感", action: #selector(newInspiration), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: widgetsHidden ? "显示桌面组件" : "隐藏桌面组件",
                     action: #selector(toggleWidgetsVisibility), keyEquivalent: "")
        menu.addItem(.separator())

        if store.deployed.isEmpty {
            let empty = NSMenuItem(title: "桌面上还没有花束", action: nil, keyEquivalent: "")
            empty.isEnabled = false
            menu.addItem(empty)
        } else {
            let header = NSMenuItem(title: "桌面组件", action: nil, keyEquivalent: "")
            header.isEnabled = false
            menu.addItem(header)
            for item in store.deployed {
                let mi = NSMenuItem(title: "  \(item.name)（\(item.size.displayName)）",
                                    action: #selector(focusWidgetAction(_:)), keyEquivalent: "")
                mi.representedObject = item.id
                mi.target = self
                menu.addItem(mi)
            }
        }
        menu.addItem(.separator())
        menu.addItem(withTitle: "退出花笺", action: #selector(quitApp), keyEquivalent: "q")
        statusItem?.menu = menu
    }

    @objc private func openStudio() { openMainWindow() }

    @objc private func newInspiration() {
        store.randomInspiration()
        openMainWindow()
        rebuildMenu()
    }

    @objc private func toggleWidgetsVisibility() {
        widgetsHidden.toggle()
        for c in widgets.values {
            if widgetsHidden { c.window?.orderOut(nil) } else { c.bringToFront() }
        }
        rebuildMenu()
    }

    @objc private func focusWidgetAction(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? UUID else { return }
        store.onFocusWidget?(id)
    }

    @objc private func quitApp() { NSApp.terminate(nil) }

    // MARK: 桌面组件管理

    private func deploy(_ arrangement: Arrangement, cascadeIndex: Int = 0) {
        if let existing = widgets[arrangement.id] {
            existing.update(arrangement)
            if !widgetsHidden { existing.bringToFront() }
        } else {
            let c = WidgetWindowController(arrangement: arrangement,
                                           cascadeIndex: max(cascadeIndex, widgets.count))
            c.onMove = { [weak self] id, origin in
                self?.store.updateWidgetOrigin(id, origin: origin)
            }
            c.onEdit = { [weak self] id in
                guard let self = self else { return }
                if let item = self.store.deployed.first(where: { $0.id == id }) {
                    self.store.current = item
                    self.store.selectedFlowerId = nil
                }
                self.openMainWindow()
            }
            c.onRemove = { [weak self] id in
                self?.store.removeWidget(id)
                self?.rebuildMenu()
            }
            c.onUpdate = { [weak self] updated in
                guard let self = self else { return }
                if let idx = self.store.deployed.firstIndex(where: { $0.id == updated.id }) {
                    self.store.deployed[idx] = updated
                }
                if self.store.current.id == updated.id {
                    self.store.current = updated
                }
                self.store.save()
                self.rebuildMenu()
            }
            widgets[arrangement.id] = c
            if !widgetsHidden { c.showWindow(nil) }
        }
        rebuildMenu()
    }
}
