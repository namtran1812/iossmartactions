import XCTest
@testable import SmartActionsIntents
@testable import SmartActionsCore

@available(iOS 16.0, macOS 13.0, *)
final class SummarizeTextIntentTests: XCTestCase {
    func testIntentPerformsSummarize() async throws {
        let intent = SummarizeTextIntent()
        intent.inputText = "One. Two. Three. Four."
        intent.style = "brief"
        intent.format = "paragraph"

        let result = try await intent.perform()
        // extract returned string via reflection on result.value — returns an opaque type; instead call Summarizer directly for deterministic check
        let expected = await Summarizer.shared.summarize(text: intent.inputText, style: .brief, format: .paragraph)
        XCTAssertEqual(result.value, expected)
    }
}
