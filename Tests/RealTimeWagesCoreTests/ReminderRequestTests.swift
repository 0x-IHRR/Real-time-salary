import Foundation
import Testing
@testable import RealTimeWagesCore

@Suite("Reminder request builder")
struct ReminderRequestTests {
    @Test("renders user-authored reminder templates")
    func rendersTemplates() throws {
        var goal = Goal.defaultSavingGoal(now: Date(timeIntervalSince1970: 0))
        goal.enabled = true
        goal.destination = "旅行基金"
        goal.saveAmount = Decimal(100)
        goal.triggerAmount = Decimal(500)
        goal.reminderAction.titleTemplate = "存 {saveAmount} 到 {destination}"
        goal.reminderAction.noteTemplate = "已赚到 {triggerAmount}"
        let trigger = GoalTrigger(
            triggerId: "trigger-1",
            representedTriggerIds: ["trigger-1"],
            goal: goal,
            thresholdIndex: 1,
            triggeredAt: Date(timeIntervalSince1970: 0),
            periodStart: nil,
            periodEnd: nil,
            isBackfillSummary: false,
            representedTriggerCount: 1
        )

        let request = try #require(ReminderRequestBuilder().makeRequest(for: trigger, at: Date(timeIntervalSince1970: 0)))

        #expect(request.title == "存 100 到 旅行基金")
        #expect(request.notes == "已赚到 500")
    }

    @Test("disabled reminder action creates no request")
    func disabledReminderCreatesNoRequest() throws {
        var goal = Goal.defaultSavingGoal(now: Date(timeIntervalSince1970: 0))
        goal.reminderAction.enabled = false
        let trigger = GoalTrigger(
            triggerId: "trigger-2",
            representedTriggerIds: ["trigger-2"],
            goal: goal,
            thresholdIndex: 1,
            triggeredAt: Date(timeIntervalSince1970: 0),
            periodStart: nil,
            periodEnd: nil,
            isBackfillSummary: false,
            representedTriggerCount: 1
        )

        let request = ReminderRequestBuilder().makeRequest(for: trigger, at: Date(timeIntervalSince1970: 0))

        #expect(request == nil)
    }
}
