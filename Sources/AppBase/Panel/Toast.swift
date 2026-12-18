import AppKit

public enum Toast {
    private static let label = NSTextField.label(weight: .medium)
    private static var timer: Timer?

    private static let panel: NSPanel = {
        let content = NSView()
        content.pin(label, insets: NSEdgeInsets(top: 10, left: 20, bottom: 10, right: 20))

        let panel = NSPanel.overlay(level: .statusBar)
        panel.hasShadow = true
        panel.contentView = NSGlassEffectView.surface(radius: 19, content: content)

        return panel
    }()

    public static func show(_ text: String) {
        guard let area = NSScreen.main?.visibleFrame else { return }

        label.stringValue = text

        let size = CGSize(width: label.fittingSize.width + 40, height: 38)
        panel.setFrame(CGRect(x: area.midX - size.width / 2, y: area.minY + 64, width: size.width, height: size.height), display: true)

        if !panel.isVisible {
            panel.alphaValue = 0
            panel.orderFrontRegardless()
        }

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.12
            panel.animator().alphaValue = 1
        }

        NSAccessibility.post(element: NSApp as Any, notification: .announcementRequested, userInfo: [.announcement: text])

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 2.4, repeats: false) { _ in
            MainActor.assumeIsolated { hide() }
        }
    }

    private static func hide() {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.25
            panel.animator().alphaValue = 0
        } completionHandler: {
            MainActor.assumeIsolated {
                guard panel.alphaValue == 0 else { return }

                panel.orderOut(nil)
            }
        }
    }
}
