import AppKit
import Combine
import Foundation
import RealTimeWagesCore

@MainActor
final class AppModel: ObservableObject {
    @Published var document: AppDocument
    @Published var lastError: String?
    @Published var lastNotice: String?

    private let store: LocalStore
    private let reminderService: any ReminderCreating
    private let rateProvider: any ExchangeRateProviding
    private let formatter = WageFormatter()
    private var calendar: Calendar

    init(
        store: LocalStore,
        reminderService: any ReminderCreating,
        rateProvider: any ExchangeRateProviding,
        calendar: Calendar = .current
    ) {
        self.store = store
        self.reminderService = reminderService
        self.rateProvider = rateProvider
        self.calendar = calendar
        do {
            self.document = try store.load()
        } catch {
            self.document = AppDocument()
            self.lastError = "Failed to load settings: \(error.localizedDescription)"
        }
    }

    var currentBreakdown: EarningsBreakdown {
        breakdown(at: Date())
    }

    var statusTitle: String {
        let settings = document.settings.displaySettings
        let amount = currentBreakdown.earnedToday
        let currency = document.settings.currencySettings.displayCurrency
        let value = formatter.format(amount: amount, currencyCode: currency, fractionDigits: settings.decimalPlaces)
        guard settings.showLabel, !settings.compactMode else { return value }
        return "\(settings.labelText) \(value)"
    }

    var preciseSummary: String {
        let breakdown = currentBreakdown
        let currency = document.settings.currencySettings.displayCurrency
        let earned = formatter.format(amount: breakdown.earnedToday, currencyCode: currency, fractionDigits: 2)
        let hourly = formatter.format(amount: breakdown.perHour, currencyCode: currency, fractionDigits: 2)
        return "Today: \(earned) · Hourly: \(hourly)"
    }

    var formattedEarnedAmount: String {
        formatter.format(
            amount: currentBreakdown.earnedToday,
            currencyCode: document.settings.currencySettings.displayCurrency,
            fractionDigits: document.settings.displaySettings.decimalPlaces
        )
    }

    var formattedHourlyRate: String {
        "\(formatter.format(amount: currentBreakdown.perHour, currencyCode: document.settings.currencySettings.displayCurrency, fractionDigits: 2))/h"
    }

    var formattedSecondRate: String {
        "\(formatter.format(amount: currentBreakdown.perSecond, currencyCode: document.settings.currencySettings.displayCurrency, fractionDigits: 4))/s"
    }

    var firstGoalProgress: Double {
        guard let goal = document.settings.goals.first, goal.triggerAmount > 0 else { return 0 }
        let amount = periodEarnings().amount(for: goal.period)
        let ratio = NSDecimalNumber(decimal: amount)
            .dividing(by: NSDecimalNumber(decimal: goal.triggerAmount))
            .doubleValue
        return min(max(ratio, 0), 1)
    }

    var firstGoalProgressText: String {
        "\(Int((firstGoalProgress * 100).rounded()))%"
    }

    var firstGoalTargetText: String {
        guard let goal = document.settings.goals.first else { return "No goal" }
        let target = formatter.format(
            amount: goal.triggerAmount,
            currencyCode: document.settings.currencySettings.displayCurrency,
            fractionDigits: 0
        )
        return target
    }

    var reminderStateText: String {
        guard let goal = document.settings.goals.first else { return "Off" }
        guard goal.reminderAction.enabled else { return "Off" }
        switch goal.reminderAction.timing {
        case .immediate:
            return "Now"
        case .todayEvening:
            return "20:00"
        case .fixedTime:
            return String(format: "%02d:%02d", goal.reminderAction.fixedHour, goal.reminderAction.fixedMinute)
        case .none:
            return "List"
        }
    }

    var reminderDetailText: String {
        guard let goal = document.settings.goals.first else { return "No goal" }
        return goal.reminderAction.enabled ? goal.destination : "Reminder disabled"
    }

    var displayModeSymbolName: String {
        document.settings.incomeProfile.displayMode == .workTime ? "briefcase" : "clock"
    }

    var displayModeHelp: String {
        document.settings.incomeProfile.displayMode == .workTime ? "Work time mode" : "Natural time mode"
    }

    var sparklineValues: [Double] {
        let base = NSDecimalNumber(decimal: currentBreakdown.earnedToday).doubleValue
        let seed = max(base, 1)
        return [0.18, 0.24, 0.21, 0.35, 0.42, 0.55, 0.68, 0.62, 0.78, 1.0].map { seed * $0 }
    }

    var firstGoalSummary: String {
        guard let goal = document.settings.goals.first else {
            return "No goal configured"
        }
        let earnings = periodEarnings()
        let amount = earnings.amount(for: goal.period)
        let currency = document.settings.currencySettings.displayCurrency
        let earned = formatter.format(amount: amount, currencyCode: currency, fractionDigits: 0)
        let target = formatter.format(amount: goal.triggerAmount, currencyCode: currency, fractionDigits: 0)
        return "\(goal.name): \(earned) / \(target)"
    }

    func save() {
        do {
            try store.save(document)
            lastNotice = "Settings saved"
        } catch {
            lastError = "Failed to save settings: \(error.localizedDescription)"
        }
    }

