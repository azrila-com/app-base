import AppKit

public struct Action {
    public var keys: Keys?
    public let run: () -> Void
    public let page: (() -> Page)?

    let title: String
    let symbol: String?
    let image: NSImage?
    let detail: String?
    let isDestructive: Bool

    public init(
        title: String,
        symbol: String? = nil,
        image: NSImage? = nil,
        keys: Keys? = nil,
        detail: String? = nil,
        isDestructive: Bool = false,
        run: @escaping () -> Void = {},
        page: (() -> Page)? = nil
    ) {
        self.title = title
        self.symbol = symbol
        self.image = image
        self.keys = keys
        self.detail = detail
        self.isDestructive = isDestructive
        self.run = run
        self.page = page
    }
}

public struct Page {
    let title: String?
    let placeholder: String
    let sections: [[Action]]

    public init(title: String? = nil, placeholder: String = "Search for actions…", sections: [[Action]]) {
        self.title = title
        self.placeholder = placeholder
        self.sections = sections
    }
}

public final class ActionMenu: NSView, NSTextFieldDelegate {
    public enum Anchor {
        case top, bottom
    }

    private static let fieldHeight: CGFloat = 40
    private static let titleHeight: CGFloat = 32

    private let glass = NSGlassEffectView()
    private let content = Backing()
    private let heading = NSTextField.label(size: 12, weight: .medium, color: .secondaryLabelColor)
    private let search = NSTextField.input()
    private let list = ItemList<Action>(itemHeight: 32)
    private let upper = Hairline(frame: .zero)
    private let lower = Hairline(frame: .zero)
    private var pages: [Page] = []
    private var anchor = Anchor.bottom
    private var width: CGFloat = 370

    var onClose: () -> Void = {}

    public var isOpen: Bool { !isHidden }

    init() {
        super.init(frame: .zero)
        isHidden = true

        glass.cornerRadius = Backing.radius
        glass.contentView = content

        search.delegate = self
        list.onClick = { [unowned self] in list.selected.map(perform) }
        list.configure = { cell, action in
            cell.show(
                action.title,
                icon: action.image ?? action.symbol.flatMap { .symbol($0, size: 13) },
                detail: action.detail ?? "",
                keys: action.keys?.symbols ?? [],
                color: action.isDestructive ? .systemRed : .labelColor,
                tint: action.isDestructive ? .systemRed : .secondaryLabelColor
            )
        }

        for view in [heading, upper, list, lower, search] { content.addSubview(view) }
        addSubview(glass)

        addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseMoved, .activeAlways, .inVisibleRect], owner: self))
    }

    required init?(coder: NSCoder) { nil }

    public override var isFlipped: Bool { true }

    public func open(_ page: Page, anchor: Anchor = .bottom, width: CGFloat = 370) {
        self.anchor = anchor
        self.width = width
        pages = [page]
        isHidden = false

        show()
        window?.makeFirstResponder(search)
    }

    public func close() {
        guard isOpen else { return }

        isHidden = true
        pages = []
        onClose()
    }

    public func handle(_ keys: Keys) -> Bool {
        switch keys {
        case Keys("↓"): list.move(by: 1)
        case Keys("↑"): list.move(by: -1)
        case Keys("↩"): list.selected.map(perform)
        case Keys("⎋"): back()
        case Keys("k", .command): close()
        default:
            guard let action = pages.first?.sections.joined().first(where: { $0.keys == keys }) else { return false }
            perform(action)
        }

        return true
    }

    private func show() {
        guard let page = pages.last else { return }

        search.stringValue = ""
        search.placeholderString = page.placeholder
        heading.stringValue = page.title ?? ""
        filter()
    }

    private func filter() {
        guard let page = pages.last else { return }

        let query = search.stringValue.trimmingCharacters(in: .whitespaces)

        if query.isEmpty {
            list.show(Array(page.sections.filter { !$0.isEmpty }.map { $0.map(ListRow.item) }.joined(separator: [.separator])))
        } else {
            list.show(page.sections.flatMap(\.self).matching(query) { [Search.fold($0.title)] }.map(ListRow.item))
        }

        needsLayout = true
    }

    private func back() {
        if !search.stringValue.isEmpty {
            search.stringValue = ""
            filter()
        } else if pages.count > 1 {
            pages.removeLast()
            show()
        } else {
            close()
        }
    }

    private func perform(_ action: Action) {
        if let page = action.page {
            pages.append(page())
            show()
        } else {
            close()
            action.run()
        }
    }

    public override func layout() {
        super.layout()

        let hasTitle = pages.last?.title != nil
        let chrome = ActionMenu.fieldHeight + (hasTitle ? ActionMenu.titleHeight : 0)
        let height = min(list.contentHeight + chrome, bounds.height - 16)
        let room = height - chrome

        glass.frame = NSRect(
            x: bounds.width - width - 8,
            y: anchor == .top ? 8 : bounds.height - height - 8,
            width: width,
            height: height
        )
        content.frame = glass.bounds

        heading.isHidden = !hasTitle
        upper.isHidden = !hasTitle && anchor == .bottom
        lower.isHidden = anchor == .top
        heading.frame = NSRect(x: Style.margin, y: height - 24, width: width - 2 * Style.margin, height: 16)

        if anchor == .top {
            search.frame = NSRect(x: Style.margin, y: height - 29, width: width - 2 * Style.margin, height: 18)
            upper.frame = NSRect(x: 0, y: height - ActionMenu.fieldHeight, width: width, height: 1)
            list.frame = NSRect(x: 0, y: 0, width: width, height: room)
        } else {
            upper.frame = NSRect(x: 0, y: height - ActionMenu.titleHeight, width: width, height: 1)
            list.frame = NSRect(x: 0, y: ActionMenu.fieldHeight, width: width, height: room)
            lower.frame = NSRect(x: 0, y: ActionMenu.fieldHeight - 1, width: width, height: 1)
            search.frame = NSRect(x: Style.margin, y: 11, width: width - 2 * Style.margin, height: 18)
        }
    }

    public override func mouseDown(with event: NSEvent) {
        guard !glass.frame.contains(convert(event.locationInWindow, from: nil)) else { return }
        close()
    }

    public override func mouseMoved(with event: NSEvent) {
        list.hover(event)
    }

    public func controlTextDidChange(_ notification: Notification) {
        filter()
    }
}

private final class Backing: NSView {
    static let radius: CGFloat = 14

    override func draw(_ dirtyRect: NSRect) {
        NSColor.windowBackgroundColor.withAlphaComponent(0.86).setFill()
        NSBezierPath(roundedRect: bounds, xRadius: Backing.radius, yRadius: Backing.radius).fill()
    }
}
