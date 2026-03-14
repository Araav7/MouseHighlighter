import AppKit
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var overlayWindow: OverlayWindow!
    private var mouseTracker: MouseTracker!
    private var settingsPopover: NSPopover?
    let settings = SettingsModel()

    func applicationDidFinishLaunching(_ notification: Notification) {
        let runningInstances = NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier!)
        if runningInstances.count > 1 {
            NSApp.terminate(nil)
            return
        }

        NSApp.setActivationPolicy(.accessory)
        requestAccessibilityIfNeeded()
        setupStatusBar()
        setupOverlay()
        setupMouseTracking()
    }

    private func setupStatusBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        updateStatusIcon()
        if let button = statusItem.button {
            button.target = self
            button.action = #selector(statusBarClicked(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
    }

    private func setupOverlay() {
        overlayWindow = OverlayWindow()
        overlayWindow.orderFrontRegardless()
    }

    private func setupMouseTracking() {
        mouseTracker = MouseTracker()
        mouseTracker.onMouseMove = { [weak self] point in
            guard let self = self else { return }
            self.overlayWindow.updateCircle(
                at: point,
                radius: self.settings.radius,
                thickness: self.settings.thickness,
                color: NSColor(self.settings.color),
                isVisible: self.settings.isEnabled
            )
        }
        mouseTracker.start()
    }

    @objc private func statusBarClicked(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else { return }
        if event.type == .rightMouseUp {
            showContextMenu()
        } else {
            togglePopover(sender)
        }
    }

    private func togglePopover(_ sender: NSStatusBarButton) {
        if let popover = settingsPopover, popover.isShown {
            popover.performClose(nil)
        } else {
            showSettingsPopover(sender)
        }
    }

    private func showSettingsPopover(_ sender: NSStatusBarButton) {
        if settingsPopover == nil {
            let popover = NSPopover()
            popover.contentSize = NSSize(width: 280, height: 460)
            popover.behavior = .transient
            popover.contentViewController = NSHostingController(
                rootView: SettingsView(settings: settings)
            )
            settingsPopover = popover
        }
        settingsPopover?.show(relativeTo: sender.bounds, of: sender, preferredEdge: .minY)
    }

    private func showContextMenu() {
        let menu = NSMenu()
        let toggleTitle = settings.isEnabled ? "Hide Highlighter" : "Show Highlighter"
        menu.addItem(NSMenuItem(title: toggleTitle, action: #selector(toggleHighlighter), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit Mouse Highlighter", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func toggleHighlighter() {
        settings.isEnabled.toggle()
        updateStatusIcon()
    }

    func updateStatusIcon() {
        let name = settings.isEnabled ? "circle.dashed" : "circle.slash"
        statusItem.button?.image = NSImage(systemSymbolName: name, accessibilityDescription: "Mouse Highlighter")
    }

    private func requestAccessibilityIfNeeded() {
        let trusted = AXIsProcessTrusted()
        if !trusted {
            let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
            _ = AXIsProcessTrustedWithOptions(options)
        }
    }
}
