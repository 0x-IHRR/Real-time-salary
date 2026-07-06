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

        try store.save(document)
        let loaded = try store.load()

        #expect(loaded.settings.incomeProfile.amount == Decimal(12_345))
    }
}
