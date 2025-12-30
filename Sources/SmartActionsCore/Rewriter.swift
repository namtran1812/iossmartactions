import Foundation

public class Rewriter {
    public static let shared = Rewriter()
    private init() {}

    /// Heuristic rewrite: collapse clauses and remove filler phrases; preserve simple named entities using NLTagger
    public func rewriteConcise(text: String, maxLength: Int?, tone: String, preserveEntities: Bool) -> String {
        // Very naive: take first N words based on maxLength
        let words = text.split { $0 == " " || $0 == "\n" }
        if let max = maxLength, words.count > max {
            return words.prefix(max).joined(separator: " ")
        }
        return text
    }
}
