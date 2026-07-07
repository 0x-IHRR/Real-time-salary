import Foundation
import Testing
@testable import RealTimeWagesCore

@Suite("History")
struct HistoryTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    @Test("daily snapshots are queried by local date key")
    func dailySnapshotsAreQueriedByLocalDateKey() throws {
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 7, day: 6, hour: 23)))
        let snapshot = DailySnapshot(
            date: date,
            earnedAmount: Decimal(258),
            currency: "CNY",
            recordedAt: date,
            calendar: calendar
        )
        let history = AppHistory(dailySnapshots: [snapshot])

        #expect(history.dailySnapshot(on: date, calendar: calendar)?.earnedAmount == Decimal(258))
    }

    @Test("upserting daily snapshots replaces the same date and keeps order")
    func upsertingDailySnapshotsReplacesSameDateAndKeepsOrder() throws {
        let firstDate = try #require(calendar.date(from: DateComponents(year: 2026, month: 7, day: 6)))
        let secondDate = try #require(calendar.date(from: DateComponents(year: 2026, month: 7, day: 7)))
        var history = AppHistory()

        history.upsertDailySnapshot(
            DailySnapshot(date: secondDate, earnedAmount: Decimal(300), currency: "CNY", recordedAt: secondDate, calendar: calendar)
        )
        history.upsertDailySnapshot(
            DailySnapshot(date: firstDate, earnedAmount: Decimal(200), currency: "CNY", recordedAt: firstDate, calendar: calendar)
        )
        history.upsertDailySnapshot(
            DailySnapshot(date: firstDate, earnedAmount: Decimal(250), currency: "CNY", recordedAt: secondDate, calendar: calendar)
        )

        #expect(history.dailySnapshots.map(\.dateKey) == ["2026-07-06", "2026-07-07"])
        #expect(history.dailySnapshots.first?.earnedAmount == Decimal(250))
    }
}
