import Foundation

public class Extractor {
    public static let shared = Extractor()
    private init() {}

    /// Heuristic extractor: pick top N sentences by simple length heuristic
    public func extractKeyPoints(text: String, maxPoints: Int, includeContext: Bool) -> [(text: String, score: Float, context: String?)] {
        let sentences = splitIntoSentences(text: text)
        // score by sentence length (longer -> potentially more information)
        let scored = sentences.map { (s: String) -> (String, Float) in
            return (s, Float(min(1.0, Double(s.count) / 200.0)))
        }
        let sorted = scored.sorted { $0.1 > $1.1 }
        let chosen = Array(sorted.prefix(maxPoints))
        return chosen.map { (text: $0.0, score: $0.1, context: includeContext ? excerptContext(fullText: text, sentence: $0.0) : nil) }
    }

    private func splitIntoSentences(text: String) -> [String] {
        let candidates = text.split { $0 == "." || $0 == "!" || $0 == "?" || $0 == "\n" }
        return candidates.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    private func excerptContext(fullText: String, sentence: String) -> String {
        // Simple context: return sentence snippet of up to 100 chars
        return String(sentence.prefix(100))
    }
}
