import Foundation

public struct ReminderRequest: Equatable, Sendable {
    public var triggerId: String
    public var title: String
    public var notes: String
    public var dueDate: Date?

    public init(triggerId: String, title: String, notes: String, dueDate: Date?) {
        self.triggerId = triggerId
        self.title = title
        self.notes = notes
        self.dueDate = dueDate
    }
}

public struct ReminderResult: Equatable, Sendable {
    public var request: ReminderRequest
    public var success: Bool
    public var message: String

    public init(request: ReminderRequest, success: Bool, message: String) {
        self.request = request
        self.success = success
        self.message = message
    }
}

public protocol ReminderCreating: Sendable {
    func createReminder(_ request: ReminderRequest) async -> ReminderResult
}

public struct ReminderRequestBuilder: Sendable {
    public var calendar: Calendar

    public init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    public func makeRequest(for trigger: GoalTrigger, at date: Date) -> ReminderRequest? {
        let action = trigger.goal.reminderAction
        guard action.enabled else { return nil }

        let title = render(action.titleTemplate, goal: trigger.goal)
        let notes = render(action.noteTemplate, goal: trigger.goal)
        let dueDate = dueDate(for: action, at: date)
        return ReminderRequest(triggerId: trigger.triggerId, title: title, notes: notes, dueDate: dueDate)
    }

    private func render(_ template: String, goal: Goal) -> String {
        template
            .replacingOccurrences(of: "{triggerAmount}", with: "\(goal.triggerAmount)")
            .replacingOccurrences(of: "{saveAmount}", with: "\(goal.saveAmount)")
            .replacingOccurrences(of: "{destination}", with: goal.destination)
            .replacingOccurrences(of: "{goalName}", with: goal.name)
    }

    private func dueDate(for action: ReminderAction, at date: Date) -> Date? {
        switch action.timing {
        case .none:
            return nil
        case .immediate:
            return date
        case .todayEvening:
            return calendar.date(bySettingHour: 20, minute: 0, second: 0, of: date) ?? date
        case .fixedTime:
            return calendar.date(bySettingHour: action.fixedHour, minute: action.fixedMinute, second: 0, of: date) ?? date
        }
    }
}
