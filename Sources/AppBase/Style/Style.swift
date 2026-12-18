import AppKit

public enum Style {
    public static let panel = NSSize(width: 750, height: 475)
    public static let radius: CGFloat = 22
    public static let headerHeight: CGFloat = 60
    public static let footerHeight: CGFloat = 40
    public static let rowHeight: CGFloat = 36
    public static let sectionHeight: CGFloat = 28
    public static let margin: CGFloat = 20
    public static let inset: CGFloat = 8

    public static var fill: NSColor { .labelColor.withAlphaComponent(0.1) }
    public static var keyFill: NSColor { .labelColor.withAlphaComponent(0.12) }
    public static var keyText: NSColor { .labelColor.withAlphaComponent(0.7) }
}
