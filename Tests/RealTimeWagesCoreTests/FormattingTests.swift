import Foundation
import Testing
@testable import RealTimeWagesCore

@Suite("Wage formatter")
struct FormattingTests {
    @Test("uses compact currency symbols without locale prefixes")
    func usesCompactCurrencySymbols() {
        let formatter = WageFormatter(locale: Locale(identifier: "zh_CN"))

        #expect(formatter.format(amount: Decimal(string: "50.3")!, currencyCode: "USD", fractionDigits: 1) == "$50.3")
        #expect(formatter.format(amount: Decimal(string: "50.3")!, currencyCode: "CNY", fractionDigits: 1) == "¥50.3")
    }

    @Test("places minus sign before currency symbol")
    func formatsNegativeAmounts() {
        let formatter = WageFormatter(locale: Locale(identifier: "en_US"))

        #expect(formatter.format(amount: Decimal(-12), currencyCode: "USD", fractionDigits: 0) == "-$12")
    }
}
