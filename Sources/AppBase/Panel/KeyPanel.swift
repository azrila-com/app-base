import AppKit

open class KeyPanel: NSPanel {
    public var onKey: (Keys) -> Bool = { _ in false }
    public var onFlags: (NSEvent.ModifierFlags) -> Void = { _ in }

    public let content = NSView()

    public init() {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)

        isFloatingPanel = true
        level = .modalPanel
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        hidesOnDeactivate = false
        animationBehavior = .none
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true

        contentView = NSGlassEffectView.surface(radius: Style.radius, content: content)

        NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .flagsChanged]) { [weak self] event in
            guard let self, event.window === self else { return event }

            if event.type == .flagsChanged {
                onFlags(event.modifierFlags.intersection(Keys.modifiers))
                return event
            }

            return !isComposing && onKey(Keys(event)) ? nil : event
        }
    }

    open override var canBecomeKey: Bool { true }

    public func present() {
        orderFrontRegardless()
        makeKey()
    }

    public func place(on screen: NSScreen? = .main) {
        guard let area = screen?.visibleFrame else { return }

        let size = CGSize(width: min(Style.panel.width, area.width - 48), height: min(Style.panel.height, area.height - 48))
        let top = area.maxY - max(24, (area.height * 0.2).rounded())

        setFrame(CGRect(x: (area.midX - size.width / 2).rounded(), y: max(area.minY + 24, top - size.height), width: size.width, height: size.height), display: false)
    }

    public func warmUp() {
        alphaValue = 0
        orderFrontRegardless()
        displayIfNeeded()
        orderOut(nil)
        alphaValue = 1
    }

    private var isComposing: Bool {
        (firstResponder as? NSTextView)?.hasMarkedText() ?? false
    }
}
