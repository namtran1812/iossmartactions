import SwiftUI
import SmartActionsCore

struct SettingsDiagnosticsView: View {
    @State private var lastTimeMs: Double? = nil
    @State private var embeddingDesc: String = ModelManager.shared.currentEmbeddingProviderDescription
    @State private var modelInfo: String = SettingsStore.shared.lastLoadedModelInfo ?? "None"
    @State private var useToy: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Model diagnostics").font(.headline)
            HStack {
                Text("Active embedding provider:")
                Spacer()
                Text(embeddingDesc).foregroundColor(.secondary)
            }

            HStack {
                Text("Loaded model info:")
                Spacer()
                Text(modelInfo).foregroundColor(.secondary)
            }

            if let t = lastTimeMs {
                HStack {
                    Text("Last embed time:")
                    Spacer()
                    Text(String(format: "%.1f ms", t)).foregroundColor(.secondary)
                }
            }

            Toggle("Force Toy Embeddings", isOn: $useToy)
                .onChange(of: useToy) { v in
                    if v {
                        ModelManager.shared.registerEmbeddingProvider(ToyEmbeddingProvider())
                    } else {
                        ModelManager.shared.loadModelsIfNeeded()
                    }
                    embeddingDesc = ModelManager.shared.currentEmbeddingProviderDescription
                }

            HStack(spacing: 12) {
                Button("Reload Models") {
                    ModelManager.shared.loadModelsIfNeeded()
                    embeddingDesc = ModelManager.shared.currentEmbeddingProviderDescription
                    modelInfo = SettingsStore.shared.lastLoadedModelInfo ?? "None"
                }

                Button("Measure embed") {
                    let sample = "This is a short test sentence to measure embeddings."
                    let (timeMs, ok) = ModelManager.shared.measureEmbeddingTime(text: sample)
                    if ok { lastTimeMs = timeMs }
                }
            }

            Spacer()
        }
        .padding()
    }
}

struct SettingsDiagnosticsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsDiagnosticsView()
    }
}
