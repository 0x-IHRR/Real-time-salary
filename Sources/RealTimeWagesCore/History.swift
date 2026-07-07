import Foundation

public struct AppHistory: Codable, Equatable, Sendable {
    public var goalTriggerRecords: [GoalTriggerRecord]
    public var reminderCreationRecords: [ReminderCreationRecord]
    public var dailySnapshots: [DailySnapshot]
    public var lastProcessedAt: Date?

    public init(
        goalTriggerRecords: [GoalTriggerRecord] = [],
        reminderCreationRecords: [ReminderCreationRecord] = [],
        dailySnapshots: [DailySnapshot] = [],
        lastProcessedAt: Date? = nil
    ) {
        self.goalTriggerRecords = goalTriggerRecords
        self.reminderCreationRecords = reminderCreationRecords
        self.dailySnapshots = dailySnapshots
        self.lastProcessedAt = lastProcessedAt
    }

    public var triggerIds: Set<String> {
        Set(goalTriggerRecords.flatMap { [$0.triggerId] + $0.representedTriggerIds })
    }

    public func dailySnapshot(on date: Date, calendar: Calendar = .current) -> DailySnapshot? {
        let key = DailySnapshot.dateKey(for: date, calendar: calendar)
        return dailySnapshots.first { $0.dateKey == key }
    }

    public mutating func upsertDailySnapshot(_ snapshot: DailySnapshot) {
        if let index = dailySnapshots.firstIndex(where: { $0.dateKey == snapshot.dateKey }) {
            dailySnapshots[index] = snapshot
        } else {
            dailySnapshots.append(snapshot)
        }
        dailySnapshots.sort { $0.dateKey < $1.dateKey }
    }
}

public struct GoalTriggerRecord: Codable, Equatable, Identifiable, Sendable {
    public var id: String { triggerId }
    public var triggerId: String
    public var representedTriggerIds: [String]
    public var goalId: UUID
    public var goalName: String
    public var triggeredAt: Date
    public var representedTriggerCount: Int

    public init(trigger: GoalTrigger) {
        self.triggerId = trigger.triggerId
        self.representedTriggerIds = trigger.representedTriggerIds
        self.goalId = trigger.goal.id
        self.goalName = trigger.goal.name
        self.triggeredAt = trigger.triggeredAt
        self.representedTriggerCount = trigger.representedTriggerCount
    }
}

public struct ReminderCreationRecord: Codable, Equatable, Identifiable, Sendable {
    public var id: UUID
    public var triggerId: String
    public var title: String
    public var createdAt: Date
    public var success: Bool
    public var message: String

    public init(
        id: UUID = UUID(),
        triggerId: String,
        title: String,
        createdAt: Date,
        success: Bool,
        message: String
    ) {
        self.id = id
        self.triggerId = triggerId
        self.title = title
        self.createdAt = createdAt
        self.success = success
        self.message = message
    }
}

public struct DailySnapshot: Codable, Equatable, Identifiable, Sendable {
    public var id: String { dateKey }
    public var dateKey: String
    public var earnedAmount: Decimal
    public var currency: String
    public var recordedAt: Date

    public init(dateKey: String, earnedAmount: Decimal, currency: String, recordedAt: Date) {
        self.dateKey = dateKey
        self.earnedAmount = earnedAmount
        self.currency = currency
        self.recordedAt = recordedAt
    }

    public init(date: Date, earnedAmount: Decimal, currency: String, recordedAt: Date, calendar: Calendar = .current) {
        self.init(
            dateKey: Self.dateKey(for: date, calendar: calendar),
            earnedAmount: earnedAmount,
            currency: currency,
            recordedAt: recordedAt
        )
    }

    public static func dateKey(for date: Date, calendar: Calendar = .current) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", components.year ?? 0, components.month ?? 0, components.day ?? 0)
    }
}
