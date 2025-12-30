import XCTest
@testable import SmartActionsCore

final class SettingsTests: XCTestCase {
    func testSettingsDefaultAndToggle() {
        // Read current settings, toggle, and restore
        let originalSave = SettingsStore.shared.saveHistoryEnabled
        let originalRetention = SettingsStore.shared.retentionPolicy

        SettingsStore.shared.saveHistoryEnabled = true
        XCTAssertTrue(SettingsStore.shared.saveHistoryEnabled)

        SettingsStore.shared.retentionPolicy = .sevenDays
        XCTAssertEqual(SettingsStore.shared.retentionPolicy, .sevenDays)

        // Restore
        SettingsStore.shared.saveHistoryEnabled = originalSave
        SettingsStore.shared.retentionPolicy = originalRetention
    }
}
