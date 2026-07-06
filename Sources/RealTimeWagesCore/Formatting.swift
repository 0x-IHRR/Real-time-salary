import Foundation

public struct WageFormatter: Sendable {
    public var locale: Locale

    public init(locale: Locale = .current) {
        self.locale = locale
    }

    public func format(amount: Decimal, currencyCode: String, fractionDigits: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = fractionDigits
        formatter.maximumFractionDigits = fractionDigits
        formatter.locale = locale
        let formattedAmount = formatter.string(from: NSDecimalNumber(decimal: amount)) ?? "\(amount)"
        let symbol = Self.symbol(for: currencyCode)

        if formattedAmount.hasPrefix("-") {
            return "-\(symbol)\(formattedAmount.dropFirst())"
        }
        return "\(symbol)\(formattedAmount)"
    }

    public static func symbol(for currencyCode: String) -> String {
        switch currencyCode.uppercased() {
        case "CNY":
            return "¥"
        case "USD":
            return "$"
        case "EUR":
            return "€"
        case "JPY":
            return "¥"
        case "GBP":
            return "£"
        case "HKD":
            return "HK$"
        case "SGD":
            return "S$"
        case "AUD":
            return "A$"
        case "CAD":
            return "C$"
        case "CHF":
            return "Fr"
        default:
            return currencyCode.uppercased()
        }
    }
}
