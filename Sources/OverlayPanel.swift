import AppKit

class OverlayPanel: NSPanel {
    init() {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 300, height: 200),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        level = .floating
        isOpaque = false
        hasShadow = true
        backgroundColor = .clear
        isMovableByWindowBackground = false
    }

    override var canBecomeKey: Bool { true }

    func centerOnScreen() {
        guard let screen = NSScreen.main else { return }
        let screenFrame = screen.visibleFrame
        let panelFrame = frame
        let x = screenFrame.midX - panelFrame.width / 2
        let y = screenFrame.midY - panelFrame.height / 2
        setFrameOrigin(NSPoint(x: x, y: y))
    }

    func resizeAndCenter(to size: NSSize) {
        setContentSize(size)
        centerOnScreen()
    }
}
