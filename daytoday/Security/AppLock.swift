import Foundation
import LocalAuthentication

/// Optional lock with Face ID or Touch ID, falling back to the passcode. Off by default, and set per device.
@Observable
final class AppLock {
    static let shared = AppLock()
    /// Left out of the app for now. Set to true to bring back the lock and its settings in More.
    static let isOffered = false
    static let enabledKey = "appLockEnabled"
    /// Seconds away before it locks again.
    static let delayKey = "appLockDelay"
    static let delays: [(seconds: Int, label: String)] = [
        (0, "Immediately"), (60, "1 minute"), (300, "5 minutes"), (900, "15 minutes"), (3600, "1 hour"),
    ]

    private(set) var isLocked: Bool
    private(set) var isAuthenticating = false
    @ObservationIgnored private var awaySince: Date?
    /// Ask on its own once per visit. Closing the Face ID prompt also makes the app active again,
    /// so without this, cancelling would bring the prompt straight back.
    @ObservationIgnored private var asksOnItsOwn = true
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        isLocked = defaults.bool(forKey: Self.enabledKey)
    }

    var isEnabled: Bool { defaults.bool(forKey: Self.enabledKey) }
    private var delay: Int { defaults.integer(forKey: Self.delayKey) }

    /// The app went to the background: lock now, or start counting.
    func wentAway(at now: Date = .now) {
        guard isEnabled else { return }
        asksOnItsOwn = true
        if delay <= 0 { isLocked = true } else if awaySince == nil { awaySince = now }
    }

    /// The app is back: lock if it was away long enough.
    func cameBack(at now: Date = .now) {
        guard let since = awaySince else { return }
        awaySince = nil
        if isEnabled, now.timeIntervalSince(since) >= Double(delay) { isLocked = true }
    }

    /// True the first time it's called after opening or coming back to a locked app.
    func shouldAskOnItsOwn() -> Bool {
        guard isLocked, asksOnItsOwn else { return false }
        asksOnItsOwn = false
        return true
    }

    func unlock() async {
        guard isLocked, !isAuthenticating else { return }
        if await authenticate("Unlock to see your money") { isLocked = false }
    }

    /// Asks for Face ID first, both ways, so the lock can't be switched off by someone else.
    func setEnabled(_ on: Bool) async {
        guard on != isEnabled, !isAuthenticating else { return }
        guard await authenticate(on ? "Turn on app lock" : "Turn off app lock") else { return }
        defaults.set(on, forKey: Self.enabledKey)
        isLocked = false
        awaySince = nil
    }

    private func authenticate(_ reason: String) async -> Bool {
        isAuthenticating = true
        defer { isAuthenticating = false }
        return (try? await LAContext().evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)) ?? false
    }

    /// False when the phone has no passcode, so there's nothing to lock with.
    static var isAvailable: Bool { LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) }

    static var methodName: String {
        let context = LAContext()
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        switch context.biometryType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        default: return "Passcode"
        }
    }

    static var methodSymbol: String {
        switch methodName {
        case "Face ID": "faceid"
        case "Touch ID": "touchid"
        default: "lock"
        }
    }
}
