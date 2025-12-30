import Foundation

public class NoteLogger {
    public static let shared = NoteLogger()
    private init() {}

    public func log(noteText: String, tags: [String]?, timestamp: Date?) -> HistoryEntry {
        let entry = HistoryEntry(id: UUID(), intentType: "LogNote", inputPreview: String(noteText.prefix(200)), outputSummary: noteText, parametersJSON: "{}", createdAt: timestamp ?? Date())
        HistoryStore.shared.save(entry: entry)
        return entry
    }
}
