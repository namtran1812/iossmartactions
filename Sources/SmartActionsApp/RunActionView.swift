import SwiftUI
import SmartActionsCore

struct RunActionView: View {
    @State private var inputText: String = ""
    @State private var style: SummaryStyle = .brief
    @State private var format: OutputFormat = .paragraph
    @State private var output: String = ""
    @State private var isProcessing: Bool = false
    @State private var mmrPreset: Int = 1 // 0=Focused(1.0),1=Balanced(0.7),2=Diverse(0.0)

    init(sampleText: String? = nil) {
        if let s = sampleText {
            _inputText = State(initialValue: s)
        }
    }

    var body: some View {
        NavigationView {
            VStack {
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $inputText)
                        .frame(height: 200)
                        .border(Color.secondary)
                        .accessibilityIdentifier("inputTextEditor")
                        .padding()

                    if inputText.isEmpty {
                        Text("Enter text to summarize...")
                            .foregroundColor(.secondary)
                            .padding(12)
                            .accessibilityHidden(true)
                    }
                }

                Picker("Style", selection: $style) {
                    Text("Brief").tag(SummaryStyle.brief)
                    Text("Detailed").tag(SummaryStyle.detailed)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding([.leading, .trailing])

                Picker("Format", selection: $format) {
                    Text("Paragraph").tag(OutputFormat.paragraph)
                    Text("Bullets").tag(OutputFormat.bullets)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()

                Picker("MMR", selection: $mmrPreset) {
                    Text("Focused").tag(0)
                    Text("Balanced").tag(1)
                    Text("Diverse").tag(2)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding([.leading, .trailing, .bottom])
                .accessibilityIdentifier("mmrPresetPicker")

                // Display the active preset name and numeric lambda for clarity
                HStack {
                    Text("MMR:")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    Text(presetLabel())
                        .font(.footnote)
                        .accessibilityIdentifier("selectedMmrPreset")
                        .accessibilityLabel("Selected MMR preset")
                        .accessibilityValue(Text(String(format: "%.2f", presetLambda())))
                }

                Button(action: runSummarize) {
                    if isProcessing {
                        ProgressView()
                    } else {
                        Text("Summarize")
                            .bold()
                    }
                }
                .buttonStyle(.bordered)
                .padding()
                .accessibilityIdentifier("summarizeButton")

                HStack {
                    Button("Save") {
                        saveCurrentResult()
                    }
                    .disabled(output.isEmpty)

                    NavigationLink("Settings", destination: SettingsView())
                }
                .padding()

                ScrollView {
                    Text(output)
                        .padding()
                        .accessibilityIdentifier("outputText")
                }

                Spacer()
            }
            .navigationTitle("Smart Actions")
        }
    }

    func runSummarize() {
        isProcessing = true
        Task {
            defer { isProcessing = false }
            let lambda: Float? = {
                switch mmrPreset {
                case 0: return 1.0
                case 1: return 0.7
                case 2: return 0.0
                default: return nil
                }
            }()

            let result = await Summarizer.shared.summarize(text: inputText, style: style, format: format, lambda: lambda)
            output = result
        }
    }

    func saveCurrentResult() {
        guard !output.isEmpty else { return }
        let params = ["style": style.rawValue, "format": format.rawValue]
        let parametersJSON: String
        if let data = try? JSONEncoder().encode(params), let s = String(data: data, encoding: .utf8) {
            parametersJSON = s
        } else {
            parametersJSON = "{}"
        }

        let entry = HistoryEntry(id: UUID(), intentType: "SummarizeText", inputPreview: String(inputText.prefix(200)), outputSummary: output, parametersJSON: parametersJSON, createdAt: Date())
        HistoryStore.shared.save(entry: entry)
    }

    // Helper to map preset index to a label
    private func presetLabel() -> String {
        switch mmrPreset {
        case 0: return "Focused (1.00)"
        case 1: return "Balanced (0.70)"
        case 2: return "Diverse (0.00)"
        default: return "Balanced"
        }
    }

    private func presetLambda() -> Float {
        switch mmrPreset {
        case 0: return 1.0
        case 1: return 0.7
        case 2: return 0.0
        default: return 0.7
        }
    }
}

#if DEBUG
struct RunActionView_Previews: PreviewProvider {
    static var previews: some View {
        RunActionView(sampleText: "This is sentence one. This is sentence two. Apple releases new iPhone. The local bakery sold fresh bread.")
    }
}
#endif