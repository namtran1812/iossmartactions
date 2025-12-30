import Foundation

/// Protocol for paraphrase providers (CoreML-backed or toy providers)
public protocol ParaphraseProvider {
    /// Return a paraphrased/concise version of the input text.
    /// - Parameters:
    ///   - text: input text
    ///   - maxLength: optional max word count
    ///   - tone: tone hint as string
    func paraphrase(text: String, maxLength: Int?, tone: String?) -> String
}

/// A tiny toy paraphrase provider useful for tests and local development.
public class ToyParaphraseProvider: ParaphraseProvider {
    public init() {}

    public func paraphrase(text: String, maxLength: Int?, tone: String?) -> String {
        // Naive: remove common filler words and respect maxLength
        let fillers = Set(["very", "really", "actually", "just", "basically", "quite"]) 
        var words = text.split { $0 == " " || $0 == "\n" || $0 == "\t" }.map { String($0) }
        // Remove filler words
        words = words.filter { !fillers.contains($0.lowercased().trimmingCharacters(in: .punctuationCharacters)) }
        if let max = maxLength, words.count > max {
            words = Array(words.prefix(max))
        }
        return words.joined(separator: " ")
    }
}
