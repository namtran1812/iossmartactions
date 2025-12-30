import XCTest
@testable import SmartActionsCore

final class ModelIntegrationTests: XCTestCase {
    func testMockModelUsedWhenRegistered() async {
        let mock = MockSummarizerModel()
        ModelManager.shared.registerMockSummarizer(mock)
        defer { ModelManager.shared.unregisterMockSummarizer() }

        let text = "Alpha. Beta. Gamma. Delta."
        let result = await Summarizer.shared.summarize(text: text, style: .brief, format: .paragraph)
        // Mock returns first 2 sentences joined
        XCTAssertTrue(result.contains("Alpha"))
        XCTAssertTrue(result.contains("Beta"))
    }
}
