import AppKit
import Combine
import Foundation
import RealTimeWagesCore

@MainActor
final class AppModel: ObservableObject {
    @Published var document: AppDocument {
        didSet {
            guard autosaveEnabled else { return }
            saveSilently()
        }
    }
    @Published var lastError: String?
    @Published var lastNotice: String?
    @Published private(set) var partTimeRevision: Int = 0

    private var autosaveEnabled = false
    private let store: LocalStore
    private let reminderService: any ReminderCreating
    private let rateProvider: any ExchangeRateProviding
    private let partTimeController: PartTimeWorkController
    private let partTimeReporter: PartTimeWorkReporter
    private let formatter = WageFormatter()
    private var calendar: Calendar

    init(
        store: LocalStore,
        reminderService: any ReminderCreating,
        rateProvider: any ExchangeRateProviding,
        partTimeStore: (any PartTimeWorkEventStoring)? = nil,
        calendar: Calendar = .current
    ) {
        self.store = store
        self.reminderService = reminderService
        self.rateProvider = rateProvider
        self.calendar = calendar
        let eventStore = partTimeStore ?? JSONLinesPartTimeWorkEventStore(
            fileURL: store.fileURL.deletingLastPathComponent().appendingPathComponent("part-time-events.jsonl")
        )
        self.partTimeController = PartTimeWorkController(store: eventStore)
        self.partTimeReporter = PartTimeWorkReporter(calendar: calendar)
        do {
            self.document = try store.load()
        } catch {
            let fallbackLanguage = Self.loadFallbackLanguage(from: store.fileURL) ?? .english
            self.document = AppDocument(
                settings: AppSettings(
                    displaySettings: DisplaySettings(language: fallbackLanguage)
                )
            )
            self.lastError = AppStrings(language: fallbackLanguage).loadSettingsFailed(error.localizedDescription)
        }
        migrateLocalizedDefaults()
        self.autosaveEnabled = true
        saveSilently()
    }

    var language: AppLanguage {
        document.settings.displaySettings.language
    }

    var strings: AppStrings {
        AppStrings(language: language)
    }

    var supportedFiatCurrencies: [String] {
        ["CNY", "USD", "EUR", "JPY", "GBP", "HKD", "SGD", "AUD", "CAD", "CHF"]
    }

    var supportedRunningTints: [RunningTint] {
        RunningTint.allCases
    }

    func currencySymbol(for currency: String) -> String {
        WageFormatter.symbol(for: currency)
    }

    var currentBreakdown: EarningsBreakdown {
        breakdown(at: Date())
    }

    var isPartTimeTracking: Bool {
        _ = partTimeRevision
        return partTimeController.isRunning
    }

    var canUndoPartTimeEvent: Bool {
        _ = partTimeRevision
        return partTimeController.canUndoLastEvent
    }

    var canClearPartTimeRecords: Bool {
        _ = partTimeRevision
        return !partTimeController.isRunning && !partTimeController.events.isEmpty
    }

    var partTimeSummary: PartTimeWorkSummary {
        _ = partTimeRevision
        return partTimeReporter.summary(events: partTimeController.events, now: Date())
    }

    var partTimeErrorText: String? {
        _ = partTimeRevision
        return partTimeController.lastErrorMessage
    }

    var statusTitle: String {
        let settings = document.settings.displaySettings
        let amount = currentBreakdown.earnedToday
        let currency = document.settings.currencySettings.displayCurrency
        return formatter.format(amount: amount, currencyCode: currency, fractionDigits: settings.decimalPlaces)
    }

    var preciseSummary: String {
        let breakdown = currentBreakdown
        let currency = document.settings.currencySettings.displayCurrency
        let earned = formatter.format(amount: breakdown.earnedToday, currencyCode: currency, fractionDigits: 2)
        let hourly = formatter.format(amount: breakdown.perHour, currencyCode: currency, fractionDigits: 2)
        return language == .english ? "Today: \(earned) · Hourly: \(hourly)" : "今日：\(earned) · 时薪：\(hourly)"
    }

    var formattedEarnedAmount: String {
        formatter.format(
            amount: currentBreakdown.earnedToday,
            currencyCode: document.settings.currencySettings.displayCurrency,
            fractionDigits: document.settings.displaySettings.decimalPlaces
        )
    }

    var formattedHourlyRate: String {
        strings.hourlyRate(formatter.format(amount: currentBreakdown.perHour, currencyCode: document.settings.currencySettings.displayCurrency, fractionDigits: 2))
    }

    var formattedSecondRate: String {
        strings.secondRate(formatter.format(amount: currentBreakdown.perSecond, currencyCode: document.settings.currencySettings.displayCurrency, fractionDigits: 4))
    }

    var formattedPartTimeCurrentDuration: String {
        durationText(partTimeSummary.currentDuration, live: true)
    }

    var formattedPartTimeTodayDuration: String {
        durationText(partTimeSummary.todayDuration)
    }

