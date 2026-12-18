import AppKit

public final class NoticeView: NSStackView {
    private let title = NSTextField.label(size: 15, weight: .medium, color: .secondaryLabelColor)
    private let detail = NSTextField.label(size: 12, color: .tertiaryLabelColor)

    public init() {
        super.init(frame: .zero)

        orientation = .vertical
        spacing = 6
        addArrangedSubview(title)
        addArrangedSubview(detail)
    }

    required init?(coder: NSCoder) { nil }

    public func show(_ text: String, _ note: String = "") {
        title.stringValue = text
        detail.stringValue = note
        detail.isHidden = note.isEmpty
    }
}
