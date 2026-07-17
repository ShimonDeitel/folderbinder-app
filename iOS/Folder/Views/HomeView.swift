import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var scheme
    @EnvironmentObject private var pro: ProStore
    @Query(sort: \FamilyMember.createdAt) private var members: [FamilyMember]

    @State private var showAddMember = false
    @State private var showSettings = false
    @State private var showPaywall = false

    private var dueItems: [DueItem] {
        var entries: [(id: String, memberName: String, title: String, dueDate: Date)] = []
        for member in members {
            for vac in member.vaccinations ?? [] {
                if let due = vac.nextDueDate {
                    entries.append((id: "\(vac.persistentModelID)",
                                    memberName: member.name,
                                    title: vac.name,
                                    dueDate: due))
                }
            }
        }
        return DueDateLogic.timeline(from: entries, now: Date())
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        header

                        if members.isEmpty {
                            emptyState
                        } else {
                            memberGrid
                            if !dueItems.isEmpty {
                                timelineSection
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
                .scrollIndicators(.hidden)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Theme.ink(scheme).opacity(0.7))
                            .padding(10)
                            .background(Circle().fill(.ultraThinMaterial))
                    }
                    .accessibilityIdentifier("settingsButton")
                }
            }
            .sheet(isPresented: $showAddMember) {
                MemberFormView(member: nil)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
        .tint(Theme.mint)
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Folder")
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.ink(scheme))
            Text("Your family's medical binder. All on this device.")
                .font(.subheadline)
                .foregroundStyle(Theme.inkSoft(scheme))
        }
        .padding(.top, 8)
    }

    // MARK: Empty state

    private var emptyState: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Theme.mint.opacity(0.14))
                    .frame(width: 120, height: 120)
                Image(systemName: "folder.fill.badge.plus")
                    .font(.system(size: 46, weight: .medium))
                    .foregroundStyle(Theme.mint)
            }
            .pulseOnce()

            VStack(spacing: 8) {
                Text("Start your binder")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(Theme.ink(scheme))
                Text("Add a family member to keep their vaccinations, medications, visits and records in one calm place.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.inkSoft(scheme))
                    .multilineTextAlignment(.center)
            }

            addMemberButton
        }
        .frame(maxWidth: .infinity)
        .padding(28)
        .glassPanel()
        .padding(.top, 20)
    }

    // MARK: Member grid

    private var memberGrid: some View {
        VStack(spacing: 16) {
            ForEach(Array(members.enumerated()), id: \.element.persistentModelID) { index, member in
                NavigationLink {
                    MemberDetailView(member: member)
                } label: {
                    MemberCard(member: member)
                }
                .buttonStyle(FlipPressStyle())
                .cascadeIn(index: index)
            }

            addMemberButton
                .cascadeIn(index: members.count)
        }
    }

    private var addMemberButton: some View {
        Button {
            if MemberLogic.canAddMember(currentCount: members.count, isPro: pro.isPro) {
                showAddMember = true
            } else {
                showPaywall = true
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .bold))
                Text("Add family member")
                    .font(.system(.headline, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                    .fill(Theme.mint)
            )
        }
        .accessibilityIdentifier("addMemberButton")
    }

    // MARK: Timeline

    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Coming up")
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
                .padding(.top, 8)

            VStack(spacing: 10) {
                ForEach(Array(dueItems.prefix(6).enumerated()), id: \.element.id) { index, item in
                    DueRow(item: item)
                        .cascadeIn(index: index)
                }
            }
        }
    }
}

// MARK: - Member card

struct MemberCard: View {
    let member: FamilyMember
    @Environment(\.colorScheme) private var scheme

    private var recordCount: Int {
        let vaccinations: Int = member.vaccinations?.count ?? 0
        let medications: Int = member.medications?.count ?? 0
        let visits: Int = member.visits?.count ?? 0
        let documents: Int = member.documents?.count ?? 0
        return vaccinations + medications + visits + documents
    }

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(colors: [Theme.mint, Theme.mintDeep],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 64, height: 64)
                Text(member.initials)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(member.name)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.ink(scheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                HStack(spacing: 6) {
                    Text(member.ageDescription)
                    if member.bloodType != "Unknown" {
                        Text("Blood \(member.bloodType)")
                    }
                }
                .font(.footnote.weight(.medium))
                .foregroundStyle(Theme.inkSoft(scheme))

                if !member.allergies.isEmpty {
                    HStack(spacing: 5) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 10, weight: .bold))
                        Text(member.allergies.joined(separator: ", "))
                            .lineLimit(1)
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.coral)
                }
            }

            Spacer()

            VStack(spacing: 2) {
                CountUpText(value: recordCount,
                            font: .system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.mint)
                Text(recordCount == 1 ? "record" : "records")
                    .font(.caption2)
                    .foregroundStyle(Theme.inkSoft(scheme))
            }
        }
        .padding(20)
        .glassPanel()
    }
}

// MARK: - Due row

struct DueRow: View {
    let item: DueItem
    @Environment(\.colorScheme) private var scheme

    private var badgeColor: Color {
        switch item.urgency {
        case .overdue: return Theme.coral
        case .dueSoon: return Theme.amber
        case .upcoming: return Theme.mint
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "syringe.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(badgeColor)
                .frame(width: 40, height: 40)
                .background(Circle().fill(badgeColor.opacity(0.14)))

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(Theme.ink(scheme))
                Text(item.memberName)
                    .font(.caption)
                    .foregroundStyle(Theme.inkSoft(scheme))
            }

            Spacer()

            Text(DueDateLogic.label(for: item.dueDate, now: Date()))
                .font(.caption.weight(.bold))
                .foregroundStyle(badgeColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(badgeColor.opacity(0.14)))
                .pulseOnce()
        }
        .padding(14)
        .glassPanel(radius: Theme.cornerRadiusSmall)
    }
}

// MARK: - Flip press style

/// Member cards tilt and spring when pressed.
struct FlipPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .rotation3DEffect(
                .degrees(configuration.isPressed ? 4 : 0),
                axis: (x: 1, y: 0, z: 0),
                perspective: 0.6
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(Theme.springFast, value: configuration.isPressed)
    }
}
