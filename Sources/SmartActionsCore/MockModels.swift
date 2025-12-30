import Foundation

public protocol SummarizerModel {
    func summarize(text: String, maxSentences: Int) -> String
}

/// A mock model used for local testing and scaffolding.
public class MockSummarizerModel: SummarizerModel {
    public init() {}

    public func summarize(text: String, maxSentences: Int) -> String {
        // Very naive: return first `maxSentences` lines
        let parts = text.split { $0 == "." || $0 == "!" || $0 == "?" }
        let selected = parts.prefix(maxSentences).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        let joined = selected.joined(separator: ". ")
        // Ensure sentence punctuation for downstream tokenizers
        if joined.isEmpty { return "" }
        return joined.hasSuffix(".") ? joined : joined + "."
    }
}

public extension ModelManager {
    static var mockSummarizer: SummarizerModel? = nil
    func registerMockSummarizer(_ model: SummarizerModel) {
        ModelManager.mockSummarizer = model
    }
    func unregisterMockSummarizer() {
        ModelManager.mockSummarizer = nil
    }
    func getMockSummarizer() -> SummarizerModel? { ModelManager.mockSummarizer }
}
