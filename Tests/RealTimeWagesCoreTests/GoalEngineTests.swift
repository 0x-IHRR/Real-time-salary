import Foundation
import Testing
@testable import RealTimeWagesCore

@Suite("Goal engine")
struct GoalEngineTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    @Test("one-time goal triggers once when threshold is reached")
    func oneTimeGoalTriggersOnce() throws {
        let goal = Goal.defaultSavingGoal(now: Date(timeIntervalSince1970: 0)).enabledForTest()
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 7, day: 6, hour: 12)))
        let earnings = PeriodEarnings(daily: Decimal(600), weekly: 0, monthly: 0, cumulative: 0)
        let engine = GoalEngine(calendar: calendar)

        let first = engine.evaluate(goal: goal, earnings: earnings, at: date, existingTriggerIds: [])
        let second = engine.evaluate(goal: goal, earnings: earnings, at: date, existingTriggerIds: Set(first.map(\.triggerId)))

        #expect(first.count == 1)
        #expect(second.isEmpty)
    }

    @Test("repeating goal can merge multiple missed thresholds")
    func repeatingGoalMergesMissedThresholds() throws {
        var goal = Goal.defaultSavingGoal(now: Date(timeIntervalSince1970: 0)).enabledForTest()
        goal.isRepeating = true
        goal.backfillPolicy = .merged
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 7, day: 6, hour: 12)))
        let earnings = PeriodEarnings(daily: Decimal(1_600), weekly: 0, monthly: 0, cumulative: 0)

        let triggers = GoalEngine(calendar: calendar).evaluate(goal: goal, earnings: earnings, at: date, existingTriggerIds: [])

        #expect(triggers.count == 1)
        #expect(triggers[0].isBackfillSummary)
        #expect(triggers[0].representedTriggerCount == 3)
    }

    @Test("merged repeating goal does not retrigger after history records represented ids")
    func mergedRepeatingGoalDoesNotRetrigger() throws {
        var goal = Goal.defaultSavingGoal(now: Date(timeIntervalSince1970: 0)).enabledForTest()
        goal.isRepeating = true
        goal.backfillPolicy = .merged
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 7, day: 6, hour: 12)))
        let earnings = PeriodEarnings(daily: Decimal(1_600), weekly: 0, monthly: 0, cumulative: 0)
        let engine = GoalEngine(calendar: calendar)

        let first = engine.evaluate(goal: goal, earnings: earnings, at: date, existingTriggerIds: [])
        let history = AppHistory(goalTriggerRecords: first.map(GoalTriggerRecord.init))
        let second = engine.evaluate(goal: goal, earnings: earnings, at: date, existingTriggerIds: history.triggerIds)

        #expect(first.count == 1)
        #expect(second.isEmpty)
    }

    @Test("recent only backfill records latest represented id and does not retrigger it")
    func recentOnlyRecordsLatestRepresentedId() throws {
        var goal = Goal.defaultSavingGoal(now: Date(timeIntervalSince1970: 0)).enabledForTest()
        goal.isRepeating = true
        goal.backfillPolicy = .recentOnly
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 7, day: 6, hour: 12)))
        let earnings = PeriodEarnings(daily: Decimal(1_600), weekly: 0, monthly: 0, cumulative: 0)
        let engine = GoalEngine(calendar: calendar)

        let first = engine.evaluate(goal: goal, earnings: earnings, at: date, existingTriggerIds: [])
        let history = AppHistory(goalTriggerRecords: first.map(GoalTriggerRecord.init))
        let second = engine.evaluate(goal: goal, earnings: earnings, at: date, existingTriggerIds: history.triggerIds)

        #expect(first.count == 1)
        #expect(first[0].thresholdIndex == 3)
        #expect(second.isEmpty)
    }
}

private extension Goal {
    func enabledForTest() -> Goal {
        var copy = self
        copy.enabled = true
        return copy
    }
}
