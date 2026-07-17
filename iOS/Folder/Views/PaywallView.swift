import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @EnvironmentObject private var pro: ProStore

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()

                ScrollView {
                    VStack(spacing: 24) {
                        ZStack {
                            Circle()
                                .fill(Theme.mint.opacity(0.14))
                                .frame(width: 110, height: 110)
                            Image(systemName: "person.3.fill")
                                .font(.system(size: 40, weight: .medium))
                                .foregroundStyle(Theme.mint)
                        }
                        .pulseOnce()
                        .padding(.top, 16)

                        VStack(spacing: 8) {
                            Text("The whole family, one binder")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundStyle(Theme.ink(scheme))
                                .multilineTextAlignment(.center)
                            Text("The free plan keeps records for \(MemberLogic.freeMemberLimit) family members. Pro removes the cap.")
                                .font(.subheadline)
                                .foregroundStyle(Theme.inkSoft(scheme))
                                .multilineTextAlignment(.center)
                        }
                        .padding(.horizontal, 24)

                        VStack(alignment: .leading, spacing: 14) {
                            benefit(icon: "person.badge.plus", text: "Unlimited family members")
                            benefit(icon: "lock.shield.fill", text: "Still zero cloud, zero tracking")
                            benefit(icon: "heart.fill", text: "Supports an independent developer")
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .glassPanel(radius: Theme.cornerRadiusSmall)

                        VStack(spacing: 12) {
                            Button {
                                Task {
                                    await pro.purchase()
                                    if pro.isPro { dismiss() }
                                }
                            } label: {
                                VStack(spacing: 3) {
                                    Text(pro.isPro ? "Pro is active" : "Get Folder Pro")
                                        .font(.system(.headline, design: .rounded))
                                    if let product = pro.product, !pro.isPro {
                                        Text("\(product.displayPrice) per month, cancel anytime")
                                            .font(.caption)
                                            .opacity(0.85)
                                    }
                                }
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                                        .fill(Theme.mint)
                                )
                            }
                            .disabled(pro.isLoading || pro.isPro)

                            Button("Restore purchases") {
                                Task {
                                    await pro.restore()
                                    if pro.isPro { dismiss() }
                                }
                            }
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(Theme.mintDeep)

                            if pro.isLoading {
                                ProgressView().tint(Theme.mint)
                            }
                        }

                        Text("Payment is charged to your Apple ID. The subscription renews monthly until cancelled in App Store settings.")
                            .font(.caption2)
                            .foregroundStyle(Theme.inkSoft(scheme))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 12)
                    }
                    .padding(20)
                    .padding(.bottom, 40)
                }
                .scrollIndicators(.hidden)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Theme.inkSoft(scheme))
                            .padding(9)
                            .background(Circle().fill(.ultraThinMaterial))
                    }
                }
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

    private func benefit(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.mint)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Theme.mint.opacity(0.13)))
            Text(text)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.ink(scheme))
        }
    }
}
