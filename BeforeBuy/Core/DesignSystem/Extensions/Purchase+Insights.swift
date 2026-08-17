import Foundation

extension Purchase {
    enum DeadlineKind {
        case trial, renewal, returnWindow
    }

    /// The soonest not-yet-passed trial/renewal/return date, if any.
    var earliestUpcomingDeadline: (date: Date, kind: DeadlineKind)? {
        let candidates: [(Date?, DeadlineKind)] = [
            (trialEndDate, .trial),
            (renewalDate, .renewal),
            (returnDeadline, .returnWindow)
        ]
        return candidates
            .compactMap { date, kind in date.map { (date: $0, kind: kind) } }
            .filter { $0.date >= Date() }
            .min { $0.date < $1.date }
    }

    /// True when the next deadline lands within the "act now" window.
    var needsAttentionSoon: Bool {
        guard let deadline = earliestUpcomingDeadline?.date else { return false }
        let horizon = Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date()
        return deadline <= horizon
    }
}
