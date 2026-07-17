import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @EnvironmentObject private var lock: AppLockManager
    @EnvironmentObject private var pro: ProStore
    @State private var showPaywall = false

    private let websiteURL = URL(string: "https://shimondeitel.github.io/folderbinder-app/")!
    private let privacyURL = URL(string: "https://shimondeitel.github.io/folderbinder-app/privacy.html")!
    private let termsURL = URL(string: "https://shimondeitel.github.io/folderbinder-app/terms.html")!
    private let supportURL = URL(string: "https://shimondeitel.github.io/folderbinder-app/support.html")!

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()

                ScrollView {
                    VStack(spacing: 18) {
                        // Privacy statement
                        HStack(spacing: 14) {
                            Image(systemName: "lock.shield.fill")
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundStyle(Theme.mint)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Everything stays here")
                                    .font(.system(.headline, design: .rounded))
                                    .foregroundStyle(Theme.ink(scheme))
                                Text("Folder has no servers, no accounts and no analytics. Your records never leave this phone.")
                                    .font(.caption)
                                    .foregroundStyle(Theme.inkSoft(scheme))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(18)
                        .glassPanel(radius: Theme.cornerRadiusSmall)

                        // App lock
                        section("Security") {
                            Toggle(isOn: Binding(
                                get: { lock.lockEnabled },
                                set: { newValue in
                                    if newValue && !lock.canUseAuthentication { return }
                                    lock.lockEnabled = newValue
                                }
                            )) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Require \(lock.biometryLabel)")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(Theme.ink(scheme))
                                    Text("Lock the binder whenever the app closes")
                                        .font(.caption)
                                        .foregroundStyle(Theme.inkSoft(scheme))
                                }
                            }
                            .tint(Theme.mint)
                            .disabled(!lock.canUseAuthentication)

                            if !lock.canUseAuthentication {
                                Text("Set a device passcode in iOS Settings to enable the app lock.")
                                    .font(.caption)
                                    .foregroundStyle(Theme.coral)
                            }
                        }

                        // Pro
                        section("Folder Pro") {
                            if pro.isPro {
                                HStack(spacing: 10) {
                                    Image(systemName: "checkmark.seal.fill")
                                        .foregroundStyle(Theme.mint)
                                    Text("Pro is active. Unlimited family members.")
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(Theme.ink(scheme))
                                }
                            } else {
                                Button {
                                    showPaywall = true
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Unlock unlimited family members")
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(Theme.ink(scheme))
                                            Text("Free plan covers \(MemberLogic.freeMemberLimit) members")
                                                .font(.caption)
                                                .foregroundStyle(Theme.inkSoft(scheme))
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(Theme.inkSoft(scheme))
                                    }
                                }
                            }

                            Divider().opacity(0.4)

                            Button {
                                Task { await pro.restore() }
                            } label: {
                                HStack {
                                    Text("Restore purchases")
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(Theme.mintDeep)
                                    if pro.isLoading {
                                        Spacer()
                                        ProgressView()
                                    }
                                }
                            }
                        }

                        // Links
                        section("About") {
                            linkRow("Website", url: websiteURL)
                            Divider().opacity(0.4)
                            linkRow("Privacy policy", url: privacyURL)
                            Divider().opacity(0.4)
                            linkRow("Terms of use", url: termsURL)
                            Divider().opacity(0.4)
                            linkRow("Support", url: supportURL)
                        }

                        Text("Folder 1.0")
                            .font(.caption2)
                            .foregroundStyle(Theme.inkSoft(scheme))
                    }
                    .padding(20)
                    .padding(.bottom, 40)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.headline)
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .alert("Something went wrong",
                   isPresented: Binding(
                       get: { pro.lastError != nil },
                       set: { if !$0 { pro.lastError = nil } }
                   )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(pro.lastError ?? "")
            }
        }
        .tint(Theme.mint)
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(Theme.ink(scheme))
            VStack(alignment: .leading, spacing: 12, content: content)
                .padding(18)
                .glassPanel(radius: Theme.cornerRadiusSmall)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func linkRow(_ title: String, url: URL) -> some View {
        Link(destination: url) {
            HStack {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Theme.ink(scheme))
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.inkSoft(scheme))
            }
        }
    }
}
