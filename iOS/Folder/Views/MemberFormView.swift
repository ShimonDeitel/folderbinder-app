import SwiftUI
import SwiftData

/// Add or edit a family member. Pass nil to create.
struct MemberFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    let member: FamilyMember?

    @State private var name: String = ""
    @State private var birthdate: Date = Calendar.current.date(byAdding: .year, value: -8, to: Date()) ?? Date()
    @State private var bloodType: String = "Unknown"
    @State private var allergiesText: String = ""
    @State private var conditionsText: String = ""
    @State private var contactName: String = ""
    @State private var contactPhone: String = ""

    private var isEditing: Bool { member != nil }
    private var canSave: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()

                ScrollView {
                    VStack(spacing: 18) {
                        section("Who is this?") {
                            labeledField("Name") {
                                TextField("e.g. Maya", text: $name)
                                    .textInputAutocapitalization(.words)
                                    .accessibilityIdentifier("memberNameField")
                            }
                            Divider().opacity(0.4)
                            HStack {
                                Text("Birthdate")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(Theme.inkSoft(scheme))
                                Spacer()
                                DatePicker("", selection: $birthdate,
                                           in: ...Date(), displayedComponents: .date)
                                    .labelsHidden()
                            }
                            Divider().opacity(0.4)
                            HStack {
                                Text("Blood type")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(Theme.inkSoft(scheme))
                                Spacer()
                                Picker("Blood type", selection: $bloodType) {
                                    ForEach(BloodType.all, id: \.self) { Text($0) }
                                }
                                .pickerStyle(.menu)
                            }
                        }

                        section("Health notes") {
                            labeledField("Allergies, comma separated") {
                                TextField("e.g. Peanuts, Penicillin", text: $allergiesText)
                                    .accessibilityIdentifier("allergiesField")
                            }
                            Divider().opacity(0.4)
                            labeledField("Conditions, comma separated") {
                                TextField("e.g. Asthma", text: $conditionsText)
                            }
                        }

                        section("Emergency contact") {
                            labeledField("Contact name") {
                                TextField("e.g. Dana (mom)", text: $contactName)
                                    .textInputAutocapitalization(.words)
                            }
                            Divider().opacity(0.4)
                            labeledField("Phone") {
                                TextField("e.g. +1 555 010 2222", text: $contactPhone)
                                    .keyboardType(.phonePad)
                            }
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 40)
                }
                .scrollDismissesKeyboard(.immediately)
                .dismissKeyboardOnTap()
            }
            .navigationTitle(isEditing ? "Edit member" : "New member")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .font(.headline)
                        .disabled(!canSave)
                        .accessibilityIdentifier("saveMemberButton")
                }
            }
            .onAppear(perform: populate)
        }
        .tint(Theme.mint)
    }

    // MARK: Pieces

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(Theme.ink(scheme))
            VStack(spacing: 12, content: content)
                .padding(18)
                .glassPanel(radius: Theme.cornerRadiusSmall)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func labeledField(_ label: String, @ViewBuilder field: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(Theme.inkSoft(scheme))
            field()
                .font(.body)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Data

    private func populate() {
        guard let member else { return }
        name = member.name
        birthdate = member.birthdate
        bloodType = member.bloodType
        allergiesText = member.allergies.joined(separator: ", ")
        conditionsText = member.conditions.joined(separator: ", ")
        contactName = member.emergencyContactName
        contactPhone = member.emergencyContactPhone
    }

    private func save() {
        let allergies = splitList(allergiesText)
        let conditions = splitList(conditionsText)
        let trimmedName = name.trimmingCharacters(in: .whitespaces)

        if let member {
            member.name = trimmedName
            member.birthdate = birthdate
            member.bloodType = bloodType
            member.allergies = allergies
            member.conditions = conditions
            member.emergencyContactName = contactName.trimmingCharacters(in: .whitespaces)
            member.emergencyContactPhone = contactPhone.trimmingCharacters(in: .whitespaces)
        } else {
            let new = FamilyMember(name: trimmedName,
                                   birthdate: birthdate,
                                   bloodType: bloodType,
                                   allergies: allergies,
                                   conditions: conditions,
                                   emergencyContactName: contactName.trimmingCharacters(in: .whitespaces),
                                   emergencyContactPhone: contactPhone.trimmingCharacters(in: .whitespaces))
            context.insert(new)
        }
        dismiss()
    }

    private func splitList(_ text: String) -> [String] {
        text.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
}
