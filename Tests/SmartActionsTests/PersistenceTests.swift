import XCTest
@testable import SmartActionsCore

final class PersistenceTests: XCTestCase {
    func testSaveWhenDisabledDoesNothing() {
        let store = HistoryStore(testInMemory: true)
        store.saveHistoryEnabled = false
        let entry = HistoryEntry(id: UUID(), intentType: "Test", inputPreview: nil, outputSummary: "out", parametersJSON: "{}", createdAt: Date())
        store.save(entry: entry)
        let items = store.fetch(limit: 10)
        XCTAssertEqual(items.count, 0)
    }

    func testRetentionPurge() throws {
        let store = HistoryStore(testInMemory: true)
        store.saveHistoryEnabled = true

        let oldDate = Calendar.current.date(byAdding: .day, value: -10, to: Date())!
        let oldEntry = HistoryEntry(id: UUID(), intentType: "Test", inputPreview: nil, outputSummary: "old", parametersJSON: "{}", createdAt: oldDate)
        let newEntry = HistoryEntry(id: UUID(), intentType: "Test", inputPreview: nil, outputSummary: "new", parametersJSON: "{}", createdAt: Date())

        store.save(entry: oldEntry)
        store.save(entry: newEntry)

        // simulate purge of 7 days
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        let itemsBefore = store.fetch(limit: 10)
        XCTAssertEqual(itemsBefore.count, 2)

        for item in itemsBefore where item.createdAt < cutoff {
            store.delete(id: item.id)
        }

        let itemsAfter = store.fetch(limit: 10)
        XCTAssertEqual(itemsAfter.count, 1)
        XCTAssertEqual(itemsAfter.first?.outputSummary, "new")
    }
}
