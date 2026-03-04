import AppKit
import HotKey

@main @MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var panel: OverlayPanel!
    private var menuView: MenuView!
    private var model: MenuModel!
    private var hotKey: HotKey!
    private var statusItem: NSStatusItem!
    private var keyMonitor: Any?

    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let config = loadConfig()
        model = MenuModel(entries: config.menu)
        panel = OverlayPanel()
        menuView = MenuView(style: config.style)
        panel.contentView = menuView

        setupStatusBar()
        setupHotKey(config.hotkey)
        setupKeyMonitor()

        NotificationCenter.default.addObserver(
            forName: NSWindow.didResignKeyNotification,
            object: panel,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.hidePanel()
            }
        }
    }

    private func setupStatusBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "command.square", accessibilityDescription: "mac-which-key")
        }

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Quit mac-which-key", action: #selector(quitApp), keyEquivalent: "q"))
        statusItem.menu = menu
    }

    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    private func setupHotKey(_ config: HotkeyConfig?) {
        let combo: KeyCombo
        if let config = config {
            combo = keyCombo(from: config)
        } else {
            combo = KeyCombo(key: .space, modifiers: [.control])
        }
        hotKey = HotKey(keyCombo: combo)
        hotKey.keyDownHandler = { [weak self] in
            self?.togglePanel()
        }
    }

    private func keyCombo(from config: HotkeyConfig) -> KeyCombo {
        var mods: NSEvent.ModifierFlags = []
        for mod in config.modifiers {
            switch mod.lowercased() {
            case "cmd", "command": mods.insert(.command)
            case "ctrl", "control": mods.insert(.control)
            case "option", "alt": mods.insert(.option)
            case "shift": mods.insert(.shift)
            default: break
            }
        }
        let key = Key(string: config.key) ?? .space
        return KeyCombo(key: key, modifiers: mods)
    }

    private func togglePanel() {
        if panel.isVisible {
            hidePanel()
        } else {
            showPanel()
        }
    }

    private func showPanel() {
        model.resetToRoot()
        showCurrentPage()
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func hidePanel() {
        panel.orderOut(nil)
    }

    private func showCurrentPage() {
        let page = model.currentPage
        menuView.page = page
        let size = menuView.calculateSize(for: page)
        panel.resizeAndCenter(to: size)
        menuView.needsDisplay = true
    }

    private func executeCommand(_ cmd: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = ["-c", cmd]
        do {
            try process.run()
        } catch {
            fputs("Error running command: \(error)\n", stderr)
        }
    }

    private func setupKeyMonitor() {
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event -> NSEvent? in
            guard let self = self else { return event }
            let chars = event.charactersIgnoringModifiers ?? ""

            // Escape
            if event.keyCode == 53 {
                if self.model.currentPage.parentIndex != nil {
                    if self.model.goBack() {
                        self.showCurrentPage()
                    }
                } else {
                    self.hidePanel()
                }
                return nil
            }

            // Backspace
            if event.keyCode == 51 {
                if self.model.goBack() {
                    self.showCurrentPage()
                }
                return nil
            }

            // Match key
            if let action = self.model.handleKey(chars) {
                switch action {
                case .exec(let cmd):
                    self.hidePanel()
                    self.executeCommand(cmd)
                case .submenu:
                    self.showCurrentPage()
                case .hide:
                    self.hidePanel()
                case .quit:
                    NSApplication.shared.terminate(nil)
                }
            }

            return nil
        }
    }
}
