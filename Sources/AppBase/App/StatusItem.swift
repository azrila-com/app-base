import AppKit

public final class StatusItem: NSObject, NSMenuDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let items: () -> [NSMenuItem]
    private let settings: () -> Void

    public var isDimmed = false {
        didSet { item.button?.appearsDisabled = isDimmed }
    }

    public init(_ icon: NSImage?, settings: @escaping () -> Void, items: @escaping () -> [NSMenuItem]) {
        self.settings = settings
        self.items = items
        super.init()

        let menu = NSMenu()
        menu.delegate = self

        item.button?.image = icon
        item.button?.setAccessibilityLabel(Bundle.main.name)
        item.menu = menu
    }

    public func menuNeedsUpdate(_ menu: NSMenu) {
        let login = NSMenuItem.action("Open at Login") { LoginItem.isEnabled.toggle() }
        login.state = LoginItem.isEnabled ? .on : .off

        menu.items = items() + [
            .separator(),
            login,
            .action("Settings…", key: ",", handler: settings),
            .separator(),
            .quit,
        ]
    }
}
