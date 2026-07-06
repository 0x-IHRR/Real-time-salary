import Foundation

public enum AppLanguage: String, Codable, CaseIterable, Sendable {
    case english
    case simplifiedChinese
}

public struct AppSettings: Codable, Equatable, Sendable {
    public var incomeProfile: IncomeProfile
    public var displaySettings: DisplaySettings
    public var workSchedule: WorkSchedule
    public var currencySettings: CurrencySettings
    public var partTimeSettings: PartTimeSettings
    public var goals: [Goal]
    public var loginLaunchPreferred: Bool
    public var quietMode: Bool

    public init(
        incomeProfile: IncomeProfile = IncomeProfile(amount: Decimal(30_000), period: .monthly),
        displaySettings: DisplaySettings = DisplaySettings(),
        workSchedule: WorkSchedule = .standardWeek,
        currencySettings: CurrencySettings = CurrencySettings(),
        partTimeSettings: PartTimeSettings = PartTimeSettings(),
        goals: [Goal] = [Goal.defaultSavingGoal()],
        loginLaunchPreferred: Bool = false,
        quietMode: Bool = false
    ) {
        self.incomeProfile = incomeProfile
        self.displaySettings = displaySettings
        self.workSchedule = workSchedule
        self.currencySettings = currencySettings
        self.partTimeSettings = partTimeSettings
        self.goals = goals
        self.loginLaunchPreferred = loginLaunchPreferred
        self.quietMode = quietMode
    }

    private enum CodingKeys: String, CodingKey {
        case incomeProfile
        case displaySettings
        case workSchedule
        case currencySettings
        case partTimeSettings
        case goals
        case loginLaunchPreferred
        case quietMode
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.incomeProfile = try container.decodeIfPresent(IncomeProfile.self, forKey: .incomeProfile) ?? IncomeProfile(amount: Decimal(30_000), period: .monthly)
        self.displaySettings = try container.decodeIfPresent(DisplaySettings.self, forKey: .displaySettings) ?? DisplaySettings()
        self.workSchedule = try container.decodeIfPresent(WorkSchedule.self, forKey: .workSchedule) ?? .standardWeek
        self.currencySettings = try container.decodeIfPresent(CurrencySettings.self, forKey: .currencySettings) ?? CurrencySettings()
        self.partTimeSettings = try container.decodeIfPresent(PartTimeSettings.self, forKey: .partTimeSettings) ?? PartTimeSettings()
        let decodedGoals = try container.decodeIfPresent([Goal].self, forKey: .goals) ?? [Goal.defaultSavingGoal()]
        let fallbackGoalCurrency = self.currencySettings.displayCurrency.uppercased()
        self.goals = decodedGoals.map { goal in
            var migrated = goal
            if migrated.currencyCode.isEmpty {
                migrated.currencyCode = fallbackGoalCurrency
            }
            return migrated
        }
        self.loginLaunchPreferred = try container.decodeIfPresent(Bool.self, forKey: .loginLaunchPreferred) ?? false
        self.quietMode = try container.decodeIfPresent(Bool.self, forKey: .quietMode) ?? false
    }
}

public struct DisplaySettings: Codable, Equatable, Sendable {
    public var language: AppLanguage
    public var showLabel: Bool
    public var labelText: String
    public var decimalPlaces: Int
    public var refreshInterval: TimeInterval
    public var compactMode: Bool

    public init(
        language: AppLanguage = .english,
        showLabel: Bool = true,
        labelText: String = "Today earned",
        decimalPlaces: Int = 0,
        refreshInterval: TimeInterval = 1,
        compactMode: Bool = false
    ) {
        self.language = language
        self.showLabel = showLabel
        self.labelText = labelText
        self.decimalPlaces = decimalPlaces
        self.refreshInterval = refreshInterval
        self.compactMode = compactMode
    }

    private enum CodingKeys: String, CodingKey {
        case language
        case showLabel
        case labelText
        case decimalPlaces
        case refreshInterval
        case compactMode
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.language = try container.decodeIfPresent(AppLanguage.self, forKey: .language) ?? .english
        self.showLabel = try container.decodeIfPresent(Bool.self, forKey: .showLabel) ?? true
        self.labelText = try container.decodeIfPresent(String.self, forKey: .labelText) ?? "Today earned"
        self.decimalPlaces = try container.decodeIfPresent(Int.self, forKey: .decimalPlaces) ?? 0
        self.refreshInterval = try container.decodeIfPresent(TimeInterval.self, forKey: .refreshInterval) ?? 1
        self.compactMode = try container.decodeIfPresent(Bool.self, forKey: .compactMode) ?? false
    }
}

public struct CurrencySettings: Codable, Equatable, Sendable {
    public var salaryCurrency: String
    public var displayCurrency: String
    public var autoRefreshRates: Bool

    public init(
        salaryCurrency: String = "CNY",
        displayCurrency: String = "CNY",
        autoRefreshRates: Bool = true
    ) {
        self.salaryCurrency = salaryCurrency
        self.displayCurrency = displayCurrency
        self.autoRefreshRates = autoRefreshRates
    }
}

public enum RunningTint: String, Codable, CaseIterable, Sendable {
    case green
    case blue
    case orange
    case pink
    case purple
}

public struct PartTimeSettings: Codable, Equatable, Sendable {
    public var hourlyRate: Decimal
    public var rateCurrency: String
    public var runningTint: RunningTint

    public init(
        hourlyRate: Decimal = 0,
        rateCurrency: String = "CNY",
        runningTint: RunningTint = .green
    ) {
        self.hourlyRate = hourlyRate
        self.rateCurrency = rateCurrency
        self.runningTint = runningTint
    }

    private enum CodingKeys: String, CodingKey {
        case hourlyRate
        case rateCurrency
        case runningTint
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.hourlyRate = try container.decodeIfPresent(Decimal.self, forKey: .hourlyRate) ?? 0
        self.rateCurrency = try container.decodeIfPresent(String.self, forKey: .rateCurrency) ?? "CNY"
        self.runningTint = try container.decodeIfPresent(RunningTint.self, forKey: .runningTint) ?? .green
    }
}

public struct AppDocument: Codable, Equatable, Sendable {
    public var settings: AppSettings
    public var exchangeRateSnapshot: ExchangeRateSnapshot?
    public var history: AppHistory

    public init(
        settings: AppSettings = AppSettings(),
        exchangeRateSnapshot: ExchangeRateSnapshot? = nil,
        history: AppHistory = AppHistory()
    ) {
        self.settings = settings
        self.exchangeRateSnapshot = exchangeRateSnapshot
        self.history = history
    }
}
