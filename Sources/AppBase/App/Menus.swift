import AppKit

extension Bundle {
    var name: String {
        object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? ProcessInfo.processInfo.processName
    }
}

private final class MenuAction: NSObject {
    private let handler: () -> Void

    init(_ handler: @escaping () -> Void) {
        self.handler = handler
    }

    @objc func run() {
        handler()
    }
}

public extension NSMenuItem {
    static func action(_ title: String, key: String = "", handler: @escaping () -> Void) -> NSMenuItem {
        let action = MenuAction(handler)
        let item = NSMenuItem(title: title, action: #selector(MenuAction.run), keyEquivalent: key)

        item.target = action
        item.representedObject = action

        return item
    }

    func bound(to hotkey: Hotkey?) -> NSMenuItem {
        guard let hotkey, let key = hotkey.menuKey else { return self }

        keyEquivalent = key
        keyEquivalentModifierMask = hotkey.flags

        return self
    }
}

extension NSMenuItem {
    static var quit: NSMenuItem {
        NSMenuItem(title: "Quit \(Bundle.main.name)", action: #selector(NSApplication.terminate), keyEquivalent: "q")
    }
}

public extension NSMenu {
    static func main(settings: @escaping () -> Void) -> NSMenu {
        let app = NSMenu()
        app.items = [.action("Settings…", key: ",", handler: settings), .separator(), .quit]

        let edit = NSMenu(title: "Edit")
        edit.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        edit.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        edit.addItem(.separator())
        edit.addItem(withTitle: "Cut", action: #selector(NSText.cut), keyEquivalent: "x")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll), keyEquivalent: "a")

        let window = NSMenu(title: "Window")
        window.addItem(withTitle: "Close", action: #selector(NSWindow.performClose), keyEquivalent: "w")
        window.addItem(withTitle: "Minimize", action: #selector(NSWindow.performMiniaturize), keyEquivalent: "m")

        let main = NSMenu()

        for menu in [app, edit, window] {
            let item = NSMenuItem()
            item.submenu = menu
            main.addItem(item)
        }

        return main
    }
}
