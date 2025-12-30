import Foundation

public class ExtractiveSummarizer {
    public static let shared = ExtractiveSummarizer()
    private init() {}

    /// Extract top `maxSentences` sentences that are most representative of the document.
    /// Uses ModelManager's embedding provider if present, otherwise falls back to ToyEmbeddingProvider.
    public func summarize(text: String, maxSentences: Int, lambda: Float = 0.7) async -> String {
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                // Split into sentences using tokenizer (NLTokenizer when available)
                let sentences = Tokenizer.sentences(from: text)
                if sentences.isEmpty {
                    continuation.resume(returning: "")
                    return
                }

                // Get embedding provider
                let embedder = ModelManager.shared.currentEmbeddingProvider() ?? ToyEmbeddingProvider()

                // Compute embedding for whole document (simple avg of sentence embeddings)
                let docEmb = embedder.embed(text: text)
                if docEmb.isEmpty {
                    // fallback: return first N sentences
                    let out = sentences.prefix(maxSentences).joined(separator: ". ")
                    continuation.resume(returning: out)
                    return
                }

                // Use MMR-based selection for relevance + diversity
                let selected = SentenceRanker.mmrSelect(sentences: sentences, docEmbedding: docEmb, embedder: embedder, k: maxSentences, lambda: lambda)
                let out = selected.joined(separator: ". ")
                continuation.resume(returning: out)
            }
        }
    }
}
