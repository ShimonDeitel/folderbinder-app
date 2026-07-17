import Foundation

/// Pure, testable helpers for member display logic. No SwiftData dependency.
enum MemberLogic {

    /// "3 years old", "11 months old", "2 weeks old"
    static func ageDescription(birthdate: Date, now: Date) -> String {
        guard birthdate <= now else { return "Not born yet" }
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month, .day], from: birthdate, to: now)
        let years = comps.year ?? 0
        let months = comps.month ?? 0
        let days = comps.day ?? 0
        if years >= 1 {
            return years == 1 ? "1 year old" : "\(years) years old"
        }
        if months >= 1 {
            return months == 1 ? "1 month old" : "\(months) months old"
        }
        let weeks = days / 7
        if weeks >= 1 {
            return weeks == 1 ? "1 week old" : "\(weeks) weeks old"
        }
        return days == 1 ? "1 day old" : "\(max(days, 0)) days old"
    }

    /// Uppercased initials from a full name, max two letters. "Maya Cohen" -> "MC"
    static func initials(for name: String) -> String {
        let parts = name
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(separator: " ")
            .filter { !$0.isEmpty }
        guard !parts.isEmpty else { return "?" }
        let first = parts.first!.prefix(1)
        if parts.count > 1, let last = parts.last {
            return (first + last.prefix(1)).uppercased()
        }
        return first.uppercased()
    }

    /// Free tier allows this many family members; Pro removes the cap.
    static let freeMemberLimit = 2

    static func canAddMember(currentCount: Int, isPro: Bool) -> Bool {
        if isPro { return true }
        return currentCount < freeMemberLimit
    }
}
