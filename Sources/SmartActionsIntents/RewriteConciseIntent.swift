import Foundation
import AppIntents
import SmartActionsCore

@available(iOS 16.0, macOS 13.0, *)
struct RewriteConciseIntent: AppIntent {
    static var title: LocalizedStringResource = "Rewrite Concisely"

    @Parameter(title: "Text to rewrite")
    var inputText: String

    @Parameter(title: "Max length (words)")
    var maxLength: Int?

    @Parameter(title: "Tone", default: "neutral")
    var tone: String

    @Parameter(title: "Preserve named entities", default: true)
    var preserveNamedEntities: Bool

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let out = Rewriter.shared.rewriteConcise(text: inputText, maxLength: maxLength, tone: tone, preserveEntities: preserveNamedEntities)
        return .result(value: out)
    }
}
