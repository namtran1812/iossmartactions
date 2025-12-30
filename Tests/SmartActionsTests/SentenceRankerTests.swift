import XCTest
@testable import SmartActionsCore

final class SentenceRankerTests: XCTestCase {
    func test_mmr_select_diversity() {
        let sentences = [
            "Apple releases new iPhone with faster chip.",
            "The local bakery sold fresh bread today.",
            "Developers discuss Swift evolution at the conference.",
            "A new cafe opened near downtown with great coffee."
        ]

        let embedder = ToyEmbeddingProvider()
        // document embedding as whole text
        let docEmb = embedder.embed(text: sentences.joined(separator: " "))

        let selected = SentenceRanker.mmrSelect(sentences: sentences, docEmbedding: docEmb, embedder: embedder, k: 2, lambda: 0.7)
        XCTAssertEqual(selected.count, 2)
        // Ensure selected sentences are not duplicates and come from different topics ideally
        XCTAssertNotEqual(selected[0], selected[1])
    }
}
