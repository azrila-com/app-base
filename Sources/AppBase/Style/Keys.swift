import AppKit
import Carbon.HIToolbox

public struct Keys: Equatable {
    static let modifiers: NSEvent.ModifierFlags = [.command, .option, .control, .shift]

    public let key: String
    public let flags: NSEvent.ModifierFlags

    public init(_ key: String, _ flags: NSEvent.ModifierFlags = []) {
        self.key = key
        self.flags = flags
    }

    init(_ event: NSEvent) {
        key = event.key
        flags = event.modifierFlags.intersection(Keys.modifiers)
    }

    var symbols: [String] {
        flags.symbols + [key.count == 1 ? key.uppercased() : key]
    }
}

private extension NSEvent {
    var key: String {
        let code = Int(keyCode) == kVK_ANSI_KeypadEnter ? kVK_Return : Int(keyCode)

        if let name = Keyboard.names[code] { return name }
        if let digit = Keyboard.digits.firstIndex(of: code) { return String(digit) }

        let typed = charactersIgnoringModifiers?.lowercased() ?? ""
        return !typed.isEmpty && typed.allSatisfy(\.isASCII) ? typed : Keyboard.character(at: code) ?? typed
    }
}

final class KeysView: NSView {
    private static let font = NSFont.systemFont(ofSize: 11, weight: .medium)
    private static let height: CGFloat = 18
    private static let spacing: CGFloat = 2

    var symbols: [String] = [] {
        didSet {
            invalidateIntrinsicContentSize()
            needsDisplay = true
        }
    }

    convenience init() {
        self.init(frame: .zero)
        setContentHuggingPriority(.required, for: .horizontal)
        setContentCompressionResistancePriority(.required, for: .horizontal)
    }

    override var intrinsicContentSize: NSSize {
        let width = widths.reduce(0, +) + KeysView.spacing * CGFloat(max(symbols.count - 1, 0))
        return NSSize(width: width, height: KeysView.height)
    }

    override func draw(_ dirtyRect: NSRect) {
        let attributes: [NSAttributedString.Key: Any] = [.font: KeysView.font, .foregroundColor: Style.keyText]
        var x: CGFloat = 0

        for (symbol, width) in zip(symbols, widths) {
            let cap = NSRect(x: x, y: (bounds.height - KeysView.height) / 2, width: width, height: KeysView.height)
            Style.keyFill.setFill()
            NSBezierPath(roundedRect: cap, xRadius: 4.5, yRadius: 4.5).fill()

            let size = (symbol as NSString).size(withAttributes: attributes)
            (symbol as NSString).draw(
                at: NSPoint(x: cap.midX - size.width / 2, y: cap.midY - size.height / 2),
                withAttributes: attributes
            )

            x += width + KeysView.spacing
        }
    }

    private var widths: [CGFloat] {
        symbols.map { max(KeysView.height, ceil(($0 as NSString).size(withAttributes: [.font: KeysView.font]).width) + 9) }
    }
}
