import Foundation
import AppIntents
import SmartActionsCore

@available(iOS 16.0, macOS 13.0, *)
struct LogNoteIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Note"

    @Parameter(title: "Note text")
    var noteText: String

    @Parameter(title: "Tags")
    var tags: String? // comma-separated for simplicity

    @Parameter(title: "Timestamp")
    var timestamp: Date?

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let tagArray = tags?.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
        let entry = NoteLogger.shared.log(noteText: noteText, tags: tagArray, timestamp: timestamp)
        return .result(value: entry.id.uuidString)
    }
}
