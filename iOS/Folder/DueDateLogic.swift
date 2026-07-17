import Foundation

/// A single item surfaced on the home timeline. Pure value type, fully testable.
struct DueItem: Identifiable, Equatable {
    enum Urgency: Int, Comparable {
        case overdue = 0
        case dueSoon = 1      // within 30 days
        case upcoming = 2     // within 180 days

        static func < (lhs: Urgency, rhs: Urgency) -> Bool { lhs.rawValue < rhs.rawValue }
    }

    let id: String
    let memberName: String
    let title: String
    let dueDate: Date
    let urgency: Urgency

    var isOverdue: Bool { urgency == .overdue }
}

/// Pure next-due date math, decoupled from SwiftData models.
enum DueDateLogic {

    static let dueSoonWindowDays = 30
    static let upcomingWindowDays = 180

    /// Classify a due date relative to `now`. Returns nil when the date is
    /// beyond the upcoming window (not worth surfacing yet).
    static func urgency(for dueDate: Date, now: Date) -> DueItem.Urgency? {
        let cal = Calendar.current
        let startOfToday = cal.startOfDay(for: now)
        let startOfDue = cal.startOfDay(for: dueDate)
        let days = cal.dateComponents([.day], from: startOfToday, to: startOfDue).day ?? 0
        if days < 0 { return .overdue }
        if days <= dueSoonWindowDays { return .dueSoon }
        if days <= upcomingWindowDays { return .upcoming }
        return nil
    }

    /// Whole days from `now` until `dueDate` (negative when past).
    static func daysUntil(_ dueDate: Date, now: Date) -> Int {
        let cal = Calendar.current
        let a = cal.startOfDay(for: now)
        let b = cal.startOfDay(for: dueDate)
        return cal.dateComponents([.day], from: a, to: b).day ?? 0
    }

    /// Human label: "Overdue by 12 days", "Due today", "Due in 3 days", "Due Oct 2".
    static func label(for dueDate: Date, now: Date) -> String {
        let days = daysUntil(dueDate, now: now)
        if days < 0 {
            let n = abs(days)
            return n == 1 ? "Overdue by 1 day" : "Overdue by \(n) days"
        }
        if days == 0 { return "Due today" }
        if days == 1 { return "Due tomorrow" }
        if days <= dueSoonWindowDays { return "Due in \(days) days" }
        let fmt = DateFormatter()
        fmt.dateFormat = "MMM d"
        return "Due \(fmt.string(from: dueDate))"
    }

    /// Build the sorted home timeline from raw tuples so the math is testable
    /// without instantiating SwiftData models.
    /// Input: (id, memberName, itemTitle, dueDate)
    static func timeline(from entries: [(id: String, memberName: String, title: String, dueDate: Date)],
                         now: Date) -> [DueItem] {
        entries.compactMap { entry in
            guard let urgency = urgency(for: entry.dueDate, now: now) else { return nil }
            return DueItem(id: entry.id,
                           memberName: entry.memberName,
                           title: entry.title,
                           dueDate: entry.dueDate,
                           urgency: urgency)
        }
        .sorted { a, b in
            if a.urgency != b.urgency { return a.urgency < b.urgency }
            return a.dueDate < b.dueDate
        }
    }
}
