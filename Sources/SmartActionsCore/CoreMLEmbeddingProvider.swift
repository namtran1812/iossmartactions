import Foundation
import CoreML

public class CoreMLEmbeddingProvider: EmbeddingProvider {
    let model: MLModel
    enum Mode {
        case textInput
        case tokenInput(inputIdsName: String, attentionMaskName: String)
    }

    let mode: Mode
    private var tokenizerMap: [String: Int] = [:]

    public init(model: MLModel) {
        self.model = model

        // Inspect model inputs to determine expected interface
        let inputs = model.modelDescription.inputDescriptionsByName.keys
        if inputs.contains("text") {
            self.mode = .textInput
        } else if inputs.contains("input_ids") && inputs.contains("attention_mask") {
            self.mode = .tokenInput(inputIdsName: "input_ids", attentionMaskName: "attention_mask")
            // Attempt to load a tokenizer mapping file next to the model
            self.loadTokenizerMapIfPresent()
        } else {
            // Fallback attempt: if any input looks like token ids, use token mode heuristics
            if let idName = inputs.first(where: { $0.lowercased().contains("input") && $0.lowercased().contains("id") }) {
                let maskName = inputs.first(where: { $0.lowercased().contains("attention") }) ?? "attention_mask"
                self.mode = .tokenInput(inputIdsName: idName, attentionMaskName: maskName)
                self.loadTokenizerMapIfPresent()
            } else {
                self.mode = .textInput
            }
        }
    }

    private func loadTokenizerMapIfPresent() {
        // Look for Resources/Models/SentenceEmbedder_tokenizer.json in app bundle or repo Resources
        let namesToTry = ["SentenceEmbedder_tokenizer", "sentence_embedder_tokenizer", "tokenizer"]
        let fm = FileManager.default
        let bundle = Bundle.main
        for name in namesToTry {
            if let url = bundle.url(forResource: name, withExtension: "json") {
                if let data = try? Data(contentsOf: url), let map = try? JSONSerialization.jsonObject(with: data) as? [String: Int] {
                    tokenizerMap = map
                    return
                }
            }
            // also try project Resources/Models path
            let candidate = URL(fileURLWithPath: fm.currentDirectoryPath).appendingPathComponent("Resources/Models/")
                .appendingPathComponent(name + ".json")
            if fm.fileExists(atPath: candidate.path), let data = try? Data(contentsOf: candidate), let map = try? JSONSerialization.jsonObject(with: data) as? [String: Int] {
                tokenizerMap = map
                return
            }
        }
    }

    public func embed(text: String) -> [Float] {
        switch mode {
        case .textInput:
            return embedUsingText(text: text)
        case .tokenInput(let inputIdsName, let attentionMaskName):
            return embedUsingTokens(text: text, inputIdsName: inputIdsName, attentionMaskName: attentionMaskName)
        }
    }

    private func embedUsingText(text: String) -> [Float] {
        guard let provider = try? MLDictionaryFeatureProvider(dictionary: ["text": text]) else {
            return []
        }
        guard let out = try? model.prediction(from: provider) else { return [] }
        if let multi = out.featureValue(for: "embedding")?.multiArrayValue {
            return multi.toFloatArray()
        }
        return []
    }

    private func embedUsingTokens(text: String, inputIdsName: String, attentionMaskName: String) -> [Float] {
        // Tokenize using a simple whitespace tokenizer and the tokenizer map if available.
        let tokens = Tokenizer.whitespaceTokens(from: text)
        var ids: [Int] = []
        for tk in tokens {
            if let id = tokenizerMap[tk] {
                ids.append(id)
            } else if let id = tokenizerMap[tk.lowercased()] {
                ids.append(id)
            } else {
                // unknown token -> use 0 (often [PAD] or [UNK])
                ids.append(0)
            }
        }

        if ids.isEmpty {
            ids = [0]
        }

        // Build MLMultiArray for input_ids and attention_mask
        let length = ids.count
        guard let inputIdsArray = try? MLMultiArray(shape: [NSNumber(value: length)], dataType: .int32) else { return [] }
        guard let attentionArray = try? MLMultiArray(shape: [NSNumber(value: length)], dataType: .int32) else { return [] }

        for i in 0..<length {
            inputIdsArray[i] = NSNumber(value: ids[i])
            attentionArray[i] = NSNumber(value: 1)
        }

        let dict: [String: Any] = [inputIdsName: MLFeatureValue(multiArray: inputIdsArray), attentionMaskName: MLFeatureValue(multiArray: attentionArray)]
        guard let provider = try? MLDictionaryFeatureProvider(dictionary: dict) else { return [] }
        guard let out = try? model.prediction(from: provider) else { return [] }
        if let multi = out.featureValue(for: "embedding")?.multiArrayValue {
            return multi.toFloatArray()
        }
        return []
    }
}

fileprivate extension MLMultiArray {
    func toFloatArray() -> [Float] {
        var result = [Float](repeating: 0, count: self.count)
        for i in 0..<self.count {
            result[i] = Float(truncating: self[i])
        }
        return result
    }
}
