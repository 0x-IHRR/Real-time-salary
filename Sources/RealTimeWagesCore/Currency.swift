import Foundation

public struct ExchangeRateSnapshot: Codable, Equatable, Sendable {
    public var baseCurrency: String
    public var rates: [String: Decimal]
    public var fetchedAt: Date
    public var provider: String
    public var staleAfter: Date

    public init(
        baseCurrency: String,
        rates: [String: Decimal],
        fetchedAt: Date,
        provider: String,
        staleAfter: Date
    ) {
        self.baseCurrency = baseCurrency.uppercased()
        self.rates = rates.reduce(into: [:]) { result, pair in
            result[pair.key.uppercased()] = pair.value
        }
        self.fetchedAt = fetchedAt
        self.provider = provider
        self.staleAfter = staleAfter
    }

    public var isStale: Bool {
        Date() >= staleAfter
    }
}

public enum CurrencyConversionError: Error, Equatable {
    case missingRate(from: String, to: String)
}

public struct CurrencyConverter: Sendable {
    public init() {}

    public func convert(
        amount: Decimal,
        from sourceCurrency: String,
        to targetCurrency: String,
        using snapshot: ExchangeRateSnapshot?
    ) throws -> Decimal {
        let source = sourceCurrency.uppercased()
        let target = targetCurrency.uppercased()
        guard source != target else { return amount }
        guard let snapshot else {
            throw CurrencyConversionError.missingRate(from: source, to: target)
        }

        if snapshot.baseCurrency == source, let rate = snapshot.rates[target] {
            return amount.multiplied(by: rate)
        }

        if snapshot.baseCurrency == target, let inverse = snapshot.rates[source], inverse != 0 {
            return amount.divided(by: NSDecimalNumber(decimal: inverse).doubleValue)
        }

        if let sourceRate = snapshot.rates[source], let targetRate = snapshot.rates[target], sourceRate != 0 {
            let baseAmount = amount.divided(by: NSDecimalNumber(decimal: sourceRate).doubleValue)
            return baseAmount.multiplied(by: targetRate)
        }

        throw CurrencyConversionError.missingRate(from: source, to: target)
    }
}

public protocol ExchangeRateProviding: Sendable {
    func latestRates(baseCurrency: String, targetCurrencies: [String]) async throws -> ExchangeRateSnapshot
}
