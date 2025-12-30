import XCTest
import CoreML
@testable import SmartActionsCore

final class SentenceEmbedderIntegrationTests: XCTestCase {
    func test_sentence_embedder_if_present() throws {
        guard let mlModel = CoreMLModels.loadModel(named: "SentenceEmbedder") else {
            throw XCTSkip("SentenceEmbedder not found in bundle; skipping integration test.")
        }

        let provider = CoreMLEmbeddingProvider(model: mlModel)
        ModelManager.shared.registerEmbeddingProvider(provider)

        let emb = provider.embed(text: "This is a test sentence for embeddings.")
        XCTAssertFalse(emb.isEmpty, "Embedding should not be empty if model is present")

        // unregister to avoid side effects for other tests
        ModelManager.shared.registerEmbeddingProvider(ToyEmbeddingProvider())
    }
}
