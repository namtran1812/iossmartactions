Smart Actions — Privacy & Data Handling

Principles

- Local-first by default: inference and storage occur on-device unless the user explicitly opts in to cloud sync.
- Minimization: only store what is necessary for history/UX (note text, metadata, small summary). No raw text is uploaded without explicit consent.
- Control: user can disable history, configure retention, and delete individual entries or all data.
- Transparency: settings clearly explain what is stored and why.

Storage model

- Storage engine: encrypted SQLite (Core Data with NSFileProtectionComplete where available).
- Stored fields per HistoryEntry:
  - id: UUID
  - intentType: String (e.g., SummarizeTextIntent)
  - inputPreview: String (e.g., first 200 chars; optional, user-configurable)
  - outputSummary: String (the result that user sees)
  - parameters: JSON (typed parameters)
  - createdAt: Date
  - tags: [String]

- Encryption: use Apple Data Protection with a key stored in Keychain when needed. Database file has NSFileProtectionComplete.

History controls

- Toggle: "Save history" (On/Off). Default: Off.
- Retention: Never / 7 days / 30 days / Forever. Automatic purging runs at app idle or next launch.
- Per-entry actions: delete, share (shares only the output by default unless user explicitly includes input).
- Export: user can export history as a local file; export warns that exported file is not encrypted by the app.

Privacy UX

- Settings screen explains default local-only inference.
- During onboarding, show a brief privacy card indicating: "By default, Smart Actions processes everything on your device and does not send text to any server." Provide an opt-in link if user wants cloud backup.
- If user enables cloud sync: show an explicit consent screen describing what and how (e.g., encrypted backup to iCloud). No use for server-side training is permitted without separate consent.

APIs for developers & testing

- Persistence manager (Swift-like):
  - func save(entry: HistoryEntry) throws
  - func fetch(limit: Int, offset: Int) -> [HistoryEntry]
  - func delete(entryId: UUID) throws
  - func clearAll() throws
  - func setRetention(policy: RetentionPolicy) throws

- Tests: include tests verifying that when "Save history" is Off, save calls are no-ops and no files created.

Telemetry & Crash Reports

- Analytics and crash reporting disabled by default.
- If enabled, only send event identifiers and aggregated performance data (latency buckets). Never send text content. Explicit opt-in required and reversible.

Regulatory considerations

- Comply with local data protection laws; provide a simple in-app flow to export and delete data.

User-facing privacy language (example)

- Short copy for Settings: "Smart Actions keeps your text on your device. History is saved only if you turn it on. You can delete individual entries or clear everything at any time."

This document should be implemented alongside unit tests and UI copy that make the controls and trade-offs explicit to users.