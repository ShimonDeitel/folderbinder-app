import SwiftUI
import SwiftData

// MARK: - List

struct VaccinationListView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var scheme
    @Bindable var member: FamilyMember
    @State private var showAdd = false

    private var sorted: [Vaccination] {
        (member.vaccinations ?? []).sorted { $0.dateGiven > $1.dateGiven }
    }

    var body: some View {
        ZStack {
            AmbientBackground()

            if sorted.isEmpty {
                RecordEmptyState(icon: "syringe.fill",
                                 title: "No vaccinations yet",
                                 message: "Record each shot with its date and when the next dose is due.")
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(Array(sorted.enumerated()), id: \.element.persistentModelID) { index, vac in
                            VaccinationRow(vaccination: vac) {
                                context.delete(vac)
                            }
                            .cascadeIn(index: index)
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 40)
                }
                .scrollIndicators(.hidden)
            }
        }
        .navigationTitle("Vaccinations")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAdd = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 15, weight: .bold))
                }
            }
        }
        .sheet(isPresented: $showAdd) {
            VaccinationFormView(member: member)
        }
    }
}

struct VaccinationRow: View {
    @Environment(\.colorScheme) private var scheme
    let vaccination: Vaccination
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "syringe.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.mint)
                .frame(width: 42, height: 42)
                .background(Circle().fill(Theme.mint.opacity(0.13)))

            VStack(alignment: .leading, spacing: 3) {
                Text(vaccination.name)
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(Theme.ink(scheme))
                Text("Given \(vaccination.dateGiven.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(Theme.inkSoft(scheme))
                if let due = vaccination.nextDueDate {
                    Text(DueDateLogic.label(for: due, now: Date()))
                        .font(.caption.weight(.bold))
                        .foregroundStyle(DueDateLogic.daysUntil(due, now: Date()) < 0 ? Theme.coral : Theme.mintDeep)
                }
            }
            Spacer()
            Menu {
                Button(role: .destructive, action: onDelete) {
                    Label("Delete", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.inkSoft(scheme))
                    .frame(width: 34, height: 34)
            }
        }
        .padding(14)
        .glassPanel(radius: Theme.cornerRadiusSmall)
    }
}

// MARK: - Form

struct VaccinationFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    let member: FamilyMember

    @State private var name = ""
    @State private var dateGiven = Date()
    @State private var hasNextDue = false
    @State private var nextDue = Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        VStack(spacing: 14) {
                            VStack(alignment: .leading, spacing: 5) {
                                Text("Vaccine name")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(Theme.inkSoft(scheme))
                                TextField("e.g. Tetanus booster", text: $name)
                                    .accessibilityIdentifier("vaccineNameField")
                            }
                            Divider().opacity(0.4)
                            DatePicker("Date given", selection: $dateGiven,
                                       in: ...Date(), displayedComponents: .date)
                                .font(.subheadline.weight(.medium))
                            Divider().opacity(0.4)
                            Toggle("Has a next due date", isOn: $hasNextDue.animation(Theme.spring))
                                .font(.subheadline.weight(.medium))
                                .tint(Theme.mint)
                            if hasNextDue {
                                DatePicker("Next due", selection: $nextDue, displayedComponents: .date)
                                    .font(.subheadline.weight(.medium))
                            }
                            Divider().opacity(0.4)
                            VStack(alignment: .leading, spacing: 5) {
                                Text("Notes, optional")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(Theme.inkSoft(scheme))
                                TextField("e.g. Left arm, no reaction", text: $notes, axis: .vertical)
                                    .lineLimit(2...4)
                            }
                        }
                        .padding(18)
                        .glassPanel(radius: Theme.cornerRadiusSmall)
                    }
                    .padding(20)
                }
                .scrollDismissesKeyboard(.immediately)
                .dismissKeyboardOnTap()
            }
            .navigationTitle("New vaccination")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let vac = Vaccination(name: name.trimmingCharacters(in: .whitespaces),
                                              dateGiven: dateGiven,
                                              nextDueDate: hasNextDue ? nextDue : nil,
                                              notes: notes)
                        if member.vaccinations == nil { member.vaccinations = [] }
                        member.vaccinations?.append(vac)
                        dismiss()
                    }
                    .font(.headline)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .tint(Theme.mint)
    }
}

// MARK: - Shared empty state

struct RecordEmptyState: View {
    @Environment(\.colorScheme) private var scheme
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 38, weight: .medium))
                .foregroundStyle(Theme.mint)
                .frame(width: 90, height: 90)
                .background(Circle().fill(Theme.mint.opacity(0.12)))
                .pulseOnce()
            Text(title)
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(Theme.ink(scheme))
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Theme.inkSoft(scheme))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}
