import XCTest
import SwiftData
@testable import Folder

final class FolderTests: XCTestCase {

    private let cal = Calendar.current

    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: d))!
    }

    // MARK: - Due-date math

    func testUrgencyOverdueWhenDatePassed() {
        let now = date(2026, 7, 15)
        let due = date(2026, 7, 1)
        XCTAssertEqual(DueDateLogic.urgency(for: due, now: now), .overdue)
    }

    func testUrgencyDueSoonWithinThirtyDays() {
        let now = date(2026, 7, 15)
        XCTAssertEqual(DueDateLogic.urgency(for: date(2026, 7, 15), now: now), .dueSoon,
                       "Same day counts as due soon, not overdue")
        XCTAssertEqual(DueDateLogic.urgency(for: date(2026, 8, 14), now: now), .dueSoon)
    }

    func testUrgencyUpcomingAndBeyondWindow() {
        let now = date(2026, 7, 15)
        XCTAssertEqual(DueDateLogic.urgency(for: date(2026, 10, 1), now: now), .upcoming)
        XCTAssertNil(DueDateLogic.urgency(for: date(2027, 6, 1), now: now),
                     "Dates beyond 180 days should not surface")
    }

    func testDaysUntilIgnoresTimeOfDay() {
        let morning = cal.date(from: DateComponents(year: 2026, month: 7, day: 15, hour: 6))!
        let dueEvening = cal.date(from: DateComponents(year: 2026, month: 7, day: 16, hour: 23))!
        XCTAssertEqual(DueDateLogic.daysUntil(dueEvening, now: morning), 1)
    }

    func testDueLabels() {
        let now = date(2026, 7, 15)
        XCTAssertEqual(DueDateLogic.label(for: date(2026, 7, 15), now: now), "Due today")
        XCTAssertEqual(DueDateLogic.label(for: date(2026, 7, 16), now: now), "Due tomorrow")
        XCTAssertEqual(DueDateLogic.label(for: date(2026, 7, 20), now: now), "Due in 5 days")
        XCTAssertEqual(DueDateLogic.label(for: date(2026, 7, 13), now: now), "Overdue by 2 days")
    }

    func testTimelineSortsOverdueFirstThenByDate() {
        let now = date(2026, 7, 15)
        let items = DueDateLogic.timeline(from: [
            (id: "a", memberName: "Maya", title: "Flu shot", dueDate: date(2026, 9, 1)),
            (id: "b", memberName: "Noam", title: "Tetanus", dueDate: date(2026, 7, 1)),
            (id: "c", memberName: "Maya", title: "MMR", dueDate: date(2026, 7, 20)),
            (id: "d", memberName: "Dana", title: "HPV", dueDate: date(2028, 1, 1)) // filtered out
        ], now: now)

        XCTAssertEqual(items.map(\.id), ["b", "c", "a"],
                       "Overdue first, then due-soon, then upcoming; far-future filtered")
        XCTAssertTrue(items[0].isOverdue)
        XCTAssertFalse(items[1].isOverdue)
    }

    // MARK: - Emergency card assembly

    func testEmergencyCardIncludesOnlyActiveMedications() {
        let card = EmergencyCardBuilder.build(
            name: "Maya",
            birthdate: date(2018, 3, 2),
            bloodType: "A+",
            allergies: ["Peanuts"],
            conditions: [],
            medications: [
                (name: "Ventolin", dose: "2 puffs", isActive: true),
                (name: "Amoxicillin", dose: "250 mg", isActive: false)
            ],
            contactName: "Dana",
            contactPhone: "+972 50 000 0000",
            now: date(2026, 7, 15)
        )
        XCTAssertEqual(card.medicationLines, ["Ventolin, 2 puffs"])
        XCTAssertEqual(card.bloodType, "A+")
        XCTAssertTrue(card.hasAllergies)
        XCTAssertEqual(card.allergyLine, "Peanuts")
        XCTAssertEqual(card.contactLine, "Dana  +972 50 000 0000")
    }

    func testEmergencyCardCollapsesEmptyFieldsToPlaceholders() {
        let card = EmergencyCardBuilder.build(
            name: "Noam",
            birthdate: date(2020, 1, 1),
            bloodType: "",
            allergies: ["  ", ""],
            conditions: [],
            medications: [],
            contactName: "",
            contactPhone: "",
            now: date(2026, 7, 15)
        )
        XCTAssertEqual(card.bloodType, "Unknown")
        XCTAssertFalse(card.hasAllergies)
        XCTAssertEqual(card.allergyLine, "No known allergies")
        XCTAssertEqual(card.conditionLine, "None recorded")
        XCTAssertEqual(card.contactLine, "Not set")
        XCTAssertTrue(card.medicationLines.isEmpty)
    }

    // MARK: - Member logic

    func testAgeDescription() {
        let now = date(2026, 7, 15)
        XCTAssertEqual(MemberLogic.ageDescription(birthdate: date(2018, 7, 1), now: now), "8 years old")
        XCTAssertEqual(MemberLogic.ageDescription(birthdate: date(2026, 3, 15), now: now), "4 months old")
        XCTAssertEqual(MemberLogic.ageDescription(birthdate: date(2026, 7, 1), now: now), "2 weeks old")
        XCTAssertEqual(MemberLogic.ageDescription(birthdate: date(2026, 7, 14), now: now), "1 day old")
    }

    func testInitials() {
        XCTAssertEqual(MemberLogic.initials(for: "Maya Cohen"), "MC")
        XCTAssertEqual(MemberLogic.initials(for: "Noam"), "N")
        XCTAssertEqual(MemberLogic.initials(for: "  "), "?")
        XCTAssertEqual(MemberLogic.initials(for: "anna maria lopez"), "AL")
    }

    func testFreeTierMemberCap() {
        XCTAssertTrue(MemberLogic.canAddMember(currentCount: 0, isPro: false))
        XCTAssertTrue(MemberLogic.canAddMember(currentCount: 1, isPro: false))
        XCTAssertFalse(MemberLogic.canAddMember(currentCount: 2, isPro: false))
        XCTAssertTrue(MemberLogic.canAddMember(currentCount: 99, isPro: true))
    }

    // MARK: - Member CRUD through SwiftData (in-memory)

    @MainActor
    func testMemberCRUDAndCascadeDelete() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: FamilyMember.self, Vaccination.self, Medication.self,
                DoctorVisit.self, MedicalDocument.self,
            configurations: config
        )
        let context = container.mainContext

        let member = FamilyMember(name: "Maya", birthdate: date(2018, 3, 2), bloodType: "A+")
        context.insert(member)

        let vac = Vaccination(name: "Tetanus", dateGiven: date(2025, 6, 1), nextDueDate: date(2035, 6, 1))
        member.vaccinations = [vac]
        let med = Medication(name: "Ventolin", dose: "2 puffs", schedule: "As needed")
        member.medications = [med]
        try context.save()

        var members = try context.fetch(FetchDescriptor<FamilyMember>())
        XCTAssertEqual(members.count, 1)
        XCTAssertEqual(members.first?.vaccinations?.count, 1)
        XCTAssertEqual(members.first?.medications?.first?.name, "Ventolin")

        // Update
        member.bloodType = "O-"
        try context.save()
        members = try context.fetch(FetchDescriptor<FamilyMember>())
        XCTAssertEqual(members.first?.bloodType, "O-")

        // Cascade delete
        context.delete(member)
        try context.save()
        XCTAssertEqual(try context.fetch(FetchDescriptor<FamilyMember>()).count, 0)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Vaccination>()).count, 0,
                       "Deleting a member must cascade to their vaccinations")
        XCTAssertEqual(try context.fetch(FetchDescriptor<Medication>()).count, 0,
                       "Deleting a member must cascade to their medications")
    }
}
