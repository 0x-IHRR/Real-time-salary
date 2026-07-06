import Foundation
import Testing
@testable import RealTimeWagesCore

@Suite("Part-time work")
struct PartTimeWorkTests {
    @Test("duplicate transitions do not create dirty events")
    func duplicateTransitionsAreIgnored() {
        let clock = TestClock(dates: [
            makeDate("2026-03-09T09:00:00Z"),
            makeDate("2026-03-09T09:05:00Z"),
            makeDate("2026-03-09T18:00:00Z"),
            makeDate("2026-03-09T18:05:00Z")
        ])
        let store = InMemoryPartTimeStore()
        let controller = PartTimeWorkController(store: store, clock: clock.next)

        controller.start(source: .menu)
        controller.start(source: .menu)
        controller.stop(source: .menu, reason: .manual)
        controller.stop(source: .menu, reason: .manual)

        #expect(controller.events.map(\.type) == [.start, .end])
        #expect(controller.currentSessionStart == nil)
    }

    @Test("clear all records is blocked while running")
    func clearAllIsBlockedWhileRunning() {
        let store = InMemoryPartTimeStore()
        let controller = PartTimeWorkController(
            store: store,
            clock: { makeDate("2026-03-09T09:00:00Z") }
        )

        controller.start(source: .menu)
        controller.clearAllEvents()

        #expect(controller.events.count == 1)
        #expect(controller.isRunning)
        #expect(controller.lastErrorMessage != nil)
    }

    @Test("summary separates current, today, week, and month durations")
    func summarizesDurations() {
        let calendar = testCalendar()
        let reporter = PartTimeWorkReporter(calendar: calendar)
        let events = [
            PartTimeWorkEvent(timestamp: makeDate("2026-03-01T23:00:00Z"), type: .start, source: .menu),
            PartTimeWorkEvent(timestamp: makeDate("2026-03-02T01:00:00Z"), type: .autoEnd, source: .lifecycle, note: "sleep"),
            PartTimeWorkEvent(timestamp: makeDate("2026-03-09T09:00:00Z"), type: .start, source: .menu),
            PartTimeWorkEvent(timestamp: makeDate("2026-03-09T11:00:00Z"), type: .end, source: .menu),
            PartTimeWorkEvent(timestamp: makeDate("2026-03-11T10:00:00Z"), type: .start, source: .menu)
        ]

        let summary = reporter.summary(
            events: events,
            now: makeDate("2026-03-11T11:30:00Z")
        )

        #expect(Int(summary.currentDuration) == Int(1.5 * 60 * 60))
        #expect(Int(summary.todayDuration) == Int(1.5 * 60 * 60))
        #expect(Int(summary.weekDuration) == Int(3.5 * 60 * 60))
        #expect(Int(summary.monthDuration) == Int(5.5 * 60 * 60))
        #expect(summary.weekBuckets[0].sessions.count == 1)
        #expect(summary.weekBuckets[2].sessions.first?.endReason.badgeTitle == "进行中")
    }

    @Test("JSONL store skips corrupted lines and creates backup")
    func storeSkipsCorruptedLines() throws {
        let tempDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: tempDirectory, withIntermediateDirectories: true)
        defer {
            try? FileManager.default.removeItem(at: tempDirectory)
        }

        let fileURL = tempDirectory.appendingPathComponent("part-time-events.jsonl")
        let validStart = #"{"timestamp":"2026-03-12T09:00:00Z","source":"menu","id":"0B2FCD0B-6819-4E67-A03B-E3DADB8A9E58","type":"start"}"#
        let invalidLine = #"{"timestamp":"broken""#
        let validEnd = #"{"timestamp":"2026-03-12T10:00:00Z","source":"menu","id":"E8FABB9D-0A1D-44A2-B494-D5572C2F4E9E","type":"end"}"#
        try ([validStart, invalidLine, validEnd].joined(separator: "\n") + "\n")
            .data(using: .utf8)?
            .write(to: fileURL)

        let store = JSONLinesPartTimeWorkEventStore(fileURL: fileURL)
        let result = try store.loadEvents()

        #expect(result.events.count == 2)
        #expect(result.warningMessage != nil)

        let backupFiles = try FileManager.default.contentsOfDirectory(at: tempDirectory, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent.contains("part-time-events.corrupted-") }
        #expect(!backupFiles.isEmpty)

        let rewrittenContents = try String(contentsOf: fileURL)
        #expect(!rewrittenContents.contains(invalidLine))
    }
}

private final class InMemoryPartTimeStore: PartTimeWorkEventStoring, @unchecked Sendable {
    private(set) var events: [PartTimeWorkEvent]

    init(events: [PartTimeWorkEvent] = []) {
        self.events = events
    }

    func loadEvents() throws -> PartTimeEventLoadResult {
        PartTimeEventLoadResult(events: events, warningMessage: nil)
    }

    func append(_ event: PartTimeWorkEvent) throws {
        events.append(event)
    }

    func replaceAll(with events: [PartTimeWorkEvent]) throws {
        self.events = events
    }
}

private final class TestClock {
    private let dates: [Date]
    private var index = 0

    init(dates: [Date]) {
        self.dates = dates
    }

    func next() -> Date {
        let safeIndex = min(index, dates.count - 1)
        defer {
            index += 1
        }
        return dates[safeIndex]
    }
}

private func testCalendar() -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0)!
    calendar.locale = Locale(identifier: "en_US_POSIX")
    calendar.firstWeekday = 2
    calendar.minimumDaysInFirstWeek = 4
    return calendar
}

private func makeDate(_ string: String) -> Date {
    ISO8601DateFormatter().date(from: string)!
}
