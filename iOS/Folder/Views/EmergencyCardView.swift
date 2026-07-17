import SwiftUI

/// One striking, high-contrast screen with everything a stranger needs
/// in an emergency. Shareable as an image.
struct EmergencyCardView: View {
    let member: FamilyMember
    @Environment(\.colorScheme) private var scheme
    @State private var shareImage: UIImage?
    @State private var showShare = false

    private var content: EmergencyCardContent {
        EmergencyCardBuilder.build(from: member)
    }

    var body: some View {
        ZStack {
            AmbientBackground()

            ScrollView {
                VStack(spacing: 20) {
                    EmergencyCardBody(content: content)
                        .cascadeIn(index: 0)

                    Button {
                        share()
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "square.and.arrow.up.fill")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Share as image")
                                .font(.system(.headline, design: .rounded))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                                .fill(Theme.coral)
                        )
                    }
                    .cascadeIn(index: 1)

                    Text("Print it, send it to a babysitter, or keep it in a school bag.")
                        .font(.caption)
                        .foregroundStyle(Theme.inkSoft(scheme))
                        .multilineTextAlignment(.center)
                }
                .padding(20)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle("Emergency card")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showShare) {
            if let shareImage {
                ShareSheet(items: [shareImage])
            }
        }
    }

    @MainActor
    private func share() {
        let renderer = ImageRenderer(
            content: EmergencyCardBody(content: content)
                .frame(width: 390)
                .padding(24)
                .background(Color(red: 0.965, green: 0.973, blue: 0.965))
                .environment(\.colorScheme, .light)
        )
        renderer.scale = 3
        if let image = renderer.uiImage {
            shareImage = image
            showShare = true
        }
    }
}

// MARK: - Card body (rendered on screen and into the shared image)

struct EmergencyCardBody: View {
    let content: EmergencyCardContent

    private let cardDark = Color(red: 0.110, green: 0.157, blue: 0.145)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header band
            HStack(spacing: 12) {
                Image(systemName: "cross.case.fill")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                VStack(alignment: .leading, spacing: 1) {
                    Text("EMERGENCY CARD")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .tracking(2)
                        .foregroundStyle(.white.opacity(0.85))
                    Text(content.name)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                Spacer()
            }
            .padding(22)
            .background(
                LinearGradient(colors: [Theme.coral, Theme.coralDeep],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            )

            // Body
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    bigStat(label: "BLOOD TYPE", value: content.bloodType)
                    bigStat(label: "AGE", value: content.ageLine
                        .replacingOccurrences(of: " old", with: ""))
                }

                infoBlock(icon: "exclamationmark.triangle.fill",
                          label: "ALLERGIES",
                          text: content.allergyLine,
                          highlight: content.hasAllergies)

                if !content.medicationLines.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        blockLabel(icon: "pills.fill", text: "CURRENT MEDICATIONS")
                        ForEach(content.medicationLines, id: \.self) { line in
                            Text(line)
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                        }
                    }
                }

                infoBlock(icon: "heart.text.square.fill",
                          label: "CONDITIONS",
                          text: content.conditionLine,
                          highlight: false)

                infoBlock(icon: "phone.fill",
                          label: "EMERGENCY CONTACT",
                          text: content.contactLine,
                          highlight: false)
            }
            .padding(22)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(cardDark)
        }
        .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.25), radius: 24, x: 0, y: 14)
    }

    private func bigStat(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 10, weight: .heavy, design: .rounded))
                .tracking(1.5)
                .foregroundStyle(.white.opacity(0.55))
            Text(value)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.mint)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.06))
        )
    }

    private func blockLabel(icon: String, text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .bold))
            Text(text)
                .font(.system(size: 10, weight: .heavy, design: .rounded))
                .tracking(1.5)
        }
        .foregroundStyle(.white.opacity(0.55))
    }

    private func infoBlock(icon: String, label: String, text: String, highlight: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            blockLabel(icon: icon, text: label)
            Text(text)
                .font(.system(size: highlight ? 18 : 15,
                              weight: highlight ? .bold : .semibold,
                              design: .rounded))
                .foregroundStyle(highlight ? Theme.coral : .white)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
