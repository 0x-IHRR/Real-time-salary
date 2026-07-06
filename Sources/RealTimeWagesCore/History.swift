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
}
