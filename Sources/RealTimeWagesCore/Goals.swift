import Foundation

public enum GoalKind: String, Codable, CaseIterable, Sendable {
    case saving
    case reward
    case achievement
}

public enum GoalPeriod: String, Codable, CaseIterable, Sendable {
    case daily
    case weekly
    case monthly
    case cumulative
}

public enum BackfillPolicy: String, Codable, CaseIterable, Sendable {
    case merged
    case complete
    case recentOnly
}

public enum ReminderTiming: String, Codable, CaseIterable, Sendable {
    case immediate
    case todayEvening
    case fixedTime
    case none
}

public enum EffectStyle: String, Codable, CaseIterable, Sendable {
    case restrained
    case celebration
    case ritual
    case minimal
}

public struct ReminderAction: Codable, Equatable, Sendable {
    public var enabled: Bool
    public var titleTemplate: String
    public var noteTemplate: String
    public var timing: ReminderTiming
    public var fixedHour: Int
    public var fixedMinute: Int

    public init(
        enabled: Bool = true,
        titleTemplate: String = "Save {saveAmount} to {destination}",
        noteTemplate: String = "Goal reached: earned {triggerAmount}.",
        timing: ReminderTiming = .todayEvening,
        fixedHour: Int = 20,
        fixedMinute: Int = 0
    ) {
        self.enabled = enabled
        self.titleTemplate = titleTemplate
        self.noteTemplate = noteTemplate
        self.timing = timing
        self.fixedHour = fixedHour
        self.fixedMinute = fixedMinute
    }
}

public struct Goal: Codable, Equatable, Identifiable, Sendable {
    public var id: UUID
    public var name: String
    public var kind: GoalKind
    public var triggerAmount: Decimal
    public var currencyCode: String
    public var saveAmount: Decimal
    public var destination: String
    public var period: GoalPeriod
    public var isRepeating: Bool
    public var backfillPolicy: BackfillPolicy
    public var reminderAction: ReminderAction
    public var effectStyle: EffectStyle
    public var enabled: Bool
    public var createdAt: Date

    public init(
        id: UUID = UUID(),
        name: String,
        kind: GoalKind,
        triggerAmount: Decimal,
        currencyCode: String = "CNY",
        saveAmount: Decimal,
        destination: String,
        period: GoalPeriod,
        isRepeating: Bool,
        backfillPolicy: BackfillPolicy,
        reminderAction: ReminderAction,
        effectStyle: EffectStyle,
        enabled: Bool,
        createdAt: Date
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.triggerAmount = triggerAmount
        self.currencyCode = Self.normalizedCurrencyCode(currencyCode)
        self.saveAmount = saveAmount
        self.destination = destination
        self.period = period
        self.isRepeating = isRepeating
        self.backfillPolicy = backfillPolicy
        self.reminderAction = reminderAction
        self.effectStyle = effectStyle
        self.enabled = enabled
        self.createdAt = createdAt
    }

    public static func defaultSavingGoal(now: Date = Date()) -> Goal {
        Goal(
            name: "Saving goal",
            kind: .saving,
            triggerAmount: Decimal(500),
            currencyCode: "CNY",
            saveAmount: Decimal(100),
            destination: "Savings",
            period: .daily,
            isRepeating: false,
            backfillPolicy: .merged,
            reminderAction: ReminderAction(),
            effectStyle: .restrained,
            enabled: false,
            createdAt: now
        )
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case kind
        case triggerAmount
        case currencyCode
        case saveAmount
        case destination
        case period
        case isRepeating
        case backfillPolicy
        case reminderAction
        case effectStyle
        case enabled
        case createdAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.kind = try container.decode(GoalKind.self, forKey: .kind)
        self.triggerAmount = try container.decode(Decimal.self, forKey: .triggerAmount)
        self.currencyCode = Self.normalizedCurrencyCode(
            try container.decodeIfPresent(String.self, forKey: .currencyCode) ?? ""
        )
        self.saveAmount = try container.decode(Decimal.self, forKey: .saveAmount)
        self.destination = try container.decode(String.self, forKey: .destination)
        self.period = try container.decode(GoalPeriod.self, forKey: .period)
        self.isRepeating = try container.decode(Bool.self, forKey: .isRepeating)
        self.backfillPolicy = try container.decode(BackfillPolicy.self, forKey: .backfillPolicy)
        self.reminderAction = try container.decode(ReminderAction.self, forKey: .reminderAction)
        self.effectStyle = try container.decode(EffectStyle.self, forKey: .effectStyle)
        self.enabled = try container.decode(Bool.self, forKey: .enabled)
        self.createdAt = try container.decode(Date.self, forKey: .createdAt)
    }

    private static func normalizedCurrencyCode(_ currencyCode: String) -> String {
        currencyCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    }
}

public struct PeriodEarnings: Equatable, Sendable {
    public var daily: Decimal
    public var weekly: Decimal
    public var monthly: Decimal
    public var cumulative: Decimal

    public init(daily: Decimal, weekly: Decimal, monthly: Decimal, cumulative: Decimal) {
        self.daily = daily
        self.weekly = weekly
        self.monthly = monthly
        self.cumulative = cumulative
    }

    public func amount(for period: GoalPeriod) -> Decimal {
        switch period {
        case .daily: daily
        case .weekly: weekly
        case .monthly: monthly
        case .cumulative: cumulative
        }
    }
}

