import XCTest
@testable import SmartActionsCore

final class SummarizerTests: XCTestCase {
    func testBriefSummary() async throws {
        // Use mock summarizer for deterministic first-N sentence behavior
        ModelManager.shared.registerMockSummarizer(MockSummarizerModel())
        defer { ModelManager.shared.unregisterMockSummarizer() }
        let text = "This is sentence one. This is sentence two. This is sentence three."
        let result = await Summarizer.shared.summarize(text: text, style: .brief, format: .paragraph)
        XCTAssertTrue(result.contains("This is sentence one"))
        XCTAssertTrue(result.contains("This is sentence two"))
        XCTAssertFalse(result.contains("This is sentence three"))
    }

    func testBulletedSummary() async throws {
        ModelManager.shared.registerMockSummarizer(MockSummarizerModel())
        defer { ModelManager.shared.unregisterMockSummarizer() }
        let text = "First. Second. Third. Fourth."
        let result = await Summarizer.shared.summarize(text: text, style: .detailed, format: .bullets)
        XCTAssertTrue(result.contains("• First"))
        XCTAssertTrue(result.contains("• Second"))
    }
}
