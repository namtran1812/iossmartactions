import Foundation
import AppIntents
import SmartActionsCore

@available(iOS 16.0, macOS 13.0, *)
struct ExtractKeyPointsIntent: AppIntent {
    static var title: LocalizedStringResource = "Extract Key Points"

    @Parameter(title: "Text to extract")
    var inputText: String

    @Parameter(title: "Max points", default: 3)
    var maxPoints: Int

    @Parameter(title: "Include context", default: false)
    var includeContext: Bool

    func perform() async throws -> some IntentResult & ReturnsValue<[String]> {
        let points = Extractor.shared.extractKeyPoints(text: inputText, maxPoints: maxPoints, includeContext: includeContext)
        let strings = points.map { $0.text }
        return .result(value: strings)
    }
}