public struct GoalTrigger: Equatable, Identifiable, Sendable {
    public var id: String { triggerId }
    public var triggerId: String
    public var representedTriggerIds: [String]
    public var goal: Goal
    public var thresholdIndex: Int
    public var triggeredAt: Date
    public var periodStart: Date?
    public var periodEnd: Date?
    public var isBackfillSummary: Bool
    public var representedTriggerCount: Int
}

public struct GoalEngine: Sendable {
    public var calendar: Calendar

    public init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    public func evaluate(
        goals: [Goal],
        earnings: PeriodEarnings,
        at date: Date,
        existingTriggerIds: Set<String>
    ) -> [GoalTrigger] {
        goals.flatMap { goal in
            evaluate(goal: goal, earnings: earnings, at: date, existingTriggerIds: existingTriggerIds)
        }
    }

    public func evaluate(
        goal: Goal,
        earnings: PeriodEarnings,
        at date: Date,
        existingTriggerIds: Set<String>
    ) -> [GoalTrigger] {
        guard goal.enabled, goal.triggerAmount > 0 else { return [] }
        let amount = earnings.amount(for: goal.period)
        let thresholdIndex = thresholdIndex(for: amount, triggerAmount: goal.triggerAmount)
        guard thresholdIndex > 0 else { return [] }

        let bounds = periodBounds(for: goal.period, at: date, createdAt: goal.createdAt)

        if goal.isRepeating {
            let highestRecordedIndex = highestExistingThresholdIndex(
                for: goal,
                periodStart: bounds?.start,
                thresholdIndex: thresholdIndex,
                existingTriggerIds: existingTriggerIds
            )
            guard highestRecordedIndex < thresholdIndex else { return [] }

            let candidates = ((highestRecordedIndex + 1)...thresholdIndex).map { index -> GoalTrigger in
                let id = triggerId(for: goal, periodStart: bounds?.start, thresholdIndex: index)
                return GoalTrigger(
                    triggerId: id,
                    representedTriggerIds: [id],
                    goal: goal,
                    thresholdIndex: index,
                    triggeredAt: date,
                    periodStart: bounds?.start,
                    periodEnd: bounds?.end,
                    isBackfillSummary: false,
                    representedTriggerCount: 1
                )
            }
            return applyBackfillPolicy(goal.backfillPolicy, to: candidates, at: date)
        } else {
            let id = triggerId(for: goal, periodStart: bounds?.start, thresholdIndex: 1)
            guard !existingTriggerIds.contains(id) else { return [] }
            return [
                GoalTrigger(
                    triggerId: id,
                    representedTriggerIds: [id],
                    goal: goal,
                    thresholdIndex: 1,
                    triggeredAt: date,
                    periodStart: bounds?.start,
                    periodEnd: bounds?.end,
                    isBackfillSummary: false,
                    representedTriggerCount: 1
                )
            ]
        }
    }

    private func thresholdIndex(for amount: Decimal, triggerAmount: Decimal) -> Int {
        let amountNumber = NSDecimalNumber(decimal: amount)
        let triggerNumber = NSDecimalNumber(decimal: triggerAmount)
        guard triggerNumber.doubleValue > 0 else { return 0 }
        return max(Int(floor(amountNumber.dividing(by: triggerNumber).doubleValue)), 0)
    }

    private func applyBackfillPolicy(_ policy: BackfillPolicy, to triggers: [GoalTrigger], at date: Date) -> [GoalTrigger] {
        guard triggers.count > 1 else { return triggers }
        switch policy {
        case .complete:
            return triggers
        case .recentOnly:
            return triggers.last.map { [$0] } ?? []
        case .merged:
            guard var latest = triggers.last else { return [] }
            latest.triggerId = triggers.map(\.triggerId).joined(separator: "+")
            latest.representedTriggerIds = triggers.flatMap(\.representedTriggerIds)
            latest.triggeredAt = date
            latest.isBackfillSummary = true
            latest.representedTriggerCount = triggers.count
            return [latest]
        }
    }

    private func highestExistingThresholdIndex(
        for goal: Goal,
        periodStart: Date?,
        thresholdIndex: Int,
        existingTriggerIds: Set<String>
    ) -> Int {
        guard thresholdIndex > 0 else { return 0 }
        return (1...thresholdIndex).reduce(0) { highest, index in
            let id = triggerId(for: goal, periodStart: periodStart, thresholdIndex: index)
            return existingTriggerIds.contains(id) ? index : highest
        }
    }

    private func triggerId(for goal: Goal, periodStart: Date?, thresholdIndex: Int) -> String {
        let periodKey: String
        if let periodStart {
            periodKey = ISO8601DateFormatter().string(from: periodStart)
        } else {
            periodKey = "cumulative"
        }
        return "\(goal.id.uuidString)|\(goal.period.rawValue)|\(periodKey)|\(thresholdIndex)"
    }

    private func periodBounds(for period: GoalPeriod, at date: Date, createdAt: Date) -> DateInterval? {
        switch period {
        case .daily:
            return calendar.dateInterval(of: .day, for: date)
        case .weekly:
            return calendar.dateInterval(of: .weekOfYear, for: date)
        case .monthly:
            return calendar.dateInterval(of: .month, for: date)
        case .cumulative:
            return DateInterval(start: createdAt, end: date)
        }
    }
}
