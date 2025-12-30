import Foundation

public protocol EmbeddingProvider {
    /// Produce an embedding vector for the provided text.
    func embed(text: String) -> [Float]
}

/// A toy embedding provider that produces small deterministic vectors using hashing.
public class ToyEmbeddingProvider: EmbeddingProvider {
    public init() {}

    public func embed(text: String) -> [Float] {
        // Simple deterministic hash-based vector (not semantic)
        let tokens = Tokenizer.whitespaceTokens(from: text)
        var vec = [Float](repeating: 0, count: 32)
        for (i, tk) in tokens.enumerated() {
            let h = abs(tk.hashValue)
            vec[i % vec.count] += Float(h % 100) / 100.0
        }
        return vec
    }
}
