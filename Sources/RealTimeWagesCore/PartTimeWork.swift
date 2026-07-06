import Foundation

public enum PartTimeWorkEventType: String, Codable, Sendable {
    case start
    case end
    case autoEnd = "auto_end"
}

public enum PartTimeWorkEventSource: String, Codable, Sendable {
    case menu
    case lifecycle
}

public struct PartTimeWorkEvent: Codable, Equatable, Identifiable, Sendable {
    public var id: UUID
    public var timestamp: Date
    public var type: PartTimeWorkEventType
    public var source: PartTimeWorkEventSource
    public var note: String?

    public init(
        id: UUID = UUID(),
        timestamp: Date,
        type: PartTimeWorkEventType,
        source: PartTimeWorkEventSource,
        note: String? = nil
    ) {
        self.id = id
        self.timestamp = timestamp
        self.type = type
        self.source = source
        self.note = note
    }
}

public enum PartTimeStopReason: Equatable, Sendable {
    case manual
    case automatic(note: String)
}

public enum PartTimeSessionEndReason: Equatable, Sendable {
    case manual
    case automatic(note: String)
    case inProgress

    public var badgeTitle: String? {
        switch self {
        case .manual:
            return nil
        case .automatic:
            return "自动结束"
        case .inProgress:
            return "进行中"
        }
    }
}

public struct PartTimeWorkSession: Equatable, Identifiable, Sendable {
    public var id: UUID
    public var startAt: Date
    public var endAt: Date
    public var endReason: PartTimeSessionEndReason

    public init(id: UUID, startAt: Date, endAt: Date, endReason: PartTimeSessionEndReason) {
        self.id = id
        self.startAt = startAt
        self.endAt = endAt
        self.endReason = endReason
    }

    public var duration: TimeInterval {
        max(0, endAt.timeIntervalSince(startAt))
    }
}

public struct PartTimeDailyBucket: Equatable, Identifiable, Sendable {
    public var id: String { dateKey }
    public var date: Date
    public var dateKey: String
    public var totalDuration: TimeInterval
    public var sessions: [PartTimeWorkSession]

    public init(date: Date, dateKey: String, totalDuration: TimeInterval, sessions: [PartTimeWorkSession]) {
        self.date = date
        self.dateKey = dateKey
        self.totalDuration = totalDuration
        self.sessions = sessions
    }
}

public struct PartTimeWorkSummary: Equatable, Sendable {
    public var currentDuration: TimeInterval
    public var todayDuration: TimeInterval
    public var weekDuration: TimeInterval
    public var monthDuration: TimeInterval
    public var weekBuckets: [PartTimeDailyBucket]

    public init(
        currentDuration: TimeInterval,
        todayDuration: TimeInterval,
        weekDuration: TimeInterval,
        monthDuration: TimeInterval,
        weekBuckets: [PartTimeDailyBucket]
    ) {
        self.currentDuration = currentDuration
        self.todayDuration = todayDuration
        self.weekDuration = weekDuration
        self.monthDuration = monthDuration
        self.weekBuckets = weekBuckets
    }
}

public struct PartTimeEventLoadResult: Sendable {
    public var events: [PartTimeWorkEvent]
    public var warningMessage: String?

    public init(events: [PartTimeWorkEvent], warningMessage: String?) {
        self.events = events
        self.warningMessage = warningMessage
    }
}

public protocol PartTimeWorkEventStoring: Sendable {
    func loadEvents() throws -> PartTimeEventLoadResult
    func append(_ event: PartTimeWorkEvent) throws
    func replaceAll(with events: [PartTimeWorkEvent]) throws
}

public final class PartTimeWorkController {
    private let store: any PartTimeWorkEventStoring
    private let clock: () -> Date

    public private(set) var events: [PartTimeWorkEvent] = []
    public private(set) var currentSessionStart: Date?
    public private(set) var lastErrorMessage: String?

    public init(
        store: any PartTimeWorkEventStoring,
        clock: @escaping () -> Date = Date.init
    ) {
        self.store = store
        self.clock = clock
        loadEvents()
    }

