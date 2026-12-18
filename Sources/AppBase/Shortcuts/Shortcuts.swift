import AppKit
import Carbon.HIToolbox
import Observation

@Observable
public final class Shortcuts {
    public enum Clash: Equatable {
        case command(String)
        case system
        case unavailable
    }

    private static let storageKey = "hotkeys"

    public private(set) var bindings: [String: Hotkey] = [:]
    private(set) var unavailable: Set<String> = []

    @ObservationIgnored public var onTrigger: (String) -> Void = { _ in }
    @ObservationIgnored public var repeats: (String) -> Bool = { _ in false }

    @ObservationIgnored private let center = HotkeyCenter()
    @ObservationIgnored private var repeater: Timer?

    @ObservationIgnored var isPaused = false {
        didSet {
            guard isPaused != oldValue else { return }

            bindings.keys.forEach(center.unregister)
            if !isPaused { activate() }
        }
    }

    public init(defaults: [String: Hotkey]) {
        center.onPress = { [unowned self] id in self.press(id) }
        center.onRelease = { [unowned self] _ in self.repeater?.invalidate() }

        guard let data = UserDefaults.standard.data(forKey: Shortcuts.storageKey),
              let stored = try? JSONDecoder().decode([String: Hotkey].self, from: data)
        else {
            defaults.forEach { assign($0.value, to: $0.key) }
            return
        }

        bindings = stored
        activate()
    }

    public func clash(of hotkey: Hotkey, for id: String) -> Clash? {
        if let owner = bindings.first(where: { $0.value == hotkey && $0.key != id })?.key { return .command(owner) }
        if Shortcuts.systemHotkeys.contains(hotkey) { return .system }

        return nil
    }

    @discardableResult
    public func assign(_ hotkey: Hotkey, to id: String) -> Clash? {
        if let clash = clash(of: hotkey, for: id) { return clash }
        guard center.register(hotkey, for: id) else { return .unavailable }

        bindings[id] = hotkey
        unavailable.remove(id)
        store()

        return nil
    }

    public func clear(_ id: String) {
        center.unregister(id)
        bindings[id] = nil
        unavailable.remove(id)
        store()
    }

    private func activate() {
        unavailable = Set(bindings.filter { !center.register($0.value, for: $0.key) }.keys)
    }

    private func press(_ id: String) {
        repeater?.invalidate()
        onTrigger(id)

        guard repeats(id) else { return }

        repeater = Timer.scheduledTimer(withTimeInterval: NSEvent.keyRepeatDelay, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.repeater = Timer.scheduledTimer(withTimeInterval: NSEvent.keyRepeatInterval, repeats: true) { _ in
                    MainActor.assumeIsolated { self?.onTrigger(id) }
                }
            }
        }
    }

    private func store() {
        UserDefaults.standard.set(try? JSONEncoder().encode(bindings), forKey: Shortcuts.storageKey)
    }

    private static var systemHotkeys: Set<Hotkey> {
        var list: Unmanaged<CFArray>?
        guard CopySymbolicHotKeys(&list) == noErr, let entries = list?.takeRetainedValue() as? [[String: Any]] else { return [] }

        return Set(entries.compactMap { entry in
            guard entry[kHISymbolicHotKeyEnabled as String] as? Bool == true,
                  let key = entry[kHISymbolicHotKeyCode as String] as? Int,
                  let mask = entry[kHISymbolicHotKeyModifiers as String] as? Int
            else { return nil }

            return Hotkey(key: key, mask: mask)
        })
    }
}
