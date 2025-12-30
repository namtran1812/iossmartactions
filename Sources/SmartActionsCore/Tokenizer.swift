import Foundation
import NaturalLanguage

public struct Tokenizer {
    /// Very small whitespace tokenizer for initial use. Splits on whitespace and punctuation.
    public static func whitespaceTokens(from text: String) -> [String] {
        return text.split { $0 == " " || $0 == "\n" || $0 == "\t" || $0.isPunctuation }.map { String($0) }
    }

    /// Split text into sentences. Uses `NLTokenizer` when available for better boundaries.
    public static func sentences(from text: String) -> [String] {
        if #available(iOS 12.0, macOS 10.14, *) {
            let tokenizer = NLTokenizer(unit: .sentence)
            tokenizer.string = text
            var sentences: [String] = []
            tokenizer.enumerateTokens(in: text.startIndex..<text.endIndex) { range, _ in
                let s = String(text[range]).trimmingCharacters(in: .whitespacesAndNewlines)
                if !s.isEmpty { sentences.append(s) }
                return true
            }
            return sentences
        } else {
            // Fallback: naive split on punctuation
            return text.split { $0 == "." || $0 == "!" || $0 == "?" }.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        }
    }
}
