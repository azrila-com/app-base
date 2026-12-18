import AppKit

open class SearchHeader: NSStackView {
    public let search: NSTextField

    public init(_ placeholder: String) {
        search = .input(placeholder, size: 17)
        super.init(frame: .zero)

        let glass = NSImageView(image: .symbol("magnifyingglass", size: 16, weight: .medium)!)
        glass.contentTintColor = .secondaryLabelColor

        search.setContentHuggingPriority(.defaultLow, for: .horizontal)
        search.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        addArrangedSubview(glass)
        addArrangedSubview(search)
        spacing = 10
        edgeInsets = NSEdgeInsets(top: 0, left: Style.margin, bottom: 0, right: Style.margin)
    }

    public required init?(coder: NSCoder) { nil }

    public func focus() {
        window?.makeFirstResponder(search)
        search.currentEditor()?.selectedRange = NSRange(location: search.stringValue.utf16.count, length: 0)
    }
}
