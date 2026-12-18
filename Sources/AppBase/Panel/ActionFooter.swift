import AppKit

public final class HintButton: NSView {
    private let label = NSTextField.label(size: 12, weight: .medium)
    private let keys = KeysView()
    private var isHovered = false { didSet { needsDisplay = true } }

    public var onClick: () -> Void = {}
    public var isEnabled = true { didSet { alphaValue = isEnabled ? 1 : 0.4 } }

    init() {
        super.init(frame: .zero)

        addSubviews(label, keys)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            label.centerYAnchor.constraint(equalTo: centerYAnchor),
            keys.leadingAnchor.constraint(equalTo: label.trailingAnchor, constant: 7),
            keys.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),
            keys.centerYAnchor.constraint(equalTo: centerYAnchor),
            heightAnchor.constraint(equalToConstant: 28),
        ])

        addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self))
        setAccessibilityElement(true)
        setAccessibilityRole(.button)
    }

    required init?(coder: NSCoder) { nil }

    public func show(_ title: String, _ shortcut: Keys) {
        label.stringValue = title
        keys.symbols = shortcut.symbols
        setAccessibilityLabel(title)
    }

    public override func draw(_ dirtyRect: NSRect) {
        guard isHovered, isEnabled else { return }

        Style.fill.setFill()
        NSBezierPath(roundedRect: bounds, xRadius: 7, yRadius: 7).fill()
    }

    public override func mouseEntered(with event: NSEvent) {
        isHovered = true
    }

    public override func mouseExited(with event: NSEvent) {
        isHovered = false
    }

    public override func mouseUp(with event: NSEvent) {
        guard isEnabled, bounds.contains(convert(event.locationInWindow, from: nil)) else { return }
        onClick()
    }

    public override func accessibilityPerformPress() -> Bool {
        onClick()
        return true
    }
}

open class ActionFooter: NSView {
    public let primary = HintButton()
    public let actions = HintButton()
    public let leading = NSStackView()
    public let title = NSTextField.label(size: 12, weight: .medium, color: .secondaryLabelColor)

    private let divider = Hairline(.vertical)
    private var restore: DispatchWorkItem?

    public var caption = "" {
        didSet {
            guard restore == nil else { return }
            title.stringValue = caption
        }
    }

    public var showsActions = true {
        didSet {
            actions.isHidden = !showsActions
            divider.isHidden = !showsActions
        }
    }

    public init(icon: NSImage?) {
        super.init(frame: .zero)

        let mark = NSImageView()
        mark.image = icon
        mark.contentTintColor = .secondaryLabelColor
        mark.setContentHuggingPriority(.required, for: .horizontal)

        title.wantsLayer = true
        title.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        actions.show("Actions", Keys("k", .command))

        leading.addArrangedSubview(mark)
        leading.addArrangedSubview(title)

        let buttons = NSStackView(views: [primary, divider, actions])
        buttons.spacing = 4
        buttons.setHuggingPriority(.required, for: .horizontal)

        addSubviews(leading, buttons)
        NSLayoutConstraint.activate([
            leading.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Style.margin),
            leading.trailingAnchor.constraint(equalTo: buttons.leadingAnchor, constant: -12),
            leading.centerYAnchor.constraint(equalTo: centerYAnchor),
            buttons.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            buttons.centerYAnchor.constraint(equalTo: centerYAnchor),
            divider.heightAnchor.constraint(equalToConstant: 14),
        ])
    }

    public required init?(coder: NSCoder) { nil }

    public func flash(_ message: String) {
        restore?.cancel()

        let transition = CATransition()
        transition.type = .fade
        transition.duration = 0.15
        title.layer?.add(transition, forKey: nil)
        title.stringValue = message
        title.textColor = .labelColor
        NSAccessibility.post(element: title, notification: .announcementRequested, userInfo: [.announcement: message])

        let restore = DispatchWorkItem { [weak self] in
            guard let self else { return }

            self.restore = nil
            title.layer?.add(transition, forKey: nil)
            title.stringValue = caption
            title.textColor = .secondaryLabelColor
        }
        self.restore = restore
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2, execute: restore)
    }
}
