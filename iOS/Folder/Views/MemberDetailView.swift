import SwiftUI
import SwiftData

struct MemberDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss
    @Bindable var member: FamilyMember

    @State private var showEdit = false
    @State private var showDeleteConfirm = false
    @State private var pdfExport: PDFExportItem?
    @State private var isExporting = false

    var body: some View {
        ZStack {
            AmbientBackground()

            ScrollView {
                VStack(spacing: 18) {
                    profileCard.cascadeIn(index: 0)

                    NavigationLink {
                        EmergencyCardView(member: member)
                    } label: {
                        emergencyRow
                    }
                    .buttonStyle(FlipPressStyle())
                    .cascadeIn(index: 1)

                    sectionLink(index: 2,
                                icon: "syringe.fill",
                                title: "Vaccinations",
                                count: member.vaccinations?.count ?? 0,
                                tint: Theme.mint) {
                        VaccinationListView(member: member)
                    }
                    sectionLink(index: 3,
                                icon: "pills.fill",
                                title: "Medications",
                                count: member.medications?.count ?? 0,
                                tint: Theme.mintDeep) {
                        MedicationListView(member: member)
                    }
                    sectionLink(index: 4,
                                icon: "stethoscope",
                                title: "Doctor visits",
                                count: member.visits?.count ?? 0,
                                tint: Theme.amber) {
                        VisitListView(member: member)
                    }
                    sectionLink(index: 5,
                                icon: "doc.fill",
                                title: "Documents",
                                count: member.documents?.count ?? 0,
                                tint: Theme.mint) {
                        DocumentListView(member: member)
                    }

                    exportButton.cascadeIn(index: 6)

                    Button(role: .destructive) {
                        showDeleteConfirm = true
                    } label: {
                        Text("Remove \(member.name) from binder")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(Theme.coral)
                    }
                    .padding(.top, 8)
                }
                .padding(20)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle(member.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { showEdit = true }
            }
        }
        .sheet(isPresented: $showEdit) {
            MemberFormView(member: member)
        }
        .sheet(item: $pdfExport) { item in
            ShareSheet(items: [item.url])
        }
        .confirmationDialog("Remove \(member.name)?",
                            isPresented: $showDeleteConfirm,
                            titleVisibility: .visible) {
            Button("Remove and delete all records", role: .destructive) {
                context.delete(member)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This deletes every vaccination, medication, visit and document for \(member.name). There is no undo.")
        }
    }

    // MARK: Profile card

    private var profileCard: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [Theme.mint, Theme.mintDeep],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 84, height: 84)
                Text(member.initials)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }

            Text(member.name)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.ink(scheme))

            HStack(spacing: 14) {
                pill(member.ageDescription, tint: Theme.mint)
                pill("Blood \(member.bloodType)", tint: Theme.mintDeep)
            }

            if !member.allergies.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 11, weight: .bold))
                    Text("Allergic to \(member.allergies.joined(separator: ", "))")
                        .lineLimit(2)
                }
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.coral)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(Theme.coral.opacity(0.12)))
            }

            if !member.conditions.isEmpty {
                Text(member.conditions.joined(separator: ", "))
                    .font(.footnote)
                    .foregroundStyle(Theme.inkSoft(scheme))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .glassPanel()
    }

    private func pill(_ text: String, tint: Color) -> some View {
        Text(text)
            .font(.caption.weight(.bold))
            .foregroundStyle(tint)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Capsule().fill(tint.opacity(0.13)))
    }

    // MARK: Emergency row

    private var emergencyRow: some View {
        HStack(spacing: 14) {
            Image(systemName: "cross.case.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(LinearGradient(colors: [Theme.coral, Theme.coralDeep],
                                             startPoint: .top, endPoint: .bottom))
                )
            VStack(alignment: .leading, spacing: 2) {
                Text("Emergency card")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(Theme.ink(scheme))
                Text("Critical info on one screen, shareable")
                    .font(.caption)
                    .foregroundStyle(Theme.inkSoft(scheme))
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.inkSoft(scheme))
        }
        .padding(16)
        .glassPanel(radius: Theme.cornerRadiusSmall)
    }

    // MARK: Section link

    private func sectionLink<Destination: View>(index: Int,
                                                icon: String,
                                                title: String,
                                                count: Int,
                                                tint: Color,
                                                @ViewBuilder destination: @escaping () -> Destination) -> some View {
        NavigationLink {
            destination()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 46, height: 46)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(tint.opacity(0.13))
                    )
                Text(title)
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(Theme.ink(scheme))
                Spacer()
                Text("\(count)")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Theme.inkSoft(scheme))
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.inkSoft(scheme))
            }
            .padding(16)
            .glassPanel(radius: Theme.cornerRadiusSmall)
        }
        .buttonStyle(FlipPressStyle())
        .cascadeIn(index: index)
    }

    // MARK: PDF export

    private var exportButton: some View {
        Button {
            exportPDF()
        } label: {
            HStack(spacing: 10) {
                if isExporting {
                    ProgressView().tint(.white)
                } else {
                    Image(systemName: "square.and.arrow.up.fill")
                        .font(.system(size: 16, weight: .semibold))
                }
                Text("Export full history as PDF")
                    .font(.system(.headline, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                    .fill(Theme.mintDeep)
            )
        }
        .disabled(isExporting)
    }

    private func exportPDF() {
        isExporting = true
        let url = PDFExporter.export(member: member)
        isExporting = false
        if let url { pdfExport = PDFExportItem(url: url) }
    }
}

// MARK: - Identifiable wrapper for sheet(item:)

struct PDFExportItem: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}

// MARK: - Share sheet wrapper

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
