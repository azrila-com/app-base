import AppKit
import Carbon.HIToolbox

public nonisolated struct Hotkey: Codable, Hashable, Sendable {
    let key: UInt32
    let modifiers: UInt32

    private static let masks: [(flag: NSEvent.ModifierFlags, mask: Int)] = [
        (.control, controlKey), (.option, optionKey), (.shift, shiftKey), (.command, cmdKey),
    ]

    public init(_ key: Int, _ flags: NSEvent.ModifierFlags) {
        self.key = UInt32(key)
        modifiers = UInt32(Hotkey.masks.filter { flags.contains($0.flag) }.reduce(0) { $0 | $1.mask })
    }

    init(key: Int, mask: Int) {
        self.key = UInt32(key)
        modifiers = UInt32(mask & (controlKey | optionKey | shiftKey | cmdKey))
    }

    var flags: NSEvent.ModifierFlags {
        NSEvent.ModifierFlags(Hotkey.masks.filter { modifiers & UInt32($0.mask) != 0 }.map(\.flag))
    }
}

public extension Hotkey {
    var symbols: [String] {
        flags.symbols + [Keyboard.names[Int(key)] ?? Keyboard.character(at: Int(key))?.uppercased() ?? "?"]
    }

    var label: String {
        symbols.joined()
    }
}

extension Hotkey {
    private static let menuKeys: [Int: String] = {
        var keys = [
            kVK_Return: "\r", kVK_Tab: "\t", kVK_Space: " ", kVK_Delete: "\u{8}",
            kVK_LeftArrow: "\u{F702}", kVK_RightArrow: "\u{F703}", kVK_UpArrow: "\u{F700}", kVK_DownArrow: "\u{F701}",
        ]

        for (index, key) in Keyboard.functionKeys.enumerated() {
            keys[key] = UnicodeScalar(NSF1FunctionKey + index).map { String($0) }
        }

        return keys
    }()

    var menuKey: String? {
        Hotkey.menuKeys[Int(key)] ?? Keyboard.character(at: Int(key))
    }

    init?(_ event: NSEvent) {
        let flags = event.modifierFlags
        let isFunctionKey = Keyboard.functionKeys.contains(Int(event.keyCode))
        guard isFunctionKey || !flags.isDisjoint(with: [.control, .option, .command]) else { return nil }

        self.init(Int(event.keyCode), flags)
    }
}

nonisolated extension NSEvent.ModifierFlags {
    var symbols: [String] {
        let marks: [(NSEvent.ModifierFlags, String)] = [(.control, "⌃"), (.option, "⌥"), (.shift, "⇧"), (.command, "⌘")]
        return marks.filter { contains($0.0) }.map(\.1)
    }
}
