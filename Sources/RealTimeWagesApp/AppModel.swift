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
    @Published var earningsDisplayPeriod: EarningsDisplayPeriod = .day
    @Published private(set) var partTimeRevision: Int = 0

    private var autosaveEnabled = false
    private let store: LocalStore
    private let reminderService: any ReminderCreating
    private let rateProvider: any ExchangeRateProviding
    private let partTimeController: PartTimeWorkController
    private let partTimeReporter: PartTimeWorkReporter
    private let formatter = WageFormatter()
    private let menuBarTitleFormatter = MenuBarTitleFormatter()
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
        recordCompletedDailySnapshots(upTo: Date())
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
        breakdown(at: Date(), period: earningsDisplayPeriod)
    }

    var currentEarningsPeriodTitle: String {
        strings.earningsPeriodTitle(earningsDisplayPeriod)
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
        let amount = breakdown(at: Date(), period: .day).earnedToday
        let currency = document.settings.currencySettings.displayCurrency
        let amountText = formatter.format(amount: amount, currencyCode: currency, fractionDigits: settings.decimalPlaces)
        return menuBarTitleFormatter.title(amountText: amountText, settings: settings)
    }

    var preciseSummary: String {
        let breakdown = currentBreakdown
        let currency = document.settings.currencySettings.displayCurrency
        let earned = formatter.format(amount: breakdown.earnedToday, currencyCode: currency, fractionDigits: 2)
        let hourly = formatter.format(amount: breakdown.perHour, currencyCode: currency, fractionDigits: 2)
        let period = strings.earningsDisplayPeriod(earningsDisplayPeriod)
        return language == .english ? "\(period): \(earned) · Hourly: \(hourly)" : "\(period)：\(earned) · 时薪：\(hourly)"
    }

    var formattedEarnedAmount: String {
        formatter.format(
            amount: currentBreakdown.earnedToday,
            currencyCode: document.settings.currencySettings.displayCurrency,
            fractionDigits: document.settings.displaySettings.decimalPlaces
        )
    }

    var formattedYesterdayEarnings: String {
        let currency = document.settings.currencySettings.displayCurrency
        let date = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: Date())) ?? Date()
        guard let amount = currentFullDayAmount(on: date, currencyCode: currency) else {
            return strings.yesterdayAmount("--")
        }
        let formatted = formatter.format(amount: amount, currencyCode: currency, fractionDigits: 2)
        return strings.yesterdayAmount(formatted)
    }

    var formattedTotalEarnings: String {
        let currency = document.settings.currencySettings.displayCurrency
        let amount = totalEarnedAmount(at: Date(), currencyCode: currency)
        let formatted = formatter.format(amount: amount, currencyCode: currency, fractionDigits: 2)
        return strings.totalAmount(formatted)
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
        guard let amount = periodEarnings(at: Date(), currencyCode: goal.currencyCode)?.amount(for: goal.period) else {
            return 0
        }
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
            currencyCode: goal.currencyCode,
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

    var firstGoalSummary: String {
        guard let goal = document.settings.goals.first else {
            return strings.noGoalConfigured
        }
        let amount = periodEarnings(at: Date(), currencyCode: goal.currencyCode)?.amount(for: goal.period)
        let earned = amount.map {
            formatter.format(amount: $0, currencyCode: goal.currencyCode, fractionDigits: 0)
        } ?? "--"
        let target = formatter.format(amount: goal.triggerAmount, currencyCode: goal.currencyCode, fractionDigits: 0)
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

    func recordCompletedDailySnapshots(upTo date: Date = Date()) {
        let todayStart = calendar.startOfDay(for: date)
        guard let latestCompletedDay = calendar.date(byAdding: .day, value: -1, to: todayStart) else {
            return
        }

        let startDay: Date
        if let latestSnapshotKey = document.history.dailySnapshots.map(\.dateKey).max(),
           let latestSnapshotDate = self.date(fromDateKey: latestSnapshotKey),
           let nextUnrecordedDay = calendar.date(byAdding: .day, value: 1, to: latestSnapshotDate) {
            startDay = nextUnrecordedDay
        } else {
            startDay = latestCompletedDay
        }

        guard startDay <= latestCompletedDay else { return }

        var history = document.history
        var cursor = startDay
        while cursor <= latestCompletedDay {
            let snapshot = DailySnapshot(
                date: cursor,
                earnedAmount: fullDayEarningAmount(on: cursor),
                currency: document.settings.currencySettings.salaryCurrency,
                recordedAt: date,
                calendar: calendar
            )
            history.upsertDailySnapshot(snapshot)

            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
        }

        guard history != document.history else { return }
        document.history = history
    }

    func refreshRates() {
        let settings = document.settings.currencySettings
        let salaryCurrency = settings.salaryCurrency.uppercased()
        let targetCurrencies = rateTargetCurrencies()
        guard !targetCurrencies.isEmpty else {
            lastNotice = strings.sameCurrency
            return
        }
        Task {
            do {
                let snapshot = try await rateProvider.latestRates(
                    baseCurrency: salaryCurrency,
                    targetCurrencies: targetCurrencies
                )
                document.exchangeRateSnapshot = snapshot
                save()
                lastNotice = strings.exchangeRateRefreshed
            } catch {
                lastError = language == .english ? "Exchange rate refresh failed: \(error.localizedDescription)" : "刷新汇率失败：\(error.localizedDescription)"
            }
        }
    }

    func setFirstGoalCurrency(_ currency: String) {
        guard !document.settings.goals.isEmpty else { return }
        let normalized = normalizedCurrency(currency)
        guard document.settings.goals[0].currencyCode != normalized else { return }
        document.settings.goals[0].currencyCode = normalized
        refreshRatesIfNeeded()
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
        let triggers = document.settings.goals.flatMap { goal -> [GoalTrigger] in
            guard let earnings = periodEarnings(at: date, currencyCode: goal.currencyCode) else { return [] }
            return engine.evaluate(
                goal: goal,
                earnings: earnings,
                at: date,
                existingTriggerIds: document.history.triggerIds
            )
        }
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

    private func periodEarnings(at date: Date = Date(), currencyCode: String) -> PeriodEarnings? {
        let targetCurrency = normalizedCurrency(currencyCode)
        guard let today = convertedBreakdown(at: date, to: targetCurrency)?.earnedToday else {
            return nil
        }
        let day = calendar.component(.day, from: date)
        let weekday = max(calendar.component(.weekday, from: date), 1)
        let dailyNumber = NSDecimalNumber(decimal: today)
        return PeriodEarnings(
            daily: today,
            weekly: dailyNumber.multiplying(by: NSDecimalNumber(value: weekday)).decimalValue,
            monthly: dailyNumber.multiplying(by: NSDecimalNumber(value: day)).decimalValue,
            cumulative: document.history.dailySnapshots.reduce(today) { partial, snapshot in
                partial + (convertAmount(snapshot.earnedAmount, from: snapshot.currency, to: targetCurrency) ?? 0)
            }
        )
    }

    private func breakdown(at date: Date, period: EarningsDisplayPeriod = .day) -> EarningsBreakdown {
        let daily = convertedBreakdown(at: date, to: document.settings.currencySettings.displayCurrency) ?? rawBreakdown(at: date)
        let currency = document.settings.currencySettings.displayCurrency
        guard let earned = periodEarnedAmount(at: date, period: period, currencyCode: currency) else {
            return daily
        }
        return EarningsBreakdown(
            earnedToday: earned,
            perSecond: daily.perSecond,
            perMinute: daily.perMinute,
            perHour: daily.perHour,
            currency: daily.currency
        )
    }

    private func rawBreakdown(at date: Date) -> EarningsBreakdown {
        let settings = document.settings
        var profile = settings.incomeProfile
        profile.salaryCurrency = settings.currencySettings.salaryCurrency
        return EarningsCalculator(calendar: calendar, workSchedule: settings.workSchedule)
            .calculate(profile: profile, at: date)
    }

    private func convertedBreakdown(at date: Date, to targetCurrency: String) -> EarningsBreakdown? {
        convert(rawBreakdown(at: date), to: targetCurrency)
    }

    private func convert(_ breakdown: EarningsBreakdown, to targetCurrency: String) -> EarningsBreakdown? {
        let settings = document.settings.currencySettings
        do {
            let converter = CurrencyConverter()
            let earned = try converter.convert(
                amount: breakdown.earnedToday,
                from: settings.salaryCurrency,
                to: targetCurrency,
                using: document.exchangeRateSnapshot
            )
            let perSecond = try converter.convert(
                amount: breakdown.perSecond,
                from: settings.salaryCurrency,
                to: targetCurrency,
                using: document.exchangeRateSnapshot
            )
            let perMinute = try converter.convert(
                amount: breakdown.perMinute,
                from: settings.salaryCurrency,
                to: targetCurrency,
                using: document.exchangeRateSnapshot
            )
            let perHour = try converter.convert(
                amount: breakdown.perHour,
                from: settings.salaryCurrency,
                to: targetCurrency,
                using: document.exchangeRateSnapshot
            )
            return EarningsBreakdown(
                earnedToday: earned,
                perSecond: perSecond,
                perMinute: perMinute,
                perHour: perHour,
                currency: targetCurrency
            )
        } catch {
            return nil
        }
    }

    private func convertAmount(_ amount: Decimal, from sourceCurrency: String, to targetCurrency: String) -> Decimal? {
        do {
            return try CurrencyConverter().convert(
                amount: amount,
                from: sourceCurrency,
                to: targetCurrency,
                using: document.exchangeRateSnapshot
            )
        } catch {
            return nil
        }
    }

    private func currentFullDayAmount(on date: Date, currencyCode: String) -> Decimal? {
        convertAmount(
            fullDayEarningAmount(on: date),
            from: document.settings.currencySettings.salaryCurrency,
            to: currencyCode
        )
    }

    private func totalEarnedAmount(at date: Date, currencyCode: String) -> Decimal {
        let snapshotsTotal = document.history.dailySnapshots.reduce(Decimal(0)) { partial, snapshot in
            guard
                let snapshotDate = self.date(fromDateKey: snapshot.dateKey),
                let amount = currentFullDayAmount(on: snapshotDate, currencyCode: currencyCode)
            else {
                return partial
            }
            return partial + amount
        }
        let today = convertedBreakdown(at: date, to: currencyCode)?.earnedToday ?? 0
        return snapshotsTotal + today
    }

    private func periodEarnedAmount(at date: Date, period: EarningsDisplayPeriod, currencyCode: String) -> Decimal? {
        let rawAmount = rawPeriodEarnedAmount(at: date, period: period)
        return convertAmount(
            rawAmount,
            from: document.settings.currencySettings.salaryCurrency,
            to: currencyCode
        )
    }

    private func rawPeriodEarnedAmount(at date: Date, period: EarningsDisplayPeriod) -> Decimal {
        let todayStart = calendar.startOfDay(for: date)
        guard let periodStart = dateInterval(for: period, containing: date)?.start else {
            return rawBreakdown(at: date).earnedToday
        }

        var total: Decimal = 0
        var cursor = periodStart
        while cursor < todayStart {
            total += fullDayEarningAmount(on: cursor)
            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
        }

        return total + rawBreakdown(at: date).earnedToday
    }

    private func dateInterval(for period: EarningsDisplayPeriod, containing date: Date) -> DateInterval? {
        switch period {
        case .day:
            calendar.dateInterval(of: .day, for: date)
        case .week:
            calendar.dateInterval(of: .weekOfYear, for: date)
        case .month:
            calendar.dateInterval(of: .month, for: date)
        case .year:
            calendar.dateInterval(of: .year, for: date)
        }
    }

    private func fullDayEarningAmount(on date: Date) -> Decimal {
        let settings = document.settings
        let profile = settings.incomeProfile
        switch profile.accrualMode {
        case .naturalCalendar:
            switch profile.period {
            case .monthly:
                return divide(profile.amount, by: calendar.range(of: .day, in: .month, for: date)?.count ?? 30)
            case .yearly:
                return divide(profile.amount, by: daysInYear(containing: date))
            }
        case .fixedAverage:
            switch profile.period {
            case .monthly:
                return divide(profile.amount, by: 30)
            case .yearly:
                return divide(profile.amount, by: 365)
            }
        case .workday:
            guard settings.workSchedule.totalWorkSeconds(on: date, calendar: calendar) > 0 else { return 0 }
            let workdays = settings.workSchedule.workdaysInPeriod(
                for: profile.period,
                containing: date,
                calendar: calendar
            )
            return divide(profile.amount, by: workdays)
        }
    }

    private func daysInYear(containing date: Date) -> Int {
        guard
            let year = calendar.dateInterval(of: .year, for: date),
            let days = calendar.dateComponents([.day], from: year.start, to: year.end).day
        else {
            return 365
        }
        return days
    }

    private func divide(_ amount: Decimal, by divisor: Int) -> Decimal {
        guard divisor > 0 else { return 0 }
        return NSDecimalNumber(decimal: amount)
            .dividing(by: NSDecimalNumber(value: divisor))
            .decimalValue
    }

    private func date(fromDateKey key: String) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }

    private func refreshRatesIfNeeded() {
        saveSilently()
        guard document.settings.currencySettings.autoRefreshRates else { return }
        refreshRates()
    }

    private func rateTargetCurrencies() -> [String] {
        let salaryCurrency = document.settings.currencySettings.salaryCurrency.uppercased()
        let candidates = [document.settings.currencySettings.displayCurrency]
            + document.settings.goals.map(\.currencyCode)
        return Array(
            Set(candidates.map(normalizedCurrency).filter { $0 != salaryCurrency })
        ).sorted()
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

enum EarningsDisplayPeriod: String, CaseIterable, Identifiable {
    case day
    case week
    case month
    case year

    var id: String { rawValue }
}