    public var isRunning: Bool {
        currentSessionStart != nil
    }

    public var canUndoLastEvent: Bool {
        !events.isEmpty
    }

    public func start(source: PartTimeWorkEventSource) {
        guard currentSessionStart == nil else { return }
        append(PartTimeWorkEvent(timestamp: clock(), type: .start, source: source))
    }

    public func stop(source: PartTimeWorkEventSource, reason: PartTimeStopReason) {
        guard currentSessionStart != nil else { return }

        let event: PartTimeWorkEvent
        switch reason {
        case .manual:
            event = PartTimeWorkEvent(timestamp: clock(), type: .end, source: source)
        case .automatic(let note):
            event = PartTimeWorkEvent(timestamp: clock(), type: .autoEnd, source: source, note: note)
        }
        append(event)
    }

    public func toggle(source: PartTimeWorkEventSource) {
        if isRunning {
            stop(source: source, reason: .manual)
        } else {
            start(source: source)
        }
    }

    public func removeLastEvent() {
        guard !events.isEmpty else { return }

        do {
            events.removeLast()
            try store.replaceAll(with: events)
            refreshState()
            lastErrorMessage = nil
        } catch {
            lastErrorMessage = "撤销工时记录失败：\(error.localizedDescription)"
            loadEvents()
        }
    }

    public func clearAllEvents() {
        guard !isRunning else {
            lastErrorMessage = "计时中不能清空工时记录。"
            return
        }

        do {
            try store.replaceAll(with: [])
            events = []
            refreshState()
            lastErrorMessage = nil
        } catch {
            lastErrorMessage = "清空工时记录失败：\(error.localizedDescription)"
            loadEvents()
        }
    }

    public func clearError() {
        lastErrorMessage = nil
    }

    private func append(_ event: PartTimeWorkEvent) {
        do {
            try store.append(event)
            events.append(event)
            events.sort(by: PartTimeWorkEvent.sortAscending)
            refreshState()
            lastErrorMessage = nil
        } catch {
            lastErrorMessage = "写入工时记录失败：\(error.localizedDescription)"
        }
    }

    private func loadEvents() {
        do {
            let result = try store.loadEvents()
            events = result.events
            refreshState()
            lastErrorMessage = result.warningMessage
        } catch {
            events = []
            currentSessionStart = nil
            lastErrorMessage = "读取工时记录失败：\(error.localizedDescription)"
        }
    }

    private func refreshState() {
        var openStart: Date?

        for event in events.sorted(by: PartTimeWorkEvent.sortAscending) {
            switch event.type {
            case .start:
                if openStart == nil {
                    openStart = event.timestamp
                }
            case .end, .autoEnd:
                if openStart != nil {
                    openStart = nil
                }
            }
        }

        currentSessionStart = openStart
    }
}

public struct PartTimeWorkReporter: Sendable {
    public var calendar: Calendar

