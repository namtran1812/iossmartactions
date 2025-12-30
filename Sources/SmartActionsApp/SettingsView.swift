import SwiftUI
import SmartActionsCore

/// Clean SettingsView implementation (single-file replacement).
struct SettingsView: View {
    @State private var saveHistory: Bool = SettingsStore.shared.saveHistoryEnabled
    @State private var retention: RetentionPolicy = SettingsStore.shared.retentionPolicy
    @State private var debugLogging: Bool = SettingsStore.shared.debugLoggingEnabled
    @State private var mmrLambda: Float = SettingsStore.shared.mmrLambda
    @State private var showingMMRHelp: Bool = false
    @State private var showingDiagnostics: Bool = false

    @State private var sampleText: String = "Apple releases a new iPhone with a faster chip. The local bakery sold fresh bread today. Developers discuss Swift evolution at the conference. A new cafe opened near downtown with great coffee."
    @State private var sampleFocused: String = ""
    @State private var sampleDiverse: String = ""

    var body: some View {
        NavigationView {
            Form {
                Toggle(isOn: $saveHistory) {
                    Text("Save history")
                }
                .onChange(of: saveHistory) { newValue in
                    SettingsStore.shared.saveHistoryEnabled = newValue
                    HistoryStore.shared.saveHistoryEnabled = newValue
                }

                Picker("Retention", selection: $retention) {
                    ForEach(RetentionPolicy.allCases, id: \.self) { p in
                        Text(displayName(for: p)).tag(p)
                    }
                }
                .onChange(of: retention) { newPolicy in
                    SettingsStore.shared.retentionPolicy = newPolicy
                    if let cutoff = newPolicy.cutoffDate() {
                        purgeOlderThan(cutoff)
                    }
                }

                Section(header: Text("Model")) {
                    HStack {
                        Text("Active model:")
                        Spacer()
                        Text(ModelManager.shared.currentModelDescription)
                            .foregroundColor(.secondary)
                    }

                    Button("Unload model (debug)") {
                        ModelManager.shared.unregisterParaphraseProvider()
                        SettingsStore.shared.lastLoadedModelInfo = ModelManager.shared.currentModelDescription
                    }
                    .foregroundColor(.red)
                }

                Section(header: Text("Developer")) {
                    Toggle(isOn: $debugLogging) {
                        Text("Enable verbose logging")
                    }
                    .onChange(of: debugLogging) { newValue in
                        SettingsStore.shared.debugLoggingEnabled = newValue
                    }

                    VStack(alignment: .leading) {
                        Text("MMR lambda: \(String(format: "%.2f", mmrLambda))")
                        Slider(value: Binding(get: { Double(mmrLambda) }, set: { mmrLambda = Float($0) }), in: 0.0...1.0)
                            .onChange(of: mmrLambda) { newValue in
                                SettingsStore.shared.mmrLambda = newValue
                            }
                            .accessibilityLabel("MMR lambda")
                            .accessibilityValue(Text(String(format: "%.2f", mmrLambda)))
                            .accessibilityHint("Adjust to favor relevance (higher) or diversity (lower)")
                            .accessibilityIdentifier("mmrLambdaSlider")

                        Text("Higher values favor relevance (Focused); lower values favor diversity (Diverse).")
                            .font(.footnote)
                            .foregroundColor(.secondary)

                        Button(action: { showingMMRHelp = true }) {
                            Text("What is MMR?")
                        }
                        .accessibilityLabel("What is MMR")
                        .accessibilityHint("Opens a help sheet that explains Maximal Marginal Relevance and presets")
                        .padding(.top, 6)

                        Button(action: { showingDiagnostics = true }) {
                            Text("Model diagnostics")
                        }
                        .padding(.top, 6)
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingMMRHelp) {
                NavigationView {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("What is MMR (Maximal Marginal Relevance)")
                                .font(.title2)
                                .bold()

                            Text("MMR balances relevance and diversity when choosing sentences for extractive summaries. Higher lambda favors sentences that closely match the document embedding (relevance). Lower lambda promotes diversity by penalizing sentences similar to already-selected ones. Use the Focused/Balanced/Diverse presets in the composer or adjust this slider to tune behavior.")

                            Text("Preset mapping:\n- Focused: lambda = 1.0 (favor relevance)\n- Balanced: lambda = 0.7 (default)\n- Diverse: lambda = 0.0 (favor diversity)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                            Divider()

                            Text("Example — Focused vs Diverse")
                                .font(.headline)

                            Text("Sample text:")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text(sampleText)

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Focused (lambda = 1.0):")
                                    .font(.subheadline)
                                    .bold()
                                    Text(sampleFocused.isEmpty ? "(computing...)" : sampleFocused)
                                    .padding(6)
                                    .background(Color(red: 0.96, green: 0.96, blue: 0.96))
                                    .cornerRadius(6)
                                        .accessibilityLabel("Focused example")
                                        .accessibilityValue(sampleFocused.isEmpty ? "computing" : sampleFocused)

                                Text("Diverse (lambda = 0.0):")
                                    .font(.subheadline)
                                    .bold()
                                Text(sampleDiverse.isEmpty ? "(computing...)" : sampleDiverse)
                                    .padding(6)
                                    .background(Color(red: 0.96, green: 0.96, blue: 0.96))
                                    .cornerRadius(6)
                                    .accessibilityLabel("Diverse example")
                                    .accessibilityValue(sampleDiverse.isEmpty ? "computing" : sampleDiverse)
                            }
                        }
                        .padding()
                    }
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { showingMMRHelp = false }
                        }
                    }
                    .onAppear {
                        // Use SettingsViewModel to compute examples (debounced + cancellable)
                        sampleFocused = ""
                        sampleDiverse = ""
                        Task {
                            if let ex = await SettingsViewModel.shared.computeExamples(sampleText: sampleText) {
                                await MainActor.run {
                                    sampleFocused = ex.focused
                                    sampleDiverse = ex.diverse
                                }
                            }
                        }
                    }
                    .onDisappear {
                        Task { await SettingsViewModel.shared.cancel() }
                    }
                }
            }
            .sheet(isPresented: $showingDiagnostics) {
                SettingsDiagnosticsView()
            }
        }
    }

    func purgeOlderThan(_ cutoff: Date) {
        let items = HistoryStore.shared.fetch(limit: 1000)
        for item in items where item.createdAt < cutoff {
            HistoryStore.shared.delete(id: item.id)
        }
    }

    func displayName(for policy: RetentionPolicy) -> String {
        switch policy {
        case .never: return "Never"
        case .sevenDays: return "7 days"
        case .thirtyDays: return "30 days"
        case .forever: return "Forever"
        }
    }
}

#if DEBUG
struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        // Provide preview values so the UI shows realistic state
        SettingsView()
            .environment(\.sizeCategory, .medium)
            .previewLayout(.sizeThatFits)
            .padding()
            .frame(width: 400)
    }
}
#endif