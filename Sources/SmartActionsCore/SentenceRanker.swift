import Foundation

public class SentenceRanker {
    /// Selects up to `k` sentences using Maximal Marginal Relevance.
    /// - lambda: tradeoff between relevance (1.0) and diversity (0.0)
    public static func mmrSelect(sentences: [String], docEmbedding: [Float], embedder: EmbeddingProvider, k: Int, lambda: Float = 0.7) -> [String] {
        var selected: [Int] = []
        var candidateIdxs = Array(0..<sentences.count)

        // Precompute embeddings
        let embeddings = sentences.map { embedder.embed(text: $0) }

        // If doc embedding empty, fallback to first k
        if docEmbedding.isEmpty {
            return Array(sentences.prefix(k))
        }

        while selected.count < k && !candidateIdxs.isEmpty {
            var bestIdx: Int? = nil
            var bestScore: Float = -Float.infinity

            for idx in candidateIdxs {
                let rel = Similarity.cosine(embeddings[idx], docEmbedding)
                var maxSim: Float = 0
                for s in selected {
                    let sim = Similarity.cosine(embeddings[idx], embeddings[s])
                    if sim > maxSim { maxSim = sim }
                }
                let mmr = lambda * rel - (1 - lambda) * maxSim
                if mmr > bestScore {
                    bestScore = mmr
                    bestIdx = idx
                }
            }

            if let pick = bestIdx {
                selected.append(pick)
                candidateIdxs.removeAll { $0 == pick }
            } else {
                break
            }
        }

        // Return in original order
        let ordered = selected.sorted()
        return ordered.map { sentences[$0] }
    }
}
