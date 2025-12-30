import XCTest
@testable import SmartActionsCore

final class SettingsViewModelTests: XCTestCase {
    func testComputeExamplesProducesNonEmpty() async throws {
        let sample = "Apple releases a new iPhone with better battery. The local bakery sold fresh bread. Developers discuss Swift updates. A cafe opened downtown."
        if let ex = await SettingsViewModel.shared.computeExamples(sampleText: sample, debounceMs: 10) {
            XCTAssertFalse(ex.focused.isEmpty, "Focused example should not be empty")
            XCTAssertFalse(ex.diverse.isEmpty, "Diverse example should not be empty")
        } else {
            XCTFail("computeExamples returned nil")
        }
    }
}
