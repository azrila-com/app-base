import AppKit

public enum ListRow<Item> {
    case section(String)
    case separator
    case item(Item)

    public var item: Item? {
        if case .item(let item) = self { item } else { nil }
    }
}

open class ItemList<Item>: NSScrollView, NSTableViewDataSource, NSTableViewDelegate {
    private let table = ListTable()
    private let itemHeight: CGFloat
    private var isLoading = false

    public private(set) var rows: [ListRow<Item>] = []

    public var configure: (ItemCell, Item) -> Void = { _, _ in }
    public var onSelect: () -> Void = {}
    public var onActivate: () -> Void = {}
    public var onMenu: () -> Void = {}

    var onClick: () -> Void = {}

    public init(itemHeight: CGFloat = Style.rowHeight) {
        self.itemHeight = itemHeight
        super.init(frame: .zero)

        table.addTableColumn(NSTableColumn(identifier: .init("item")))
        table.headerView = nil
        table.style = .plain
        table.backgroundColor = .clear
        table.intercellSpacing = .zero
        table.focusRingType = .none
        table.refusesFirstResponder = true
        table.dataSource = self
        table.delegate = self
        table.target = self
        table.action = #selector(click)
        table.doubleAction = #selector(activate)
        table.onMenu = { [unowned self] row in
            guard rows[row].item != nil else { return }
            select(row)
            onMenu()
        }

        documentView = table
        drawsBackground = false
        hasVerticalScroller = true
        scrollerStyle = .overlay
        automaticallyAdjustsContentInsets = false
        contentInsets = NSEdgeInsets(top: 5, left: 0, bottom: 5, right: 0)
    }

    public required init?(coder: NSCoder) { nil }

    public var selected: Item? {
        rows.indices.contains(table.selectedRow) ? rows[table.selectedRow].item : nil
    }

    var contentHeight: CGFloat {
        rows.reduce(contentInsets.top + contentInsets.bottom) { $0 + height(of: $1) }
    }

    public func show(_ rows: [ListRow<Item>], selecting isWanted: (Item) -> Bool = { _ in false }) {
        self.rows = rows

        isLoading = true
        table.deselectAll(nil)
        table.reloadData()
        if let row = rows.firstIndex(where: { $0.item.map(isWanted) ?? false }) ?? firstItem { select(row) }
        isLoading = false
    }

    public func refresh(_ isChanged: (Item) -> Bool = { _ in true }) {
        table.enumerateAvailableRowViews { view, row in
            guard rows.indices.contains(row), let item = rows[row].item, isChanged(item),
                  let cell = view.view(atColumn: 0) as? ItemCell
            else { return }

            configure(cell, item)
        }
    }

    public func move(by step: Int) {
        var row = table.selectedRow + step

        while rows.indices.contains(row), rows[row].item == nil {
            row += step
        }

        guard rows.indices.contains(row) else { return }
        select(row)
    }

    func hover(_ event: NSEvent) {
        let row = table.row(at: table.convert(event.locationInWindow, from: nil))
        guard rows.indices.contains(row), rows[row].item != nil, row != table.selectedRow else { return }

        table.selectRowIndexes([row], byExtendingSelection: false)
    }

    private var firstItem: Int? {
        rows.firstIndex { $0.item != nil }
    }

    private func select(_ row: Int) {
        table.selectRowIndexes([row], byExtendingSelection: false)
        table.scrollRowToVisible(row == firstItem ? 0 : row)
    }

    private func height(of row: ListRow<Item>) -> CGFloat {
        switch row {
        case .section: Style.sectionHeight
        case .separator: 9
        case .item: itemHeight
        }
    }

    @objc private func click() {
        guard table.clickedRow >= 0, rows[table.clickedRow].item != nil else { return }
        onClick()
    }

    @objc private func activate() {
        guard table.clickedRow >= 0, rows[table.clickedRow].item != nil else { return }
        onActivate()
    }

    public func numberOfRows(in tableView: NSTableView) -> Int {
        rows.count
    }

    public func tableView(_ tableView: NSTableView, heightOfRow row: Int) -> CGFloat {
        height(of: rows[row])
    }

    public func tableView(_ tableView: NSTableView, shouldSelectRow row: Int) -> Bool {
        rows[row].item != nil
    }

    public func tableView(_ tableView: NSTableView, rowViewForRow row: Int) -> NSTableRowView? {
        tableView.makeView(withIdentifier: RowView.identifier, owner: nil) as? RowView ?? RowView()
    }

    public func tableViewSelectionDidChange(_ notification: Notification) {
        guard !isLoading else { return }
        onSelect()
    }

