import SwiftUI
import SwiftData

// MARK: - List

struct MedicationListView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var scheme
    @Bindable var member: FamilyMember
    @State private var showAdd = false

    private var active: [Medication] {
        (member.medications ?? []).filter { $0.isActive }.sorted { $0.name < $1.name }
    }
    private var inactive: [Medication] {
        (member.medications ?? []).filter { !$0.isActive }.sorted { $0.name < $1.name }
    }

    var body: some View {
        ZStack {
            AmbientBackground()

            if active.isEmpty && inactive.isEmpty {
                RecordEmptyState(icon: "pills.fill",
                                 title: "No medications yet",
                                 message: "Track what \(member.name) takes, the dose, and the schedule.")
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if !active.isEmpty {
                            sectionHeader("Active")
                            ForEach(Array(active.enumerated()), id: \.element.persistentModelID) { index, med in
                                MedicationRow(medication: med) { context.delete(med) }
                                    .cascadeIn(index: index)
                            }
                        }
                        if !inactive.isEmpty {
                            sectionHeader("Past")
                                .padding(.top, 8)
                            ForEach(Array(inactive.enumerated()), id: \.element.persistentModelID) { index, med in
                                MedicationRow(medication: med) { context.delete(med) }
                                    .cascadeIn(index: index)
                                    .opacity(0.7)
                            }
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 40)
                }
                .scrollIndicators(.hidden)
            }
        }
        .navigationTitle("Medications")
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
            MedicationFormView(member: member)
        }
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(.headline, design: .rounded))
            .foregroundStyle(Theme.ink(scheme))
    }
}

struct MedicationRow: View {
    @Environment(\.colorScheme) private var scheme
    @Bindable var medication: Medication
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "pills.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(medication.isActive ? Theme.mintDeep : Theme.inkSoft(scheme))
                .frame(width: 42, height: 42)
                .background(Circle().fill((medication.isActive ? Theme.mintDeep : Theme.inkSoft(scheme)).opacity(0.13)))

            VStack(alignment: .leading, spacing: 3) {
                Text(medication.name)
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(Theme.ink(scheme))
                if !medication.dose.isEmpty || !medication.schedule.isEmpty {
                    Text([medication.dose, medication.schedule]
                        .filter { !$0.isEmpty }
                        .joined(separator: "  "))
                        .font(.caption)
                        .foregroundStyle(Theme.inkSoft(scheme))
                }
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { medication.isActive },
                set: { newValue in
                    withAnimation(Theme.spring) { medication.isActive = newValue }
                }
            ))
            .labelsHidden()
            .tint(Theme.mint)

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

struct MedicationFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    let member: FamilyMember

    @State private var name = ""
    @State private var dose = ""
    @State private var schedule = ""
    @State private var isActive = true
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        field("Medication name", text: $name, placeholder: "e.g. Ventolin inhaler")
                        field("Dose", text: $dose, placeholder: "e.g. 100 mcg, 2 puffs")
                        field("Schedule", text: $schedule, placeholder: "e.g. As needed / Every morning")
                        Toggle("Currently taking", isOn: $isActive)
                            .font(.subheadline.weight(.medium))
                            .tint(Theme.mint)
                        field("Notes, optional", text: $notes, placeholder: "e.g. Take with food")
                    }
                    .padding(18)
                    .glassPanel(radius: Theme.cornerRadiusSmall)
                    .padding(20)
                }
                .scrollDismissesKeyboard(.immediately)
                .dismissKeyboardOnTap()
            }
            .navigationTitle("New medication")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let med = Medication(name: name.trimmingCharacters(in: .whitespaces),
                                             dose: dose.trimmingCharacters(in: .whitespaces),
                                             schedule: schedule.trimmingCharacters(in: .whitespaces),
                                             isActive: isActive,
                                             notes: notes)
                        if member.medications == nil { member.medications = [] }
                        member.medications?.append(med)
                        dismiss()
                    }
                    .font(.headline)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .tint(Theme.mint)
    }

    private func field(_ label: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(Theme.inkSoft(scheme))
            TextField(placeholder, text: text)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
