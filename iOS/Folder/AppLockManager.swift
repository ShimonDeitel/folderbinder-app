import Foundation
import LocalAuthentication
import SwiftUI

/// Face ID / passcode app lock. Toggleable in Settings; locks when the app
/// leaves the foreground.
@MainActor
final class AppLockManager: ObservableObject {

    @AppStorage("appLockEnabled") var lockEnabled: Bool = false {
        didSet { if !lockEnabled { isUnlocked = true } }
    }

    @Published var isUnlocked: Bool = true
    @Published var authFailed: Bool = false

    /// True when this device can evaluate biometrics or a passcode at all.
    var canUseAuthentication: Bool {
        var error: NSError?
        return LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    }

    var biometryLabel: String {
        let ctx = LAContext()
        var error: NSError?
        guard ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return "Passcode"
        }
        switch ctx.biometryType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .opticID: return "Optic ID"
        default: return "Passcode"
        }
    }

    func lockIfNeeded() {
        if lockEnabled { isUnlocked = false }
    }

    func unlock() {
        guard lockEnabled, !isUnlocked else { return }
        authFailed = false
        let ctx = LAContext()
        ctx.localizedCancelTitle = "Cancel"
        Task {
            do {
                let ok = try await ctx.evaluatePolicy(
                    .deviceOwnerAuthentication,
                    localizedReason: "Unlock your family medical binder"
                )
                if ok { self.isUnlocked = true } else { self.authFailed = true }
            } catch {
                self.authFailed = true
            }
        }
    }
}
