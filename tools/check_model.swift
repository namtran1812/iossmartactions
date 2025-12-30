import Foundation
import CoreML

guard CommandLine.arguments.count > 1 else {
    print("Usage: check_model.swift <model-path>")
    exit(2)
}

let path = CommandLine.arguments[1]
let url = URL(fileURLWithPath: path)
do {
    let compiled = try MLModel.compileModel(at: url)
    let model = try MLModel(contentsOf: compiled)
    let inputNames = model.modelDescription.inputDescriptionsByName.keys
    let outputNames = model.modelDescription.outputDescriptionsByName.keys

    if !inputNames.contains("text") {
        print("Model missing required input 'text'. Inputs: \(inputNames)")
        exit(3)
    }
    if !outputNames.contains("embedding") {
        print("Model missing required output 'embedding'. Outputs: \(outputNames)")
        exit(4)
    }
    print("Model sanity check passed: inputs=\(inputNames), outputs=\(outputNames)")
    exit(0)
} catch {
    print("Failed to check model: \(error)")
    exit(1)
}
