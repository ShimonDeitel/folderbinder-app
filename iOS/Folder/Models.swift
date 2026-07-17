import Foundation
import SwiftData

// MARK: - Family Member

@Model
final class FamilyMember {
    var name: String = ""
    var birthdate: Date = Date()
    var bloodType: String = "Unknown"
    var allergies: [String] = []
    var conditions: [String] = []
    var emergencyContactName: String = ""
    var emergencyContactPhone: String = ""
    var createdAt: Date = Date()

    @Relationship(deleteRule: .cascade, inverse: \Vaccination.member)
    var vaccinations: [Vaccination]? = []

    @Relationship(deleteRule: .cascade, inverse: \Medication.member)
    var medications: [Medication]? = []

    @Relationship(deleteRule: .cascade, inverse: \DoctorVisit.member)
    var visits: [DoctorVisit]? = []

    @Relationship(deleteRule: .cascade, inverse: \MedicalDocument.member)
    var documents: [MedicalDocument]? = []

    init(name: String,
         birthdate: Date,
         bloodType: String = "Unknown",
         allergies: [String] = [],
         conditions: [String] = [],
         emergencyContactName: String = "",
         emergencyContactPhone: String = "") {
        self.name = name
        self.birthdate = birthdate
        self.bloodType = bloodType
        self.allergies = allergies
        self.conditions = conditions
        self.emergencyContactName = emergencyContactName
        self.emergencyContactPhone = emergencyContactPhone
        self.createdAt = Date()
    }

    var ageDescription: String {
        MemberLogic.ageDescription(birthdate: birthdate, now: Date())
    }

    var initials: String {
        MemberLogic.initials(for: name)
    }
}

// MARK: - Vaccination

@Model
final class Vaccination {
    var name: String = ""
    var dateGiven: Date = Date()
    var nextDueDate: Date?
    var notes: String = ""
    var member: FamilyMember?

    init(name: String, dateGiven: Date, nextDueDate: Date? = nil, notes: String = "") {
        self.name = name
        self.dateGiven = dateGiven
        self.nextDueDate = nextDueDate
        self.notes = notes
    }
}

// MARK: - Medication

@Model
final class Medication {
    var name: String = ""
    var dose: String = ""
    var schedule: String = ""
    var isActive: Bool = true
    var startedAt: Date = Date()
    var notes: String = ""
    var member: FamilyMember?

    init(name: String, dose: String, schedule: String, isActive: Bool = true, notes: String = "") {
        self.name = name
        self.dose = dose
        self.schedule = schedule
        self.isActive = isActive
        self.startedAt = Date()
        self.notes = notes
    }
}

// MARK: - Doctor Visit

@Model
final class DoctorVisit {
    var date: Date = Date()
    var provider: String = ""
    var reason: String = ""
    var notes: String = ""
    var member: FamilyMember?

    init(date: Date, provider: String, reason: String = "", notes: String = "") {
        self.date = date
        self.provider = provider
        self.reason = reason
        self.notes = notes
    }
}

// MARK: - Medical Document

@Model
final class MedicalDocument {
    var title: String = ""
    var addedAt: Date = Date()
    @Attribute(.externalStorage) var imageData: Data = Data()
    var member: FamilyMember?

    init(title: String, imageData: Data) {
        self.title = title
        self.imageData = imageData
        self.addedAt = Date()
    }
}

// MARK: - Blood types

enum BloodType {
    static let all: [String] = [
        "Unknown", "A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"
    ]
}
