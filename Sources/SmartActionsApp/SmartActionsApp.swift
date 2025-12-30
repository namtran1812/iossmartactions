import SwiftUI
import SmartActionsCore
import os

@main
struct SmartActionsApp: App {
    init() {
        // Apply persisted settings to HistoryStore at startup
        let save = SettingsStore.shared.saveHistoryEnabled
        HistoryStore.shared.saveHistoryEnabled = save
        let retention = SettingsStore.shared.retentionPolicy
        // Optionally purge on startup
        if let cutoff = retention.cutoffDate() {
            let items = HistoryStore.shared.fetch(limit: 1000)
            for item in items where item.createdAt < cutoff {
                HistoryStore.shared.delete(id: item.id)
            }
        }

        // Try to load an on-device paraphrase CoreML model and register it if present.
        if let mlModel = CoreMLModels.loadModel(named: "ParaphraseLite") {
            let provider = CoreMLParaphraseProvider(model: mlModel)
            ModelManager.shared.registerParaphraseProvider(provider)
        }

        // Emit a simple structured log describing which model/provider was loaded (debug only)
        if SettingsStore.shared.debugLoggingEnabled {
            let logger = Logger(subsystem: "com.smartactions", category: "model")
            logger.log("Model at startup: \(ModelManager.shared.currentModelDescription)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RunActionView()
        }
    }
}