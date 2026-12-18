import AppKit
import ApplicationServices
import Observation

@Observable
public final class Permission {
    public private(set) var isGranted = AXIsProcessTrusted()

    @ObservationIgnored public var onChange: () -> Void = {}
    @ObservationIgnored private var watcher: Timer?

    public init() {
        watch()
    }

    @discardableResult
    public func check() -> Bool {
        let granted = AXIsProcessTrusted()

        if granted != isGranted {
            isGranted = granted
            onChange()
        }

        watch()

        return granted
    }

    public func request() {
        AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
    }

    private func watch() {
        if isGranted {
            watcher?.invalidate()
            watcher = nil
            return
        }

        guard watcher == nil else { return }

        watcher = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { _ = self?.check() }
        }
    }
}
