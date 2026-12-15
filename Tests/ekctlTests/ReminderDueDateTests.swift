import XCTest
import ekctlCore

/// A bare day as a reminder due date is stored as a reminder with no time: year,
/// month and day only, no time zone. These cover the pure pieces, so nothing
/// touches the real Reminders database.
final class ReminderDueDateTests: XCTestCase {

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Zurich")!
        return calendar
    }

    // ── Which inputs are date-only ───────────────────────────────────────────

    func testBareDaysAreDateOnly() {
        for input in ["2026-12-16", " 2026-12-16 ", "today", "Tomorrow", "yesterday",
                      "fri", "friday", "next fri", "last fri", "next week"] {
            XCTAssertTrue(DateParsing.isDateOnly(input, calendar: calendar), input)
        }
    }

    func testInputsWithATimeAreNotDateOnly() {
        for input in ["2026-12-16T09:00", "2026-12-16 09:00", "2026-12-16T09:00:00Z",
                      "2026-12-16T09:00:00+01:00", "tomorrow 3pm", "next fri at 09:00",
                      "fri 5pm", "14:30", "noon", "now", "+2h", "+3d"] {
            XCTAssertFalse(DateParsing.isDateOnly(input, calendar: calendar), input)
        }
    }

    func testInvalidInputIsNotDateOnly() {
        for input in ["", "  ", "2026-02-31", "9", "banana"] {
            XCTAssertFalse(DateParsing.isDateOnly(input, calendar: calendar), input)
        }
    }

    // ── Components stored on the reminder ────────────────────────────────────

    func testDateOnlyComponentsHaveOnlyYearMonthDay() throws {
        let date = try XCTUnwrap(DateParsing.parse(
            "2026-12-16", now: Date(timeIntervalSince1970: 0), calendar: calendar))
        let components = EventKitManager.reminderDueComponents(
            for: date, dateOnly: true, calendar: calendar)
        XCTAssertEqual(components.year, 2026)
        XCTAssertEqual(components.month, 12)
        XCTAssertEqual(components.day, 16)
        XCTAssertNil(components.hour)
        XCTAssertNil(components.minute)
        XCTAssertNil(components.second)
        XCTAssertNil(components.timeZone)
    }

    func testTimedComponentsKeepTimeAndTimeZone() throws {
        let date = try XCTUnwrap(DateParsing.parse(
            "2026-12-16T09:30", now: Date(timeIntervalSince1970: 0), calendar: calendar))
        let components = EventKitManager.reminderDueComponents(
            for: date, dateOnly: false, calendar: calendar)
        XCTAssertEqual(components.year, 2026)
        XCTAssertEqual(components.month, 12)
        XCTAssertEqual(components.day, 16)
        XCTAssertEqual(components.hour, 9)
        XCTAssertEqual(components.minute, 30)
        XCTAssertEqual(components.second, 0)
        XCTAssertEqual(components.timeZone, calendar.timeZone)
    }
}
