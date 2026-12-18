import SwiftUI

public struct AccessRow: View {
    @Environment(Permission.self) private var permission

    private let reason: String

    public init(_ reason: String) {
        self.reason = reason
    }

    public var body: some View {
        LabeledContent {
            if permission.isGranted {
                Label("On", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                Button("Open System Settings") { permission.request() }
            }
        } label: {
            Text("Accessibility access")
            Text(reason)
        }
    }
}

public struct LoginToggle: View {
    @State private var isOn = LoginItem.isEnabled

    public init() {}

    public var body: some View {
        Toggle("Open at login", isOn: $isOn)
            .onChange(of: isOn) { _, wanted in
                LoginItem.isEnabled = wanted
                isOn = LoginItem.isEnabled
            }
    }
}

public struct Recorder: View {
    @Environment(Shortcuts.self) private var shortcuts
    @Environment(Recording.self) private var recording

    private let id: String

    public init(id: String) {
        self.id = id
    }

    private var isRecording: Bool { recording.id == id }

    public var body: some View {
        HStack(spacing: 8) {
            if isRecording, let problem = recording.problem {
                Text(problem)
                    .font(.callout)
                    .foregroundStyle(.red)
            }

            if shortcuts.unavailable.contains(id) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.yellow)
                    .help("Another app uses this shortcut")
            }

            Button { recording.toggle(id) } label: {
                Text(isRecording ? "Type shortcut…" : shortcuts.bindings[id]?.label ?? "Add Shortcut")
                    .foregroundStyle(isRecording || shortcuts.bindings[id] != nil ? .primary : .secondary)
                    .frame(minWidth: 96)
            }
            .help("Press ⌫ to remove the shortcut. Press esc to cancel.")
        }
    }
}
