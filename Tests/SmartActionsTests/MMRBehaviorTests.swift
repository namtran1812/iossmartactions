import XCTest
@testable import SmartActionsCore

final class MMRBehaviorTests: XCTestCase {
    struct TestEmbedder: EmbeddingProvider {
        func embed(text: String) -> [Float] {
            // Map sentences to two clear topic vectors for deterministic similarity.
            if text.contains("Apple") || text.contains("Developers") {
                return [1.0, 0.0, 0.0]
            }
            if text.contains("bakery") || text.contains("cafe") {
                return [0.0, 1.0, 0.0]
            }
            return [0.0, 0.0, 1.0]
        }
    }

    func test_mmr_relevance_vs_diversity() {
        let sentences = [
            "Apple releases new iPhone with faster chip.",
            "The local bakery sold fresh bread today.",
            "Developers discuss Swift evolution at the conference.",
            "A new cafe opened near downtown with great coffee."
        ]

        let embedder = TestEmbedder()
        let docEmb = embedder.embed(text: sentences.joined(separator: " "))

        // Relevance-focused (lambda = 1.0): expect selections from the dominant topic (Apple/Developers)
        let relSelected = SentenceRanker.mmrSelect(sentences: sentences, docEmbedding: docEmb, embedder: embedder, k: 2, lambda: 1.0)
        XCTAssertEqual(relSelected.count, 2)
        XCTAssertTrue(relSelected.allSatisfy { $0.contains("Apple") || $0.contains("Developers") })

        // Diversity-focused (lambda = 0.0): expect second selection to come from the other topic
        let divSelected = SentenceRanker.mmrSelect(sentences: sentences, docEmbedding: docEmb, embedder: embedder, k: 2, lambda: 0.0)
        XCTAssertEqual(divSelected.count, 2)
        // Ensure the two selected sentences are from different topic groups
        let firstIsTopicA = divSelected[0].contains("Apple") || divSelected[0].contains("Developers")
        let secondIsTopicA = divSelected[1].contains("Apple") || divSelected[1].contains("Developers")
        XCTAssertNotEqual(firstIsTopicA, secondIsTopicA)
    }
}
