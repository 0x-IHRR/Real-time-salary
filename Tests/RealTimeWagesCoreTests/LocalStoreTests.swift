import Foundation
import Testing
@testable import RealTimeWagesCore

@Suite("Local store")
struct LocalStoreTests {
    @Test("saves and loads app document")
    func savesAndLoadsDocument() throws {
        let directory = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let store = LocalStore(fileURL: directory.appendingPathComponent("state.json"))
        var document = AppDocument()
        document.settings.incomeProfile.amount = Decimal(12_345)
        document.settings.displaySettings.language = .simplifiedChinese

        try store.save(document)
        let loaded = try store.load()

        #expect(loaded.settings.incomeProfile.amount == Decimal(12_345))
        #expect(loaded.settings.displaySettings.language == .simplifiedChinese)
    }

    @Test("display settings default old files to English")
    func displaySettingsDefaultOldFilesToEnglish() throws {
        let data = """
        {
          "showLabel": true,
          "labelText": "今日已赚",
          "decimalPlaces": 0,
          "refreshInterval": 1,
          "compactMode": false
        }
        """.data(using: .utf8)!

        let decoded = try JSONDecoder().decode(DisplaySettings.self, from: data)

        #expect(decoded.language == .english)
        #expect(decoded.labelText == "今日已赚")
    }

    @Test("app settings default missing part-time settings")
    func appSettingsDefaultMissingPartTimeSettings() throws {
        let data = """
        {
          "incomeProfile": {
            "amount": 30000,
            "period": "monthly",
            "salaryCurrency": "CNY",
            "accrualMode": "naturalCalendar",
            "displayMode": "naturalTime"
          },
          "displaySettings": {
            "language": "simplifiedChinese",
            "showLabel": true,
            "labelText": "今日已赚",
            "decimalPlaces": 0,
            "refreshInterval": 1,
            "compactMode": false
          },
          "workSchedule": {
            "weekdays": [2, 3, 4, 5, 6],
            "start": { "hour": 9, "minute": 0 },
            "end": { "hour": 18, "minute": 0 },
            "lunchBreakEnabled": false,
            "lunchStart": { "hour": 12, "minute": 0 },
            "lunchEnd": { "hour": 13, "minute": 0 }
          },
          "currencySettings": {
            "salaryCurrency": "CNY",
            "displayCurrency": "CNY",
            "autoRefreshRates": true
          },
          "goals": [],
          "loginLaunchPreferred": false,
          "quietMode": false
        }
        """.data(using: .utf8)!

        let decoded = try JSONDecoder().decode(AppSettings.self, from: data)

        #expect(decoded.partTimeSettings.hourlyRate == 0)
        #expect(decoded.partTimeSettings.rateCurrency == "CNY")
        #expect(decoded.partTimeSettings.runningTint == .green)
    }

    @Test("old goals inherit the saved display currency")
    func oldGoalsInheritSavedDisplayCurrency() throws {
        let data = """
        {
          "incomeProfile": {
            "amount": 30000,
            "period": "monthly",
            "salaryCurrency": "USD",
            "accrualMode": "naturalCalendar",
            "displayMode": "naturalTime"
          },
          "displaySettings": {
            "language": "simplifiedChinese",
            "showLabel": true,
            "labelText": "今日已赚",
            "decimalPlaces": 0,
            "refreshInterval": 1,
            "compactMode": false
          },
          "workSchedule": {
            "weekdays": [2, 3, 4, 5, 6],
            "start": { "hour": 9, "minute": 0 },
            "end": { "hour": 18, "minute": 0 },
            "lunchBreakEnabled": false,
            "lunchStart": { "hour": 12, "minute": 0 },
            "lunchEnd": { "hour": 13, "minute": 0 }
          },
          "currencySettings": {
            "salaryCurrency": "USD",
            "displayCurrency": "USD",
            "autoRefreshRates": true
          },
          "goals": [
            {
              "id": "00000000-0000-0000-0000-000000000001",
              "name": "Saving goal",
              "kind": "saving",
              "triggerAmount": 500,
              "saveAmount": 100,
              "destination": "Savings",
              "period": "daily",
              "isRepeating": false,
              "backfillPolicy": "merged",
              "reminderAction": {
                "enabled": true,
                "titleTemplate": "Save {saveAmount} to {destination}",
                "noteTemplate": "Goal reached: earned {triggerAmount}.",
                "timing": "todayEvening",
                "fixedHour": 20,
                "fixedMinute": 0
              },
              "effectStyle": "restrained",
              "enabled": true,
              "createdAt": 0
            }
          ],
          "loginLaunchPreferred": false,
          "quietMode": false
        }
        """.data(using: .utf8)!

        let decoded = try JSONDecoder().decode(AppSettings.self, from: data)

        #expect(decoded.goals.first?.currencyCode == "USD")
    }
}