    public func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        switch rows[row] {
        case .section(let title):
            let cell = tableView.makeView(withIdentifier: SectionCell.identifier, owner: nil) as? SectionCell ?? SectionCell()
            cell.title.stringValue = title
            return cell

        case .separator:
            return tableView.makeView(withIdentifier: SeparatorCell.identifier, owner: nil) as? SeparatorCell ?? SeparatorCell()

        case .item(let item):
            let cell = tableView.makeView(withIdentifier: ItemCell.identifier, owner: nil) as? ItemCell ?? ItemCell()
            configure(cell, item)
            return cell
        }
    }
}

public final class ItemCell: NSTableCellView {
    static let identifier = NSUserInterfaceItemIdentifier("item")

    public let title = NSTextField.label()
    private let icon = NSImageView()
    private let detail = NSTextField.label(size: 11, color: .secondaryLabelColor)
    private let keys = KeysView()

    init() {
        super.init(frame: .zero)
        identifier = ItemCell.identifier

        icon.imageScaling = .scaleProportionallyDown
        title.maximumNumberOfLines = 1
        title.cell?.usesSingleLineMode = true
        detail.lineBreakMode = .byTruncatingMiddle
        detail.alignment = .right

        addSubview(icon)
        addSubview(title)
        addSubview(detail)
        addSubview(keys)
    }

    required init?(coder: NSCoder) { nil }

    public func show(
        _ text: String,
        icon image: NSImage?,
        detail note: String = "",
        keys symbols: [String] = [],
        color: NSColor = .labelColor,
        tint: NSColor = .secondaryLabelColor
    ) {
        title.stringValue = text
        title.textColor = color
        icon.image = image
        icon.contentTintColor = tint
        detail.stringValue = note
        keys.symbols = symbols

        needsLayout = true
        setAccessibilityLabel(text)
    }

    public override func layout() {
        super.layout()

        let caps = keys.intrinsicContentSize
        var edge = bounds.width - Style.margin

        icon.frame = NSRect(x: Style.margin, y: (bounds.height - 22) / 2, width: 22, height: 22)

        keys.frame = NSRect(x: edge - caps.width, y: (bounds.height - caps.height) / 2, width: caps.width, height: caps.height)
        if caps.width > 0 { edge = keys.frame.minX - 10 }

        let start = icon.frame.maxX + 10
        let room = max(edge - start, 0)
        let width = detail.stringValue.isEmpty ? 0 : min(ceil(detail.fittingSize.width), max(room - ceil(title.fittingSize.width) - 12, 0))

        detail.frame = NSRect(x: edge - width, y: (bounds.height - 14) / 2, width: width, height: 14)
        if width > 0 { edge = detail.frame.minX - 12 }

        title.frame = NSRect(x: start, y: (bounds.height - 17) / 2, width: max(edge - start, 0), height: 17)
    }
}

private final class ListTable: NSTableView {
    var onMenu: (Int) -> Void = { _ in }

    override func menu(for event: NSEvent) -> NSMenu? {
        let row = row(at: convert(event.locationInWindow, from: nil))
        if row >= 0 { onMenu(row) }
        return nil
    }
}

private final class RowView: NSTableRowView {
    static let identifier = NSUserInterfaceItemIdentifier("row")

    init() {
        super.init(frame: .zero)
        identifier = RowView.identifier
    }

    required init?(coder: NSCoder) { nil }

    override var isEmphasized: Bool {
        get { false }
        set {}
    }

    override func drawSelection(in dirtyRect: NSRect) {
        Style.fill.setFill()
        NSBezierPath(roundedRect: bounds.insetBy(dx: Style.inset, dy: 1), xRadius: 8, yRadius: 8).fill()
    }
}

private final class SectionCell: NSTableCellView {
    static let identifier = NSUserInterfaceItemIdentifier("section")
    let title = NSTextField.label(size: 11, weight: .medium, color: .tertiaryLabelColor)

    init() {
        super.init(frame: .zero)
        identifier = SectionCell.identifier
        addSubview(title)
    }

    required init?(coder: NSCoder) { nil }

    override func layout() {
        super.layout()
        title.frame = NSRect(x: Style.margin, y: 5, width: bounds.width - 2 * Style.margin, height: 14)
    }
}

private final class SeparatorCell: NSTableCellView {
    static let identifier = NSUserInterfaceItemIdentifier("separator")
    private let line = Hairline(frame: .zero)

    init() {
        super.init(frame: .zero)
        identifier = SeparatorCell.identifier
        addSubview(line)
    }

    required init?(coder: NSCoder) { nil }

    override func layout() {
        super.layout()
        line.frame = NSRect(x: Style.margin, y: bounds.midY, width: bounds.width - 2 * Style.margin, height: 1)
    }
}
