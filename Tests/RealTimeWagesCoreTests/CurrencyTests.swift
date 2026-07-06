import Foundation
import Testing
@testable import RealTimeWagesCore

@Suite("Currency conversion")
struct CurrencyTests {
    @Test("same currency does not need a rate snapshot")
    func sameCurrencyDoesNotNeedSnapshot() throws {
        let amount = try CurrencyConverter().convert(amount: Decimal(128), from: "CNY", to: "CNY", using: nil)
        #expect(amount == Decimal(128))
    }

    @Test("cross currency conversion uses cached rates")
    func crossCurrencyUsesSnapshot() throws {
        let snapshot = ExchangeRateSnapshot(
            baseCurrency: "USD",
            rates: ["CNY": Decimal(string: "7.2")!],
            fetchedAt: Date(),
            provider: "Test",
            staleAfter: Date().addingTimeInterval(86_400)
        )

        let amount = try CurrencyConverter().convert(amount: Decimal(10), from: "USD", to: "CNY", using: snapshot)
        #expect(amount == Decimal(72))
    }

    @Test("missing cross currency rate fails explicitly")
    func missingRateFails() {
        #expect(throws: CurrencyConversionError.missingRate(from: "USD", to: "JPY")) {
            try CurrencyConverter().convert(amount: Decimal(10), from: "USD", to: "JPY", using: nil)
        }
    }
}
