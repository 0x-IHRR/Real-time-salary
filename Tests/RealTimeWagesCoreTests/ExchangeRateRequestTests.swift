import Foundation
import Testing
@testable import RealTimeWagesCore

@Suite("Exchange rate request privacy")
struct ExchangeRateRequestTests {
    @Test("provider protocol requests currencies not salary amount")
    func providerShapeDoesNotRequireSalaryAmount() async throws {
        let provider = CapturingProvider()
        _ = try await provider.latestRates(baseCurrency: "USD", targetCurrencies: ["CNY"])

        #expect(await provider.requestedBase == "USD")
        #expect(await provider.requestedTargets == ["CNY"])
    }
}

private actor CapturingProvider: ExchangeRateProviding {
    private(set) var requestedBase: String?
    private(set) var requestedTargets: [String]?

    func latestRates(baseCurrency: String, targetCurrencies: [String]) async throws -> ExchangeRateSnapshot {
        requestedBase = baseCurrency
        requestedTargets = targetCurrencies
        return ExchangeRateSnapshot(
            baseCurrency: baseCurrency,
            rates: ["CNY": Decimal(7)],
            fetchedAt: Date(),
            provider: "Test",
            staleAfter: Date().addingTimeInterval(86_400)
        )
    }
}
