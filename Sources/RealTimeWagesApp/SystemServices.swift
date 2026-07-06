import EventKit
import Foundation
import RealTimeWagesCore
import ServiceManagement

struct FrankfurterRateProvider: ExchangeRateProviding {
    func latestRates(baseCurrency: String, targetCurrencies: [String]) async throws -> ExchangeRateSnapshot {
        var components = URLComponents(string: "https://api.frankfurter.app/latest")!
        components.queryItems = [
            URLQueryItem(name: "from", value: baseCurrency.uppercased()),
            URLQueryItem(name: "to", value: targetCurrencies.map { $0.uppercased() }.joined(separator: ","))
        ]
        let (data, _) = try await URLSession.shared.data(from: components.url!)
        let response = try JSONDecoder().decode(FrankfurterResponse.self, from: data)
        let now = Date()
        return ExchangeRateSnapshot(
            baseCurrency: response.base,
            rates: response.rates,
            fetchedAt: now,
            provider: "Frankfurter",
            staleAfter: Calendar.current.date(byAdding: .day, value: 1, to: now) ?? now
        )
    }
}

private struct FrankfurterResponse: Decodable {
    var base: String
    var rates: [String: Decimal]
}

actor EventKitReminderService: ReminderCreating {
    private let eventStore = EKEventStore()

    func createReminder(_ request: ReminderRequest) async -> ReminderResult {
        do {
            let granted = try await requestAccess()
            guard granted else {
                return ReminderResult(request: request, success: false, message: "Reminders permission denied")
            }

            let reminder = EKReminder(eventStore: eventStore)
            reminder.title = request.title
            reminder.notes = request.notes
            reminder.calendar = eventStore.defaultCalendarForNewReminders()
            if let dueDate = request.dueDate {
                reminder.dueDateComponents = Calendar.current.dateComponents(
                    [.year, .month, .day, .hour, .minute],
                    from: dueDate
                )
            }
            try eventStore.save(reminder, commit: true)
            return ReminderResult(request: request, success: true, message: "Reminder created")
        } catch {
            return ReminderResult(request: request, success: false, message: error.localizedDescription)
        }
    }

    private func requestAccess() async throws -> Bool {
        if #available(macOS 14.0, *) {
            return try await eventStore.requestFullAccessToReminders()
        } else {
            return try await withCheckedThrowingContinuation { continuation in
                eventStore.requestAccess(to: .reminder) { granted, error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: granted)
                    }
                }
            }
        }
    }
}

enum LoginLaunchService {
    static func setEnabled(_ enabled: Bool) throws {
        if enabled {
            try SMAppService.mainApp.register()
        } else {
            try SMAppService.mainApp.unregister()
        }
    }
}
