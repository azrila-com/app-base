import AppKit
import SwiftUI

public struct Pane {
    let title: String
    let symbol: String
    let view: AnyView

    public init(_ title: String, _ symbol: String, _ view: some View) {
        self.title = title
        self.symbol = symbol
        self.view = AnyView(view)
    }
}

public struct PaneForm<Rows: View>: View {
    private let height: CGFloat?
    private let rows: Rows

    public init(height: CGFloat? = nil, @ViewBuilder rows: () -> Rows) {
        self.height = height
        self.rows = rows()
    }

    public var body: some View {
        Form { rows }
            .formStyle(.grouped)
            .frame(width: 560, height: height)
            .fixedSize(horizontal: false, vertical: height == nil)
    }
}

public final class PaneWindow {
    private let tabs = PaneTabs()

    private lazy var window: NSWindow = {
        let window = NSWindow(contentViewController: tabs)
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.isReleasedWhenClosed = false

        tabs.fit()
        window.center()

        return window
    }()

    public init(_ panes: [Pane]) {
        tabs.tabStyle = .toolbar

        for pane in panes {
            let controller = NSHostingController(rootView: pane.view)
            controller.title = pane.title

            let item = NSTabViewItem(viewController: controller)
            item.image = NSImage(systemSymbolName: pane.symbol, accessibilityDescription: pane.title)

            tabs.addTabViewItem(item)
        }
    }

    public func show(_ index: Int? = nil) {
        if let index { tabs.selectedTabViewItemIndex = index }

        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }
}

private final class PaneTabs: NSTabViewController {
    override func tabView(_ tabView: NSTabView, didSelect tabViewItem: NSTabViewItem?) {
        super.tabView(tabView, didSelect: tabViewItem)

        fit()
    }

    func fit() {
        guard let window = view.window, tabViewItems.indices.contains(selectedTabViewItemIndex),
              let pane = tabViewItems[selectedTabViewItemIndex].viewController
        else { return }

        var frame = window.frameRect(forContentRect: CGRect(origin: .zero, size: pane.view.fittingSize))
        frame.origin = CGPoint(x: window.frame.minX, y: window.frame.maxY - frame.height)

        window.setFrame(frame, display: true, animate: window.isVisible)
    }
}
