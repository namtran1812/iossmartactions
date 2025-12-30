import Foundation
import CoreML

public class ModelManager {
    public static let shared = ModelManager()
    private init() {}

    private(set) var paraphraseModel: MLModel?
    private var paraphraseProvider: ParaphraseProvider?
    private var embeddingProvider: EmbeddingProvider?

    /// Human-readable description of the current model/provider in use.
    public var currentModelDescription: String {
        if let provider = paraphraseProvider {
            return String(describing: type(of: provider))
        }
        if paraphraseModel != nil {
            return "CoreML: ParaphraseLite"
        }
        return "Heuristic: Rewriter"
    }

    public var currentEmbeddingProviderDescription: String {
        if let ep = embeddingProvider {
            return String(describing: type(of: ep))
        }
        return "None"
    }

    /// Attempt to load available CoreML models once. Safe to call multiple times.
    public func loadModelsIfNeeded() {
        if paraphraseModel != nil { return }
        // Try to load a paraphrase model named 'ParaphraseLite'
        if let model = CoreMLModels.loadModel(named: "ParaphraseLite") {
            paraphraseModel = model
            SettingsStore.shared.lastLoadedModelInfo = "CoreML: ParaphraseLite"
        }
        // Try to load a sentence embedder
        if embeddingProvider == nil, let embedModel = CoreMLModels.loadModel(named: "SentenceEmbedder") {
            embeddingProvider = CoreMLEmbeddingProvider(model: embedModel)
        }
    }

    /// Reload models (useful for diagnostics / retry)
    public func reloadModels() {
        paraphraseModel = nil
        embeddingProvider = nil
        loadModelsIfNeeded()
    }

    /// Measure embedding time for a sample string (returns ms and success flag)
    public func measureEmbeddingTime(text: String) -> (Double, Bool) {
        let provider = currentEmbeddingProvider() ?? ToyEmbeddingProvider()
        let start = CFAbsoluteTimeGetCurrent()
        let emb = provider.embed(text: text)
        let end = CFAbsoluteTimeGetCurrent()
        let ms = (end - start) * 1000.0
        return (ms, !emb.isEmpty)
    }

    public func isParaphraseModelAvailable() -> Bool {
        return paraphraseModel != nil
    }

    /// Register a paraphrase provider (toy or CoreML wrapper). This takes precedence over on-disk models.
    public func registerParaphraseProvider(_ provider: ParaphraseProvider) {
        paraphraseProvider = provider
        SettingsStore.shared.lastLoadedModelInfo = String(describing: type(of: provider))
    }

    public func unregisterParaphraseProvider() {
        paraphraseProvider = nil
        SettingsStore.shared.lastLoadedModelInfo = nil
    }

    public func registerEmbeddingProvider(_ provider: EmbeddingProvider) {
        embeddingProvider = provider
    }

    public func currentEmbeddingProvider() -> EmbeddingProvider? {
        return embeddingProvider
    }

    /// Produce a paraphrase. Preference order: registered provider -> CoreML model -> heuristic Rewriter
    public func paraphrase(text: String, maxLength: Int?, tone: String?) -> String {
        if let provider = paraphraseProvider {
            return provider.paraphrase(text: text, maxLength: maxLength, tone: tone)
        }

        if let _ = paraphraseModel {
            // A real CoreML wrapper would be invoked here. For now, fallthrough to Rewriter.
        }

        return Rewriter.shared.rewriteConcise(text: text, maxLength: maxLength, tone: tone ?? "", preserveEntities: false)
    }
}

