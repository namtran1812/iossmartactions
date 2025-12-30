import XCTest
@testable import SmartActionsIntents
@testable import SmartActionsCore

@available(iOS 16.0, macOS 13.0, *)
final class IntentAdditionalTests: XCTestCase {
    func testExtractKeyPointsIntent() async throws {
        let intent = ExtractKeyPointsIntent()
        intent.inputText = "Point one. Point two is longer. Point three."
        intent.maxPoints = 2
        intent.includeContext = false

        let result = try await intent.perform()
    XCTAssertEqual(result.value?.count ?? 0, 2)
    }

    func testRewriteConciseIntent() async throws {
        let intent = RewriteConciseIntent()
        intent.inputText = "This is a long sentence that will be trimmed for testing purposes."
        intent.maxLength = 5
        intent.tone = "neutral"
        intent.preserveNamedEntities = true

        let result = try await intent.perform()
    XCTAssertTrue((result.value ?? "").split(separator: " ").count <= 5)
    }

    func testLogNoteIntent() async throws {
        let intent = LogNoteIntent()
        intent.noteText = "Meet with Sarah to discuss roadmap"
        intent.tags = "meeting,roadmap"

        let result = try await intent.perform()
        // result returns UUID string
    XCTAssertNotNil(result.value)
    XCTAssertNotNil(UUID(uuidString: result.value!))
    }
}
