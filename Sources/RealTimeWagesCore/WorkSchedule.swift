import Foundation

public struct ClockTime: Codable, Equatable, Sendable {
    public var hour: Int
    public var minute: Int

    public init(hour: Int, minute: Int = 0) {
        self.hour = hour
        self.minute = minute
    }
}

public struct WorkSchedule: Codable, Equatable, Sendable {
    public var weekdays: Set<Int>
    public var start: ClockTime
    public var end: ClockTime
    public var lunchBreakEnabled: Bool
    public var lunchStart: ClockTime
    public var lunchEnd: ClockTime

    public init(
        weekdays: Set<Int>,
        start: ClockTime,
        end: ClockTime,
        lunchBreakEnabled: Bool,
        lunchStart: ClockTime,
        lunchEnd: ClockTime
    ) {
        self.weekdays = weekdays
        self.start = start
        self.end = end
        self.lunchBreakEnabled = lunchBreakEnabled
        self.lunchStart = lunchStart
        self.lunchEnd = lunchEnd
    }

    public static let standardWeek = WorkSchedule(
        weekdays: [2, 3, 4, 5, 6],
        start: ClockTime(hour: 9),
        end: ClockTime(hour: 18),
        lunchBreakEnabled: true,
        lunchStart: ClockTime(hour: 12),
        lunchEnd: ClockTime(hour: 13)
    )

    public func totalWorkSeconds(on date: Date, calendar: Calendar) -> Double {
        guard isWorkday(date, calendar: calendar) else { return 0 }
        let base = secondsBetween(start, and: end)
        let lunch = lunchBreakEnabled ? secondsBetween(lunchStart, and: lunchEnd) : 0
        return max(base - lunch, 0)
    }

    public func elapsedWorkSeconds(until date: Date, calendar: Calendar) -> Double {
        guard isWorkday(date, calendar: calendar) else { return 0 }
        let current = secondsSinceStartOfDay(for: date, calendar: calendar)
        let workStart = secondsSinceStartOfDay(for: start)
        let workEnd = secondsSinceStartOfDay(for: end)
        let clamped = min(max(current, workStart), workEnd)
        var elapsed = max(clamped - workStart, 0)

        if lunchBreakEnabled {
            let lunchStartSeconds = secondsSinceStartOfDay(for: lunchStart)
            let lunchEndSeconds = secondsSinceStartOfDay(for: lunchEnd)
            let overlapStart = max(workStart, lunchStartSeconds)
            let overlapEnd = min(clamped, lunchEndSeconds)
            elapsed -= max(overlapEnd - overlapStart, 0)
        }

        return max(elapsed, 0)
    }

    public func workdaysInPeriod(for period: IncomePeriod, containing date: Date, calendar: Calendar) -> Int {
        let component: Calendar.Component = period == .monthly ? .month : .year
        guard let interval = calendar.dateInterval(of: component, for: date) else { return 0 }

        var count = 0
        var cursor = interval.start
        while cursor < interval.end {
            if isWorkday(cursor, calendar: calendar) {
                count += 1
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
        }
        return count
    }

    private func isWorkday(_ date: Date, calendar: Calendar) -> Bool {
        weekdays.contains(calendar.component(.weekday, from: date))
    }

    private func secondsBetween(_ start: ClockTime, and end: ClockTime) -> Double {
        max(secondsSinceStartOfDay(for: end) - secondsSinceStartOfDay(for: start), 0)
    }

    private func secondsSinceStartOfDay(for time: ClockTime) -> Double {
        Double((time.hour * 3600) + (time.minute * 60))
    }

    private func secondsSinceStartOfDay(for date: Date, calendar: Calendar) -> Double {
        let components = calendar.dateComponents([.hour, .minute, .second], from: date)
        return Double((components.hour ?? 0) * 3600 + (components.minute ?? 0) * 60 + (components.second ?? 0))
    }
}
