import Foundation
import NaturalLanguage

public class Summarizer {
    public static let shared = Summarizer()

    private init() {}

    /// Heuristics-only summarizer: return the first N sentences depending on style.
    public func summarize(text: String, style: SummaryStyle, format: OutputFormat) async -> String {
        return await summarize(text: text, style: style, format: format, lambda: nil)
    }

    /// Summarize with an optional per-call MMR lambda. If `lambda` is nil, use persisted setting.
    public func summarize(text: String, style: SummaryStyle, format: OutputFormat, lambda: Float?) async -> String {
        // If a model is registered, prefer model inference for rewrites/summaries
        if let model = ModelManager.shared.getMockSummarizer() {
            let maxSentences = (style == .brief) ? 2 : 5
            let modelSummary = model.summarize(text: text, maxSentences: maxSentences)
            switch format {
            case .paragraph:
                return modelSummary
            case .bullets:
                let sentences = splitIntoSentences(text: modelSummary)
                return sentences.map { "• \($0)" }.joined(separator: "\n")
            }
        }

    let maxSentences = (style == .brief) ? 2 : 5
    let lambdaToUse = lambda ?? SettingsStore.shared.mmrLambda
    let summary = await ExtractiveSummarizer.shared.summarize(text: text, maxSentences: maxSentences, lambda: lambdaToUse)

        switch format {
        case .paragraph:
            return summary
        case .bullets:
            let sentences = splitIntoSentences(text: summary)
            return sentences.map { "• \($0)" }.joined(separator: "\n")
        }
    }

    private func splitIntoSentences(text: String) -> [String] {
        // Prefer NLTokenizer when available; otherwise fall back to simple splitting.
        var results: [String] = []
        let ns = text as NSString
        if #available(iOS 13.0, macOS 10.14, tvOS 13.0, watchOS 6.0, *) {
            let tokenizer = NLTokenizer(unit: .sentence)
            tokenizer.string = text
            tokenizer.enumerateTokens(in: text.startIndex..<text.endIndex) { range, _ in
                let s = String(text[range])
                results.append(s.trimmingCharacters(in: .whitespacesAndNewlines))
                return true
            }
        }

        if results.isEmpty {
            // fallback: split by common sentence delimiters
            let candidates = ns.components(separatedBy: CharacterSet(charactersIn: ".!?\n"))
            results = candidates.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        }
        return results
    }
}
