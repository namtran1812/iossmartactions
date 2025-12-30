import XCTest
@testable import SmartActionsCore

final class ExtractiveSummarizerTests: XCTestCase {
    func test_extractive_summarizer_basic() async {
        let text = "Swift is a powerful language. It is developed by Apple. It focuses on safety and performance. Developers like it for app development."
        let out = await ExtractiveSummarizer.shared.summarize(text: text, maxSentences: 2)
        XCTAssertFalse(out.isEmpty)
        // Ensure output contains at most 2 sentences
        let parts = out.split { $0 == "." }
        XCTAssertTrue(parts.count <= 2)
    }

    func test_empty_text_returns_empty() async {
        let out = await ExtractiveSummarizer.shared.summarize(text: "", maxSentences: 2)
        XCTAssertEqual(out, "")
    }
}
