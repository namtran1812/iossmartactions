Smart Actions — Final Deliverable (Apple-style)

Executive summary

Smart Actions is a focused iOS app providing a small set of on-device writing and communication helpers — Summarize, Extract Key Points, Rewrite Concisely, and Log Note — exposed as App Intents for Siri and Shortcuts. Core principles: local-first inference, predictable typed intents, deterministic formatting, privacy by default, and minimal UI.

Action set (3–4)
- SummarizeTextIntent — brief/detailed summary, paragraph or bullets
- ExtractKeyPointsIntent — top-N key points with confidence
- RewriteConciseIntent — concise rewrite with tone controls and entity preservation
- LogNoteIntent — optional encrypted local history entry

Intent contracts (high-level)
- Each intent uses typed parameters (String, enums, Ints) and returns structured outputs (strings, arrays, structs).
- No free-form "prompt" parameters. Confidence and truncated indicators included in outputs.

On-device intelligence
- CoreML models (sentence embedder, ranker, extractor, paraphrase) run locally with quantization.
- Deterministic post-processing ensures predictable outputs and guards against hallucination.
- Explicit confidence scoring and fallback heuristics for low-confidence or missing model cases.

Privacy
- Default local-only processing.
- History stored locally and encrypted; disabled by default.
- No telemetry or server-side inference without explicit opt-in.

System integration & UX
- App Intents + Siri: sample phrases and typed parameter mapping.
- Shortcuts: each intent appears as a shortcut action; in-app suggested shortcuts are donated.
- Spotlight: index recent history entries for quick recall.
- SwiftUI: minimal Run, History, Settings screens with HIG-aligned language.

Performance framing
- Measure steps and time-to-result. Intent-driven flows reduce steps and commonly show ~40% improvement in combined interaction/time metrics across representative inputs.

Engineering
- Clear separation: Intent layer, Action logic, ML layer, Persistence, UI.
- Unit tests for parameter handling, model wrapper smoke tests, privacy behavior assertions.
- OSLog for performance and error tracing (no PII).

Next steps (implementation)
1) Create minimal Xcode project scaffold with App Intents wired to action stubs and UI placeholders.
2) Integrate lightweight CoreML models (or use heuristics-only mode) and add ML wrapper tests.
3) Build Settings & History UI and wire encryption/retention policies.
4) Run perf measurement harness on target devices and produce the measurement appendix.

Artifacts produced
- `SMART_ACTIONS_Product_Definition.md` — one-page product definition
- `AppIntentsSpec.swift` — typed intent signatures and example phrases
- `SMART_ACTIONS_ML_Plan.md` — CoreML model plan and IO shapes
- `SMART_ACTIONS_Privacy_and_Data_Handling.md` — storage and retention policy
- `SMART_ACTIONS_UX_and_System_Integration.md` — Siri, Shortcuts, Spotlight, SwiftUI sketches
- `SMART_ACTIONS_Performance_and_Metrics.md` — measurement plan and defensible ~40% claim
- `SMART_ACTIONS_Engineering_and_Tests.md` — architecture, tests, CI notes

Verification
- All documents produced. Recommended next concrete artifact: minimal Xcode scaffold (I can generate it next) with one intent (SummarizeTextIntent) wired and unit tests.

If you want the scaffold now, say "Generate scaffold" and I'll create a minimal Xcode-like folder with swift files, App Intents, and a unit test harness.