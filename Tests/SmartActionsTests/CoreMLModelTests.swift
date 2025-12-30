import XCTest
@testable import SmartActionsCore

final class CoreMLModelTests: XCTestCase {
    func test_paraphraseModel_absent_fallsBackToMock() {
        // Ensure no model is loaded in this test environment
        ModelManager.shared.loadModelsIfNeeded()

        // We expect no paraphrase model bundled in the test target
        XCTAssertFalse(ModelManager.shared.isParaphraseModelAvailable())

        // Use the Rewriter (which uses ModelManager/paraphrase model when present).
        // The mock path should still run and produce a non-empty result.
        let input = "This is a long sentence that should be rewritten concisely."
    let out = Rewriter.shared.rewriteConcise(text: input, maxLength: 40, tone: "neutral", preserveEntities: false)

        XCTAssertNotNil(out)
        XCTAssertTrue(out.count > 0)
    }
}
