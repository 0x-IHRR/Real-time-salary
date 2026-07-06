import Foundation
import Testing
@testable import RealTimeWagesCore

@Suite("Earnings calculator")
struct EarningsCalculatorTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    @Test("natural monthly accrual uses actual days in month")
    func naturalMonthlyAccrualUsesActualDays() throws {
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 7, day: 16, hour: 12)))
        let profile = IncomeProfile(amount: Decimal(31_000), period: .monthly)
        let result = EarningsCalculator(calendar: calendar).calculate(profile: profile, at: date)

        #expect(result.earnedToday.rounded(scale: 2) == Decimal(string: "500.00"))
    }

    @Test("fixed monthly accrual uses thirty day average")
    func fixedMonthlyAccrualUsesThirtyDays() throws {
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 7, day: 16, hour: 12)))
        let profile = IncomeProfile(amount: Decimal(30_000), period: .monthly, accrualMode: .fixedAverage)
        let result = EarningsCalculator(calendar: calendar).calculate(profile: profile, at: date)

        #expect(result.earnedToday.rounded(scale: 2) == Decimal(string: "500.00"))
    }

    @Test("work time mode excludes lunch break")
    func workTimeModeExcludesLunchBreak() throws {
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 7, day: 6, hour: 14)))
        let profile = IncomeProfile(
            amount: Decimal(23_000),
            period: .monthly,
            accrualMode: .workday,
            displayMode: .workTime
        )
        let result = EarningsCalculator(calendar: calendar).calculate(profile: profile, at: date)

        #expect(result.earnedToday.rounded(scale: 2) == Decimal(string: "500.00"))
    }
}

private extension Decimal {
    func rounded(scale: Int) -> Decimal {
        var value = self
        var result = Decimal()
        NSDecimalRound(&result, &value, scale, .plain)
        return result
    }
}
