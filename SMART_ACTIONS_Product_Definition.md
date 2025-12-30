Smart Actions — Product Definition (Apple-style)

One-line summary

Smart Actions exposes a small set of on-device, intent-driven writing and communication helpers (Summarize, Extract Key Points, Rewrite Concise, Log Note) that run locally for fast, predictable results via Siri, Shortcuts, and Spotlight.

Scope and Restraint

Domain: Writing & communication
Action set (3–4):
- SummarizeTextIntent — produce brief/detailed summaries in paragraph or bullet formats
- ExtractKeyPointsIntent — extract and rank top N key points with confidence
- RewriteConciseIntent — rewrite text to be shorter while preserving meaning and entities
- LogNoteIntent (optional) — store short notes/reflections in encrypted local history

Intent Design (contract-first)

Each intent follows Apple’s App Intents expectations: clear verb, typed parameters, predictable output.

SummarizeTextIntent
- Parameters:
  - inputText: String (required)
  - style: SummaryStyle { brief, detailed } (default: brief)
  - format: OutputFormat { paragraph, bullets } (default: paragraph)
  - language: Locale? (optional)
- Output:
  - summary: String
  - wordCount: Int
  - truncated: Bool

ExtractKeyPointsIntent
- Parameters:
  - inputText: String (required)
  - maxPoints: Int (1..8, default 3)
  - minConfidence: ConfidenceThreshold { low, medium, high }
  - includeContext: Bool (default false)
- Output:
  - keyPoints: [ { text: String, score: Float, contextSnippet?: String } ]
  - truncated: Bool

RewriteConciseIntent
- Parameters:
  - inputText: String (required)
  - maxLength: Int? (optional)
  - tone: Tone { neutral, friendly, formal } (default: neutral)
  - preserveNamedEntities: Bool (default true)
- Output:
  - rewrittenText: String
  - reductionRatio: Float
  - preservedEntities: [String]

LogNoteIntent
- Parameters:
  - noteText: String
  - tags: [String]? (optional)
  - timestamp: Date? (default now)
  - visibility: Visibility { private, pinned }
- Output:
  - entryId: UUID
  - savedAt: Date
  - noteSummary: String

On-Device Intelligence (CoreML + Deterministic)

Approach:
- Use compact CoreML models for embedding, sentence ranking, classification, and a conservative seq2seq paraphrase model for rewrites.
- Combine ML outputs with deterministic logic for formatting, length enforcement, and entity preservation.
- Keep models quantized and low-memory; prefer CPU+Neural Engine.

Model candidates (examples):
- SentenceEmbedder.mlmodel (quantized)
- SentenceRanker.mlmodel
- ExtractorClassifier.mlmodel
- ParaphraseLite.mlmodel (constrained generation)

Failure modes & safety:
- Low confidence → return conservative output or explicit error code; do not hallucinate.
- Truncated inputs flagged; provide guidance to the user.

Privacy & Data Handling

- Default: local-only processing. No server calls for inference or storage by default.
- History: stored locally encrypted if user enables it. Retention options: Never / 7 days / 30 days / Forever.
- Deletion: per-entry delete + clear-all. Disabling history purges stored data.
- Telemetry: disabled by default; explicit opt-in required.

UX & System Integration

Minimal UI surfaces (SwiftUI):
- Run Action: enter/paste text, pick action and parameters, preview, run.
- History: list, search, view, re-run, delete, share.
- Settings: privacy toggles, retention, model info.

System integration:
- Siri via App Intents (sample phrases provided in intent definitions)
- Shortcuts automatically available for each intent
- Spotlight: index recent history
- Widgets: optional quick-run

Performance & Measurement

Metric: interaction steps and time-to-result. Measurement plan:
- Baseline: manual app flow (open → paste → select → run)
- Intent flow: Siri/shortcut (invoke → run)
- Measure average time-to-result across representative inputs.
- Expected outcome: ~40% reduction in steps/time for common tasks (defensible by explicit step counting and measurement).

Engineering Practices

- Layered architecture: Intent layer, Action logic, ML inference, Persistence, UI.
- Unit tests: intent parameter handling, action routing, privacy toggle behavior.
- OSLog for performance/error traces (no text payloads).
- CI: run unit tests and linters; include quick ML smoke tests.

Next deliverables

- Swift-like App Intents spec file (included)
- Minimal Xcode scaffold (optional)
- Model evaluation fixtures (optional)

Contact: Ready to generate the Swift intent spec and a one-page App Intents README or scaffold on request.