import Foundation
import CoreML

/// Lightweight CoreML wrapper helpers for optional on-device models.
public enum CoreMLModels {
    /// Attempt to load a compiled CoreML model by name from the main bundle.
    /// Returns nil if not found or if loading fails.
    public static func loadModel(named name: String) -> MLModel? {
        // Look for compiled model (.mlmodelc) in bundle
    let bundle = Bundle.main
        if let url = bundle.url(forResource: name, withExtension: "mlmodelc") {
            do {
                return try MLModel(contentsOf: url)
            } catch {
                // fallthrough to try .mlmodel (rare in compiled app)
            }
        }

        // Try uncompiled .mlmodel (useful in dev if included uncompiled)
        if let url = bundle.url(forResource: name, withExtension: "mlmodel") {
            // CoreML can compile on the fly; prefer compiled URL but allow this
            do {
                let compiled = try MLModel.compileModel(at: url)
                return try MLModel(contentsOf: compiled)
            } catch {
                return nil
            }
        }

        // Also check a project Resources/Models folder next to the repo root (useful for developer-generated models)
        let fm = FileManager.default
        let candidate = URL(fileURLWithPath: fm.currentDirectoryPath).appendingPathComponent("Resources/Models/\(name).mlmodel")
        if fm.fileExists(atPath: candidate.path) {
            do {
                let compiled = try MLModel.compileModel(at: candidate)
                return try MLModel(contentsOf: compiled)
            } catch {
                return nil
            }
        }

        return nil
    }
}
