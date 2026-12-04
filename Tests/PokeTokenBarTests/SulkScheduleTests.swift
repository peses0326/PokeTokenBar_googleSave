import XCTest
@testable import PokeTokenBar

// Sulk timer settings: the threshold hours and whether weekends count toward it.

private func seoulCalendar() -> Calendar {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = TimeZone(identifier: "Asia/Seoul")!
    return c
}

private func at(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ min: Int = 0) -> Date {
    seoulCalendar().date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
}

final class SulkPolicyTests: XCTestCase {
    private let cal = seoulCalendar()
    // 2026-12-04 is a Friday, 12-05/06 the weekend, 12-07 a Monday.

    func testCountingWeekendsPassesIdleThrough() {
        let policy = SulkPolicy(threshold: 3600, countsWeekends: true)
        let idle: TimeInterval = 70 * 3600
        XCTAssertEqual(policy.countedIdle(idle, now: at(2026, 12, 7, 10), calendar: cal), idle)
    }

    func testWeekendIsSkipped() {
        let policy = SulkPolicy(countsWeekends: false)
        // Friday 22:00 → Monday 10:00: 2 h Friday + 10 h Monday count, the weekend does not.
        let now = at(2026, 12, 7, 10)
        let idle = now.timeIntervalSince(at(2026, 12, 4, 22))
        XCTAssertEqual(policy.countedIdle(idle, now: now, calendar: cal), 12 * 3600)
    }

    func testIdleEntirelyOnWeekendCountsZero() {
        let policy = SulkPolicy(countsWeekends: false)
        let now = at(2026, 12, 6, 18)
        XCTAssertEqual(policy.countedIdle(now.timeIntervalSince(at(2026, 12, 5, 9)), now: now, calendar: cal), 0)
    }

    func testWithinOneWeekday() {
        let policy = SulkPolicy(countsWeekends: false)
        XCTAssertEqual(policy.countedIdle(5400, now: at(2026, 12, 3, 15), calendar: cal), 5400)
    }
}
