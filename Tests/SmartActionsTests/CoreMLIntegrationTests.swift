import XCTest
import CoreML
@testable import SmartActionsCore

final class CoreMLIntegrationTests: XCTestCase {
    func test_paraphrase_model_if_present() throws {
        // Attempt to load the ParaphraseLite model; if not present, skip the test
        guard let mlModel = CoreMLModels.loadModel(named: "ParaphraseLite") else {
            throw XCTSkip("ParaphraseLite model not present in bundle; skipping CoreML integration test.")
        }

        let provider = CoreMLParaphraseProvider(model: mlModel)
        ModelManager.shared.registerParaphraseProvider(provider)

        let input = "This is a long sentence that should be paraphrased by the CoreML model."
        let out = ModelManager.shared.paraphrase(text: input, maxLength: 10, tone: nil)

        XCTAssertTrue(out.count > 0)

        ModelManager.shared.unregisterParaphraseProvider()
    }
}
