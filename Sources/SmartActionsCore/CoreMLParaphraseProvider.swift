import Foundation
import CoreML

/// A thin wrapper that adapts an `MLModel` to `ParaphraseProvider`.
/// This assumes an MLModel that accepts a single string input named "text" and returns a string output named "paraphrase".
public class CoreMLParaphraseProvider: ParaphraseProvider {
    let model: MLModel

    public init(model: MLModel) {
        self.model = model
    }

    public func paraphrase(text: String, maxLength: Int?, tone: String?) -> String {
        // Create MLFeatureProvider from inputs
        let inputName = "text"
        let outputName = "paraphrase"

        guard let provider = try? MLDictionaryFeatureProvider(dictionary: [inputName: text]) else {
            return text
        }

        guard let out = try? model.prediction(from: provider) else {
            return text
        }

        if let result = out.featureValue(for: outputName)?.stringValue {
            // Optionally respect maxLength
            if let max = maxLength {
                let words = result.split { $0 == " " || $0 == "\n" }
                return words.prefix(max).joined(separator: " ")
            }
            return result
        }

        return text
    }
}
