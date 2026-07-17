import Foundation

/// The assembled content of an emergency card. Pure value type so the
/// assembly rules can be unit tested without SwiftData.
struct EmergencyCardContent: Equatable {
    var name: String
    var ageLine: String
    var bloodType: String
    var allergyLine: String
    var hasAllergies: Bool
    var medicationLines: [String]
    var contactLine: String
    var conditionLine: String
}

enum EmergencyCardBuilder {

    /// Assemble a card from raw values. Active medications only; empty fields
    /// collapse into friendly placeholders so the card never shows blanks.
    static func build(name: String,
                      birthdate: Date,
                      bloodType: String,
                      allergies: [String],
                      conditions: [String],
                      medications: [(name: String, dose: String, isActive: Bool)],
                      contactName: String,
                      contactPhone: String,
                      now: Date = Date()) -> EmergencyCardContent {

        let cleanAllergies = allergies
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let cleanConditions = conditions
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let activeMeds = medications
            .filter { $0.isActive }
            .map { med -> String in
                let dose = med.dose.trimmingCharacters(in: .whitespacesAndNewlines)
                return dose.isEmpty ? med.name : "\(med.name), \(med.dose)"
            }

        let contact: String
        let trimmedName = contactName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPhone = contactPhone.trimmingCharacters(in: .whitespacesAndNewlines)
        switch (trimmedName.isEmpty, trimmedPhone.isEmpty) {
        case (false, false): contact = "\(trimmedName)  \(trimmedPhone)"
        case (false, true):  contact = trimmedName
        case (true, false):  contact = trimmedPhone
        case (true, true):   contact = "Not set"
        }

        return EmergencyCardContent(
            name: name,
            ageLine: MemberLogic.ageDescription(birthdate: birthdate, now: now),
            bloodType: bloodType.isEmpty ? "Unknown" : bloodType,
            allergyLine: cleanAllergies.isEmpty ? "No known allergies" : cleanAllergies.joined(separator: ", "),
            hasAllergies: !cleanAllergies.isEmpty,
            medicationLines: activeMeds,
            contactLine: contact,
            conditionLine: cleanConditions.isEmpty ? "None recorded" : cleanConditions.joined(separator: ", ")
        )
    }

    /// Convenience overload building straight from a SwiftData member.
    static func build(from member: FamilyMember, now: Date = Date()) -> EmergencyCardContent {
        build(name: member.name,
              birthdate: member.birthdate,
              bloodType: member.bloodType,
              allergies: member.allergies,
              conditions: member.conditions,
              medications: (member.medications ?? []).map { ($0.name, $0.dose, $0.isActive) },
              contactName: member.emergencyContactName,
              contactPhone: member.emergencyContactPhone,
              now: now)
    }
}