    func refreshRates() {
        let settings = document.settings.currencySettings
        guard settings.salaryCurrency.uppercased() != settings.displayCurrency.uppercased() else {
            lastNotice = "Same currency; no exchange rate needed"
            return
        }
        Task {
            do {
                let snapshot = try await rateProvider.latestRates(
                    baseCurrency: settings.salaryCurrency,
                    targetCurrencies: [settings.displayCurrency]
                )
                document.exchangeRateSnapshot = snapshot
                save()
                lastNotice = "Exchange rate refreshed"
            } catch {
                lastError = "Exchange rate refresh failed: \(error.localizedDescription)"
            }
        }
    }

    func applyLoginLaunchPreference() {
        do {
            try LoginLaunchService.setEnabled(document.settings.loginLaunchPreferred)
            save()
            lastNotice = document.settings.loginLaunchPreferred ? "Login launch enabled" : "Login launch disabled"
        } catch {
            lastError = "Login launch update failed: \(error.localizedDescription)"
        }
    }

    func evaluateGoalsNow(showEffect: @escaping (EffectStyle, String) -> Void) {
        processGoals(at: Date(), showEffect: showEffect)
    }

    func evaluateStartupBackfill(showEffect: @escaping (EffectStyle, String) -> Void) {
        let now = Date()
        guard let lastProcessedAt = document.history.lastProcessedAt else {
            processGoals(at: now, showEffect: showEffect)
            return
        }

        for date in backfillEvaluationDates(from: lastProcessedAt, to: now) {
            processGoals(at: date, showEffect: showEffect)
        }
    }

    private func processGoals(at date: Date, showEffect: @escaping (EffectStyle, String) -> Void) {
        let engine = GoalEngine(calendar: calendar)
        let triggers = engine.evaluate(
            goals: document.settings.goals,
            earnings: periodEarnings(at: date),
            at: date,
            existingTriggerIds: document.history.triggerIds
        )
        guard !triggers.isEmpty else { return }

        for trigger in triggers {
            document.history.goalTriggerRecords.append(GoalTriggerRecord(trigger: trigger))
            if !document.settings.quietMode {
                showEffect(trigger.goal.effectStyle, trigger.goal.name)
            }
            createReminderIfNeeded(for: trigger, at: date)
        }
        document.history.lastProcessedAt = date
        save()
    }

    private func createReminderIfNeeded(for trigger: GoalTrigger, at date: Date) {
        guard let request = ReminderRequestBuilder(calendar: calendar).makeRequest(for: trigger, at: date) else {
            return
        }
        Task {
            let result = await reminderService.createReminder(request)
            document.history.reminderCreationRecords.append(
                ReminderCreationRecord(
                    triggerId: request.triggerId,
                    title: request.title,
                    createdAt: Date(),
                    success: result.success,
                    message: result.message
                )
            )
            save()
        }
    }

    private func periodEarnings(at date: Date = Date()) -> PeriodEarnings {
        let today = breakdown(at: date).earnedToday
        let day = calendar.component(.day, from: date)
        let weekday = max(calendar.component(.weekday, from: date), 1)
        let dailyNumber = NSDecimalNumber(decimal: today)
        return PeriodEarnings(
            daily: today,
            weekly: dailyNumber.multiplying(by: NSDecimalNumber(value: weekday)).decimalValue,
            monthly: dailyNumber.multiplying(by: NSDecimalNumber(value: day)).decimalValue,
            cumulative: document.history.dailySnapshots.reduce(today) { partial, snapshot in
                partial + snapshot.earnedAmount
            }
        )
    }

    private func breakdown(at date: Date) -> EarningsBreakdown {
        let settings = document.settings
        var profile = settings.incomeProfile
        profile.salaryCurrency = settings.currencySettings.salaryCurrency
        let raw = EarningsCalculator(calendar: calendar, workSchedule: settings.workSchedule)
            .calculate(profile: profile, at: date)
        return convert(raw)
    }

    private func convert(_ breakdown: EarningsBreakdown) -> EarningsBreakdown {
        let settings = document.settings.currencySettings
        do {
            let converter = CurrencyConverter()
            let earned = try converter.convert(
                amount: breakdown.earnedToday,
                from: settings.salaryCurrency,
                to: settings.displayCurrency,
                using: document.exchangeRateSnapshot
            )
            let perSecond = try converter.convert(
                amount: breakdown.perSecond,
                from: settings.salaryCurrency,
                to: settings.displayCurrency,
                using: document.exchangeRateSnapshot
            )
            let perMinute = try converter.convert(
                amount: breakdown.perMinute,
                from: settings.salaryCurrency,
                to: settings.displayCurrency,
                using: document.exchangeRateSnapshot
            )
            let perHour = try converter.convert(
                amount: breakdown.perHour,
                from: settings.salaryCurrency,
                to: settings.displayCurrency,
                using: document.exchangeRateSnapshot
            )
            return EarningsBreakdown(
                earnedToday: earned,
                perSecond: perSecond,
                perMinute: perMinute,
                perHour: perHour,
                currency: settings.displayCurrency
            )
        } catch {
            return breakdown
        }
    }

    private func backfillEvaluationDates(from start: Date, to end: Date) -> [Date] {
        guard start < end else { return [end] }
        var dates: [Date] = []
        var cursor = start

        while let nextDay = calendar.nextDate(
            after: cursor,
            matching: DateComponents(hour: 23, minute: 59, second: 59),
            matchingPolicy: .nextTime
        ), nextDay < end {
            dates.append(nextDay)
            guard let advanced = calendar.date(byAdding: .second, value: 1, to: nextDay) else { break }
            cursor = advanced
        }

        dates.append(end)
        return dates
    }
}