    var formattedPartTimeWeekDuration: String {
        durationText(partTimeSummary.weekDuration)
    }

    var formattedPartTimeMonthDuration: String {
        durationText(partTimeSummary.monthDuration)
    }

    var formattedPartTimeWeekEarnings: String {
        formatPartTimeEarnings(duration: partTimeSummary.weekDuration)
    }

    var formattedPartTimeMonthEarnings: String {
        formatPartTimeEarnings(duration: partTimeSummary.monthDuration)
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
        guard let goal = document.settings.goals.first else { return strings.noGoal }
        let target = formatter.format(
            amount: goal.triggerAmount,
            currencyCode: document.settings.currencySettings.displayCurrency,
            fractionDigits: 0
        )
        return target
    }

    var reminderStateText: String {
        guard let goal = document.settings.goals.first else { return strings.off }
        guard goal.reminderAction.enabled else { return strings.off }
        switch goal.reminderAction.timing {
        case .immediate:
            return strings.now
        case .todayEvening:
            return "20:00"
        case .fixedTime:
            return String(format: "%02d:%02d", goal.reminderAction.fixedHour, goal.reminderAction.fixedMinute)
        case .none:
            return strings.list
        }
    }

    var reminderDetailText: String {
        guard let goal = document.settings.goals.first else { return strings.noGoal }
        return goal.reminderAction.enabled ? goal.destination : strings.reminderDisabled
    }

    var displayModeSymbolName: String {
        document.settings.incomeProfile.displayMode == .workTime ? "briefcase" : "clock"
    }

    var displayModeHelp: String {
        document.settings.incomeProfile.displayMode == .workTime ? strings.workTimeMode : strings.naturalTimeMode
    }

    var sparklineValues: [Double] {
        let base = NSDecimalNumber(decimal: currentBreakdown.earnedToday).doubleValue
        let seed = max(base, 1)
        return [0.18, 0.24, 0.21, 0.35, 0.42, 0.55, 0.68, 0.62, 0.78, 1.0].map { seed * $0 }
    }

    var firstGoalSummary: String {
        guard let goal = document.settings.goals.first else {
            return strings.noGoalConfigured
        }
        let earnings = periodEarnings()
        let amount = earnings.amount(for: goal.period)
        let currency = document.settings.currencySettings.displayCurrency
        let earned = formatter.format(amount: amount, currencyCode: currency, fractionDigits: 0)
        let target = formatter.format(amount: goal.triggerAmount, currencyCode: currency, fractionDigits: 0)
        return "\(goal.name): \(earned) / \(target)"
    }

    func save() {
        saveSilently()
        lastNotice = strings.settingsSaved
    }

    func setLanguage(_ language: AppLanguage) {
        let oldLanguage = document.settings.displaySettings.language
        guard oldLanguage != language else { return }
        document.settings.displaySettings.language = language
        migrateLocalizedDefaults(from: oldLanguage, to: language)
        save()
    }

    func saveSilently() {
        do {
            try store.save(document)
        } catch {
            lastError = language == .english ? "Failed to save settings: \(error.localizedDescription)" : "保存设置失败：\(error.localizedDescription)"
        }
    }

    func togglePartTimeTracking() {
        partTimeController.toggle(source: .menu)
        publishPartTimeChange()
    }

    func stopPartTimeTrackingForLifecycle(note: String) {
        partTimeController.stop(source: .lifecycle, reason: .automatic(note: note))
        publishPartTimeChange()
    }

    func undoLastPartTimeEvent() {
        partTimeController.removeLastEvent()
        publishPartTimeChange()
    }

    func clearPartTimeRecords() {
        partTimeController.clearAllEvents()
        publishPartTimeChange()
    }

    func clearPartTimeError() {
        partTimeController.clearError()
        publishPartTimeChange()
    }

    func refreshPartTimeDisplayIfNeeded() {
        guard partTimeController.isRunning else { return }
        partTimeRevision += 1
    }

