import Foundation

public struct MenuBarTitleFormatter: Sendable {
    public init() {}

    public func title(amountText: String, settings: DisplaySettings) -> String {
        let label = settings.labelText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard settings.showLabel, !label.isEmpty else {
            return amountText
        }

        return settings.compactMode ? "\(label)\(amountText)" : "\(label) \(amountText)"
    }
}
