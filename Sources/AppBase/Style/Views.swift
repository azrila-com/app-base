import AppKit

public extension NSTextField {
    static func label(_ text: String = "", size: CGFloat = 13, weight: NSFont.Weight = .regular, color: NSColor = .labelColor) -> NSTextField {
        let label = NSTextField(labelWithString: text)
        label.font = .systemFont(ofSize: size, weight: weight)
        label.textColor = color
        label.lineBreakMode = .byTruncatingTail

        return label
    }

    static func input(_ placeholder: String = "", size: CGFloat = 13) -> NSTextField {
        let field = NSTextField()
        field.placeholderString = placeholder
        field.font = .systemFont(ofSize: size)
        field.isBordered = false
        field.drawsBackground = false
        field.focusRingType = .none
        field.cell?.isScrollable = true
        field.cell?.usesSingleLineMode = true

        return field
    }
}

public extension NSImage {
    private static var symbols: [String: NSImage] = [:]

    static func symbol(_ name: String, size: CGFloat = 14, weight: NSFont.Weight = .regular) -> NSImage? {
        let key = "\(name) \(size) \(weight.rawValue)"
        if let cached = symbols[key] { return cached }

        let image = NSImage(systemSymbolName: name, accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(pointSize: size, weight: weight))
        symbols[key] = image

        return image
    }
}

public extension NSView {
    func addSubviews(_ views: NSView...) {
        for view in views {
            view.translatesAutoresizingMaskIntoConstraints = false
            addSubview(view)
        }
    }

    func pin(_ child: NSView, insets: NSEdgeInsets = NSEdgeInsetsZero) {
        addSubviews(child)

        NSLayoutConstraint.activate([
            child.leadingAnchor.constraint(equalTo: leadingAnchor, constant: insets.left),
            child.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -insets.right),
            child.topAnchor.constraint(equalTo: topAnchor, constant: insets.top),
            child.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -insets.bottom),
        ])
    }
}

public extension NSPanel {
    static func overlay(level: NSWindow.Level) -> NSPanel {
        let panel = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        panel.level = level
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        panel.ignoresMouseEvents = true
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.animationBehavior = .none

        return panel
    }
}

extension NSView {
    static func surface(radius: CGFloat, content: NSView) -> NSView {
        let blur = NSVisualEffectView()
        blur.material = .hudWindow
        blur.blendingMode = .behindWindow
        blur.state = .active
        blur.maskImage = .mask(radius: radius)

        let glass = NSGlassEffectView()
        glass.style = .clear
        glass.cornerRadius = radius
        glass.contentView = content

        glass.tintColor = NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? NSColor(white: 0.12, alpha: 0.8) : NSColor(white: 1, alpha: 0.8)
        }

        let surface = NSView()
        surface.pin(blur)
        surface.pin(glass)

        return surface
    }
}

private extension NSImage {
    static func mask(radius: CGFloat) -> NSImage {
        let side = radius * 2 + 1

        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch

        return image
    }
}

public final class Hairline: NSView {
    public enum Axis {
        case horizontal, vertical
    }

    public convenience init(_ axis: Axis) {
        self.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        (axis == .horizontal ? heightAnchor : widthAnchor).constraint(equalToConstant: 1).isActive = true
    }

    public override func draw(_ dirtyRect: NSRect) {
        NSColor.separatorColor.setFill()
        bounds.fill(using: .sourceOver)
    }
}
