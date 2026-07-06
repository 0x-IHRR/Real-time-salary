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
    public var goals: [Goal]
    public var loginLaunchPreferred: Bool
    public var quietMode: Bool

    public init(
        incomeProfile: IncomeProfile = IncomeProfile(amount: Decimal(30_000), period: .monthly),
        displaySettings: DisplaySettings = DisplaySettings(),
        workSchedule: WorkSchedule = .standardWeek,
        currencySettings: CurrencySettings = CurrencySettings(),
        goals: [Goal] = [Goal.defaultSavingGoal()],
        loginLaunchPreferred: Bool = false,
        quietMode: Bool = false
    ) {
        self.incomeProfile = incomeProfile
        self.displaySettings = displaySettings
        self.workSchedule = workSchedule
        self.currencySettings = currencySettings
        self.goals = goals
        self.loginLaunchPreferred = loginLaunchPreferred
        self.quietMode = quietMode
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