    func refreshRates() {
        let settings = document.settings.currencySettings
        guard settings.salaryCurrency.uppercased() != settings.displayCurrency.uppercased() else {
            lastNotice = strings.sameCurrency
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
                lastNotice = strings.exchangeRateRefreshed
            } catch {
                lastError = language == .english ? "Exchange rate refresh failed: \(error.localizedDescription)" : "刷新汇率失败：\(error.localizedDescription)"
            }
        }
    }

    func setSalaryCurrency(_ currency: String) {
        let normalized = normalizedCurrency(currency)
        guard document.settings.currencySettings.salaryCurrency != normalized else { return }
        document.settings.currencySettings.salaryCurrency = normalized
        document.settings.incomeProfile.salaryCurrency = normalized
        refreshRatesIfNeeded()
    }

    func setDisplayCurrency(_ currency: String) {
        let normalized = normalizedCurrency(currency)
        guard document.settings.currencySettings.displayCurrency != normalized else { return }
        document.settings.currencySettings.displayCurrency = normalized
        refreshRatesIfNeeded()
    }

    func setPartTimeRateCurrency(_ currency: String) {
        let normalized = normalizedCurrency(currency)
        guard document.settings.partTimeSettings.rateCurrency != normalized else { return }
        document.settings.partTimeSettings.rateCurrency = normalized
        saveSilently()
    }

    func applyLoginLaunchPreference() {
        do {
            try LoginLaunchService.setEnabled(document.settings.loginLaunchPreferred)
            save()
            lastNotice = document.settings.loginLaunchPreferred ? strings.loginLaunchEnabled : strings.loginLaunchDisabled
        } catch {
            lastError = language == .english ? "Login launch update failed: \(error.localizedDescription)" : "更新登录启动失败：\(error.localizedDescription)"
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
                    message: result.success ? strings.reminderCreated : strings.reminderFailed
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

    private func refreshRatesIfNeeded() {
        saveSilently()
        guard document.settings.currencySettings.autoRefreshRates else { return }
        refreshRates()
    }

    private func normalizedCurrency(_ currency: String) -> String {
        let uppercased = currency.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        return supportedFiatCurrencies.contains(uppercased) ? uppercased : "CNY"
    }

    private func publishPartTimeChange() {
        partTimeRevision += 1
        if let message = partTimeController.lastErrorMessage {
            lastError = message
        }
    }

    private func durationText(_ duration: TimeInterval, live: Bool = false) -> String {
        let totalSeconds = max(0, Int(duration.rounded(.down)))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60

        if live && hours == 0 && minutes == 0 {
            return language == .english ? "\(seconds)s" : "\(seconds)秒"
        }

        if live {
            return language == .english
                ? String(format: "%dh %dm %02ds", hours, minutes, seconds)
                : String(format: "%d小时%d分%02d秒", hours, minutes, seconds)
        }

        return language == .english
            ? String(format: "%dh %dm", hours, minutes)
            : String(format: "%d小时%d分钟", hours, minutes)
    }

    private func formatPartTimeEarnings(duration: TimeInterval) -> String {
        let settings = document.settings.partTimeSettings
        guard settings.hourlyRate > 0 else {
            return formatter.format(amount: 0, currencyCode: settings.rateCurrency, fractionDigits: 2)
        }

        let hours = Decimal(duration / 3600)
        let amount = settings.hourlyRate * hours
        return formatter.format(amount: amount, currencyCode: settings.rateCurrency, fractionDigits: 2)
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

    private func migrateLocalizedDefaults() {
        let target = document.settings.displaySettings.language
        document.settings.displaySettings.labelText = localizedDefault(
            current: document.settings.displaySettings.labelText,
            english: "Today earned",
            chinese: "今日已赚",
            target: target
        )
        if !document.settings.goals.isEmpty {
            migrateGoalDefaults(at: 0, target: target)
        }
    }

    private func migrateLocalizedDefaults(from oldLanguage: AppLanguage, to newLanguage: AppLanguage) {
        document.settings.displaySettings.labelText = localizedDefault(
            current: document.settings.displaySettings.labelText,
            english: "Today earned",
            chinese: "今日已赚",
            target: newLanguage
        )
        if !document.settings.goals.isEmpty {
            migrateGoalDefaults(at: 0, target: newLanguage)
        }
    }

    private func migrateGoalDefaults(at index: Int, target: AppLanguage) {
        document.settings.goals[index].name = localizedDefault(
            current: document.settings.goals[index].name,
            english: "Saving goal",
            chinese: "存钱目标",
            target: target
        )
        document.settings.goals[index].destination = localizedDefault(
            current: document.settings.goals[index].destination,
            english: "Savings",
            chinese: "储蓄账户",
            target: target
        )
        document.settings.goals[index].reminderAction.titleTemplate = localizedDefault(
            current: document.settings.goals[index].reminderAction.titleTemplate,
            english: "Save {saveAmount} to {destination}",
            chinese: "存 {saveAmount} 到 {destination}",
            target: target
        )
        document.settings.goals[index].reminderAction.noteTemplate = localizedDefault(
            current: document.settings.goals[index].reminderAction.noteTemplate,
            english: "Goal reached: earned {triggerAmount}.",
            chinese: "目标已达成：已赚到 {triggerAmount}。",
            target: target
        )
    }

    private func localizedDefault(current: String, english: String, chinese: String, target: AppLanguage) -> String {
        guard current == english || current == chinese else { return current }
        return target == .english ? english : chinese
    }

    private static func loadFallbackLanguage(from fileURL: URL) -> AppLanguage? {
        struct PartialDocument: Decodable {
            var settings: PartialSettings?
        }

        struct PartialSettings: Decodable {
            var displaySettings: PartialDisplaySettings?
        }

        struct PartialDisplaySettings: Decodable {
            var language: AppLanguage?
        }

        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode(PartialDocument.self, from: data).settings?.displaySettings?.language
    }
}
