import Foundation

public enum IncomePeriod: String, Codable, Sendable {
    case monthly
    case yearly
}

public enum AccrualMode: String, Codable, Sendable {
    case naturalCalendar
    case fixedAverage
    case workday
}

public enum DisplayMode: String, Codable, Sendable {
    case naturalTime
    case workTime
}

public struct IncomeProfile: Codable, Equatable, Sendable {
    public var amount: Decimal
    public var period: IncomePeriod
    public var salaryCurrency: String
    public var accrualMode: AccrualMode
    public var displayMode: DisplayMode

    public init(
        amount: Decimal,
        period: IncomePeriod,
        salaryCurrency: String = "CNY",
        accrualMode: AccrualMode = .naturalCalendar,
        displayMode: DisplayMode = .naturalTime
    ) {
        self.amount = amount
        self.period = period
        self.salaryCurrency = salaryCurrency
        self.accrualMode = accrualMode
        self.displayMode = displayMode
    }
}

public struct EarningsBreakdown: Equatable, Sendable {
    public var earnedToday: Decimal
    public var perSecond: Decimal
    public var perMinute: Decimal
    public var perHour: Decimal
    public var currency: String

    public init(
        earnedToday: Decimal,
        perSecond: Decimal,
        perMinute: Decimal,
        perHour: Decimal,
        currency: String
    ) {
        self.earnedToday = earnedToday
        self.perSecond = perSecond
        self.perMinute = perMinute
        self.perHour = perHour
        self.currency = currency
    }
}

public struct EarningsCalculator: Sendable {
    public var calendar: Calendar
    public var workSchedule: WorkSchedule

    public init(calendar: Calendar = .current, workSchedule: WorkSchedule = .standardWeek) {
        self.calendar = calendar
        self.workSchedule = workSchedule
    }

    public func calculate(profile: IncomeProfile, at date: Date) -> EarningsBreakdown {
        let dailyAmount = dailyAmount(for: profile, at: date)
        let elapsedRatio = elapsedRatio(for: profile, at: date)
        let earned = dailyAmount.multiplied(by: elapsedRatio)
        let earningSeconds = earningSecondsPerDay(for: profile, at: date)
        let perSecond = earningSeconds > 0 ? dailyAmount.divided(by: earningSeconds) : 0

        return EarningsBreakdown(
            earnedToday: earned,
            perSecond: perSecond,
            perMinute: perSecond.multiplied(by: 60.0),
            perHour: perSecond.multiplied(by: 3600.0),
            currency: profile.salaryCurrency
        )
    }

    private func dailyAmount(for profile: IncomeProfile, at date: Date) -> Decimal {
        switch profile.accrualMode {
        case .naturalCalendar:
            switch profile.period {
            case .monthly:
                return profile.amount.divided(by: daysInMonth(containing: date))
            case .yearly:
                return profile.amount.divided(by: daysInYear(containing: date))
            }
        case .fixedAverage:
            switch profile.period {
            case .monthly:
                return profile.amount.divided(by: 30)
            case .yearly:
                return profile.amount.divided(by: 365)
            }
        case .workday:
            let workdays = workSchedule.workdaysInPeriod(for: profile.period, containing: date, calendar: calendar)
            guard workdays > 0 else { return 0 }
            return profile.amount.divided(by: workdays)
        }
    }

    private func elapsedRatio(for profile: IncomeProfile, at date: Date) -> Double {
        switch profile.displayMode {
        case .naturalTime:
            return naturalDayElapsedRatio(at: date)
        case .workTime:
            let total = workSchedule.totalWorkSeconds(on: date, calendar: calendar)
            guard total > 0 else { return 0 }
            return min(max(workSchedule.elapsedWorkSeconds(until: date, calendar: calendar) / total, 0), 1)
        }
    }

    private func earningSecondsPerDay(for profile: IncomeProfile, at date: Date) -> Double {
        switch profile.displayMode {
        case .naturalTime:
            return dayInterval(containing: date).duration
        case .workTime:
            return workSchedule.totalWorkSeconds(on: date, calendar: calendar)
        }
    }

    private func naturalDayElapsedRatio(at date: Date) -> Double {
        let interval = dayInterval(containing: date)
        guard interval.duration > 0 else { return 0 }
        return min(max(date.timeIntervalSince(interval.start) / interval.duration, 0), 1)
    }

    private func dayInterval(containing date: Date) -> DateInterval {
        calendar.dateInterval(of: .day, for: date) ?? DateInterval(start: date, duration: 86_400)
    }

    private func daysInMonth(containing date: Date) -> Int {
        calendar.range(of: .day, in: .month, for: date)?.count ?? 30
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
}

extension Decimal {
    func divided(by divisor: Int) -> Decimal {
        divided(by: Double(divisor))
    }

    func divided(by divisor: Double) -> Decimal {
        guard divisor != 0 else { return 0 }
        return NSDecimalNumber(decimal: self)
            .dividing(by: NSDecimalNumber(value: divisor))
            .decimalValue
    }

    func multiplied(by multiplier: Double) -> Decimal {
        NSDecimalNumber(decimal: self)
            .multiplying(by: NSDecimalNumber(value: multiplier))
            .decimalValue
    }

    func multiplied(by multiplier: Decimal) -> Decimal {
        NSDecimalNumber(decimal: self)
            .multiplying(by: NSDecimalNumber(decimal: multiplier))
            .decimalValue
    }
}
