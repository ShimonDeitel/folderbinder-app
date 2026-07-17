import SwiftUI

struct LockScreenView: View {
    @EnvironmentObject private var lock: AppLockManager
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            AmbientBackground()

            VStack(spacing: 28) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 108, height: 108)
                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 44, weight: .medium))
                        .foregroundStyle(Theme.mint)
                }
                .pulseOnce()

                VStack(spacing: 8) {
                    Text("Folder is locked")
                        .font(.system(.title, design: .rounded).weight(.bold))
                        .foregroundStyle(Theme.ink(scheme))
                    Text("Your family's records stay private on this device.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.inkSoft(scheme))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 40)

                Spacer()

                Button {
                    lock.unlock()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "faceid")
                            .font(.system(size: 20, weight: .semibold))
                        Text("Unlock with \(lock.biometryLabel)")
                            .font(.system(.headline, design: .rounded))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                            .fill(Theme.mint)
                    )
                }
                .padding(.horizontal, 32)
                .accessibilityIdentifier("unlockButton")

                if lock.authFailed {
                    Text("Could not verify. Tap to try again.")
                        .font(.footnote)
                        .foregroundStyle(Theme.coral)
                }

                Spacer().frame(height: 48)
            }
        }
    }
}
