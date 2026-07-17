import SwiftUI
import SwiftData

// MARK: - List

struct VisitListView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var scheme
    @Bindable var member: FamilyMember
    @State private var showAdd = false

    private var sorted: [DoctorVisit] {
        (member.visits ?? []).sorted { $0.date > $1.date }
    }

    var body: some View {
        ZStack {
            AmbientBackground()

            if sorted.isEmpty {
                RecordEmptyState(icon: "stethoscope",
                                 title: "No visits yet",
                                 message: "Keep a simple log of every appointment: who you saw and what was said.")
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(Array(sorted.enumerated()), id: \.element.persistentModelID) { index, visit in
                            VisitRow(visit: visit) { context.delete(visit) }
                                .cascadeIn(index: index)
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 40)
                }
                .scrollIndicators(.hidden)
            }
        }
        .navigationTitle("Doctor visits")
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
            VisitFormView(member: member)
        }
    }
}

struct VisitRow: View {
    @Environment(\.colorScheme) private var scheme
    let visit: DoctorVisit
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 14) {
                Image(systemName: "stethoscope")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.amber)
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(Theme.amber.opacity(0.14)))

                VStack(alignment: .leading, spacing: 3) {
                    Text(visit.provider)
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(Theme.ink(scheme))
                    Text(visit.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(Theme.inkSoft(scheme))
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

            if !visit.reason.isEmpty {
                Text(visit.reason)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Theme.ink(scheme).opacity(0.8))
            }
            if !visit.notes.isEmpty {
                Text(visit.notes)
                    .font(.footnote)
                    .foregroundStyle(Theme.inkSoft(scheme))
                    .lineLimit(4)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(radius: Theme.cornerRadiusSmall)
    }
}

// MARK: - Form

struct VisitFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    let member: FamilyMember

    @State private var date = Date()
    @State private var provider = ""
    @State private var reason = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        DatePicker("Visit date", selection: $date,
                                   in: ...Date(), displayedComponents: .date)
                            .font(.subheadline.weight(.medium))
                        Divider().opacity(0.4)
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Provider")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(Theme.inkSoft(scheme))
                            TextField("e.g. Dr. Levi, pediatrician", text: $provider)
                        }
                        Divider().opacity(0.4)
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Reason")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(Theme.inkSoft(scheme))
                            TextField("e.g. Annual checkup", text: $reason)
                        }
                        Divider().opacity(0.4)
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Notes")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(Theme.inkSoft(scheme))
                            TextField("What did the doctor say?", text: $notes, axis: .vertical)
                                .lineLimit(3...8)
                        }
                    }
                    .padding(18)
                    .glassPanel(radius: Theme.cornerRadiusSmall)
                    .padding(20)
                }
                .scrollDismissesKeyboard(.immediately)
                .dismissKeyboardOnTap()
            }
            .navigationTitle("New visit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let visit = DoctorVisit(date: date,
                                                provider: provider.trimmingCharacters(in: .whitespaces),
                                                reason: reason.trimmingCharacters(in: .whitespaces),
                                                notes: notes)
                        if member.visits == nil { member.visits = [] }
                        member.visits?.append(visit)
                        dismiss()
                    }
                    .font(.headline)
                    .disabled(provider.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .tint(Theme.mint)
    }
}