    public init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    public func summary(events: [PartTimeWorkEvent], now: Date = Date()) -> PartTimeWorkSummary {
        let todayStart = calendar.startOfDay(for: now)
        let weekStart = startOfWeek(containing: now)
        let monthStart = calendar.date(
            from: calendar.dateComponents([.year, .month], from: now)
        ) ?? todayStart
        let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? now
        let sessions = sessions(from: events, includeOpenSessionEndingAt: now)

        var currentDuration: TimeInterval = 0
        var todayDuration: TimeInterval = 0
        var weekDuration: TimeInterval = 0
        var monthDuration: TimeInterval = 0
        var buckets = (0..<7).map { offset -> PartTimeDailyBucketBuilder in
            let date = calendar.date(byAdding: .day, value: offset, to: weekStart) ?? weekStart
            return PartTimeDailyBucketBuilder(date: date, dateKey: dateKey(for: date))
        }

        for session in sessions {
            if session.endReason == .inProgress {
                currentDuration += session.duration
            }
            todayDuration += overlapDuration(session, from: todayStart, to: now)
            weekDuration += overlapDuration(session, from: weekStart, to: weekEnd)
            monthDuration += overlapDuration(session, from: monthStart, to: now)

            let clippedStart = max(session.startAt, weekStart)
            let clippedEnd = min(session.endAt, weekEnd)
            guard clippedStart < clippedEnd else { continue }

            var cursor = clippedStart
            while cursor < clippedEnd {
                let dayStart = calendar.startOfDay(for: cursor)
                let nextDayStart = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? clippedEnd
                let segmentEnd = min(clippedEnd, nextDayStart)
                let dayOffset = calendar.dateComponents([.day], from: weekStart, to: dayStart).day ?? -1

                if buckets.indices.contains(dayOffset) {
                    buckets[dayOffset].sessions.append(
                        PartTimeWorkSession(
                            id: session.id,
                            startAt: cursor,
                            endAt: segmentEnd,
                            endReason: session.endReason
                        )
                    )
                }

                cursor = segmentEnd
            }
        }

        return PartTimeWorkSummary(
            currentDuration: currentDuration,
            todayDuration: todayDuration,
            weekDuration: weekDuration,
            monthDuration: monthDuration,
            weekBuckets: buckets.map { bucket in
                let sessions = bucket.sessions.sorted { $0.startAt < $1.startAt }
                return PartTimeDailyBucket(
                    date: bucket.date,
                    dateKey: bucket.dateKey,
                    totalDuration: sessions.reduce(0) { $0 + $1.duration },
                    sessions: sessions
                )
            }
        )
    }

    public func sessions(
        from events: [PartTimeWorkEvent],
        includeOpenSessionEndingAt now: Date? = nil
    ) -> [PartTimeWorkSession] {
        var sessions: [PartTimeWorkSession] = []
        var openStartEvent: PartTimeWorkEvent?

        for event in events.sorted(by: PartTimeWorkEvent.sortAscending) {
            switch event.type {
            case .start:
                if openStartEvent == nil {
                    openStartEvent = event
                }
            case .end, .autoEnd:
                guard let startEvent = openStartEvent else { continue }
                sessions.append(
                    PartTimeWorkSession(
                        id: startEvent.id,
                        startAt: startEvent.timestamp,
                        endAt: event.timestamp,
                        endReason: endReason(for: event)
                    )
                )
                openStartEvent = nil
            }
        }

        if let openStartEvent, let now, now > openStartEvent.timestamp {
            sessions.append(
                PartTimeWorkSession(
                    id: openStartEvent.id,
                    startAt: openStartEvent.timestamp,
                    endAt: now,
                    endReason: .inProgress
                )
            )
        }

        return sessions
    }

    private func endReason(for event: PartTimeWorkEvent) -> PartTimeSessionEndReason {
        switch event.type {
        case .end:
            return .manual
        case .autoEnd:
            return .automatic(note: event.note ?? "自动结束")
        case .start:
            return .inProgress
        }
    }

    private func overlapDuration(_ session: PartTimeWorkSession, from start: Date, to end: Date) -> TimeInterval {
        let clippedStart = max(session.startAt, start)
        let clippedEnd = min(session.endAt, end)
        return max(0, clippedEnd.timeIntervalSince(clippedStart))
    }

    private func startOfWeek(containing date: Date) -> Date {
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        components.weekday = calendar.firstWeekday
        return calendar.date(from: components) ?? calendar.startOfDay(for: date)
    }

    private func dateKey(for date: Date) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", components.year ?? 0, components.month ?? 0, components.day ?? 0)
    }
}

private struct PartTimeDailyBucketBuilder {
    var date: Date
    var dateKey: String
    var sessions: [PartTimeWorkSession] = []
}

extension PartTimeWorkEvent {
    static func sortAscending(lhs: PartTimeWorkEvent, rhs: PartTimeWorkEvent) -> Bool {
        if lhs.timestamp == rhs.timestamp {
            return lhs.id.uuidString < rhs.id.uuidString
        }
        return lhs.timestamp < rhs.timestamp
    }
}
