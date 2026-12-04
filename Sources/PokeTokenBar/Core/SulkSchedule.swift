import Foundation

/// When the companion sulks: after `threshold` of no token usage. With `countsWeekends` false, time
/// spent on Saturdays and Sundays (local calendar) does not count toward it, so a quiet weekend does
/// not leave the companion sulking on Monday morning. No holiday list: that would need a network fetch.
struct SulkPolicy: Equatable, Sendable {
    /// Settings range for the threshold, in hours.
    static let hoursRange = 1...72
    static let defaultHours = 3

    var threshold: TimeInterval = PokemonBalance.sulkAfterIdle
    var countsWeekends = true

    /// Days walked back from now before the rest of a very long idle is counted as-is.
    static let maxWalkedDays = 400

    /// The part of `idle` (ending at `now`) that counts toward the threshold.
    func countedIdle(_ idle: TimeInterval, now: Date, calendar: Calendar = .current) -> TimeInterval {
        guard !countsWeekends, idle > 0 else { return idle }
        let start = now.addingTimeInterval(-idle)
        var counted: TimeInterval = 0
        var segmentEnd = now
        var dayStart = calendar.startOfDay(for: now)
        for _ in 0..<Self.maxWalkedDays {
            let segmentStart = max(start, dayStart)
            if !calendar.isDateInWeekend(dayStart) {
                counted += segmentEnd.timeIntervalSince(segmentStart)
            }
            if segmentStart <= start { return counted }
            segmentEnd = dayStart
            guard let previous = calendar.date(byAdding: .day, value: -1, to: dayStart) else { break }
            dayStart = previous
        }
        return counted + max(0, segmentEnd.timeIntervalSince(start))
    }
}
