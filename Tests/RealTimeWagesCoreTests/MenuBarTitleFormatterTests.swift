import Foundation
import Testing
@testable import RealTimeWagesCore

@Suite("Menu bar title formatter")
struct MenuBarTitleFormatterTests {
    @Test("shows label when enabled")
    func showsLabelWhenEnabled() {
        let settings = DisplaySettings(
            language: .simplifiedChinese,
            showLabel: true,
            labelText: "今日已赚",
            compactMode: false
        )

        let title = MenuBarTitleFormatter().title(amountText: "¥411.23", settings: settings)

        #expect(title == "今日已赚 ¥411.23")
    }

    @Test("hides label when disabled")
    func hidesLabelWhenDisabled() {
        let settings = DisplaySettings(
            showLabel: false,
            labelText: "Today earned",
            compactMode: false
        )

        let title = MenuBarTitleFormatter().title(amountText: "$411.23", settings: settings)

        #expect(title == "$411.23")
    }

    @Test("compact mode removes label separator")
    func compactModeRemovesLabelSeparator() {
        let settings = DisplaySettings(
            language: .simplifiedChinese,
            showLabel: true,
            labelText: "今日已赚",
            compactMode: true
        )

        let title = MenuBarTitleFormatter().title(amountText: "¥411.23", settings: settings)

        #expect(title == "今日已赚¥411.23")
    }
}
