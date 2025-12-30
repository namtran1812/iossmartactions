import Foundation
import AppIntents
import SmartActionsCore

@available(iOS 16.0, macOS 13.0, *)
struct SummarizeTextIntent: AppIntent {
    static var title: LocalizedStringResource = "Summarize Text"

    @Parameter(title: "Text to summarize")
    var inputText: String

    @Parameter(title: "Style", default: "brief")
    var style: String

    @Parameter(title: "Format", default: "paragraph")
    var format: String

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let s = SummaryStyle(rawValue: style) ?? .brief
        let f = OutputFormat(rawValue: format) ?? .paragraph
        let summary = await Summarizer.shared.summarize(text: inputText, style: s, format: f)
        return .result(value: summary)
    }
}
