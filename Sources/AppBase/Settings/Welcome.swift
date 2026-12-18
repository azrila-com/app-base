import AppKit
import SwiftUI

public struct WelcomeForm<Rows: View, Buttons: View>: View {
    private let text: String
    private let rows: Rows
    private let buttons: Buttons

    public init(_ text: String, @ViewBuilder rows: () -> Rows, @ViewBuilder buttons: () -> Buttons) {
        self.text = text
        self.rows = rows()
        self.buttons = buttons()
    }

    public var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 6) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .frame(width: 72, height: 72)

                Text(Bundle.main.name)
                    .font(.title2.weight(.semibold))

                Text(text)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 36)

            Form { rows }
                .formStyle(.grouped)
                .scrollDisabled(true)

            HStack { buttons }
                .controlSize(.large)
                .padding(.bottom, 20)
        }
        .frame(width: 480)
        .fixedSize(horizontal: false, vertical: true)
    }
}

public extension NSWindow {
    static func welcome(_ view: some View) -> NSWindow {
        let window = NSWindow(contentViewController: NSHostingController(rootView: view))
        window.styleMask = [.titled, .closable, .fullSizeContentView]
        window.titlebarAppearsTransparent = true
        window.title = "Welcome to \(Bundle.main.name)"
        window.titleVisibility = .hidden
        window.isReleasedWhenClosed = false
        window.center()

        return window
    }
}
