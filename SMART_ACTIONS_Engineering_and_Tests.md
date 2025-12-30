Smart Actions — Engineering Plan & Tests

Overview

This document outlines the recommended project structure, module boundaries, interfaces, unit tests, and CI guidance to meet Apple-level engineering expectations.

High-level architecture

- Intent Layer (AppIntents module)
  - Validates parameters, maps to Action layer, formats responses for the system
- Action Layer (Core business logic)
  - Pure Swift functions implementing summarization/extraction/rewriting logic using ML wrappers and deterministic rules
- ML Layer (Model wrappers)
  - CoreML model loaders, inference wrappers, caching, and version management
- Persistence Layer
  - Encrypted local store (Core Data with lightweight wrappers) for history entries
- UI Layer (SwiftUI)
  - RunActionView, HistoryView, SettingsView

Suggested file/module layout

- Sources/
  - Intents/
    - SummarizeTextIntent.swift
    - ExtractKeyPointsIntent.swift
    - RewriteConciseIntent.swift
    - LogNoteIntent.swift
  - Actions/
    - Summarizer.swift
    - Extractor.swift
    - Rewriter.swift
  - ML/
    - ModelManager.swift
    - SentenceEmbedderWrapper.swift
    - ParaphraseWrapper.swift
  - Persistence/
    - HistoryStore.swift
  - UI/
    - RunActionView.swift
    - HistoryView.swift
    - SettingsView.swift

Contracts & small "contract" summary

Inputs: typed intent parameters (strings, enums, ints). Maximum input size is enforced.
Outputs: typed structs (summary string, list of key points with scores, rewrite string)
Error modes: explicit error enums (e.g., .truncated, .lowConfidence, .modelUnavailable)

Edge cases to test

1) Empty input: return parameter validation error before ML call.
2) Oversize input: truncated flag true, partial output returned.
3) Low confidence: returns conservative output with error code.
4) History off: save attempts are no-ops and do not create files.
5) Model missing: falls back to heuristic-only summarizer.

Unit tests (suggested)

- Intent tests
  - Parameter parsing and defaulting for each intent
  - Intent -> action routing calls expected action methods
- Action tests
  - Summarizer: given fixture text, ranking order matches expected sentinel values
  - Extractor: returns top-N items respecting minConfidence
  - Rewriter: preserves named entities and respects maxLength
- Persistence tests
  - Save/fetch/delete behavior with history enabled and disabled
- ML wrappers
  - Mocked model outputs to test wrapper logic and thresholds

CI and fast checks

- CI jobs:
  - Run unit tests (fast)
  - Lint Swift (swiftlint)
  - Optional: run a small device/job that runs the CoreML smoke tests (can be gated)

Logging & observability

- Use OSLog with structured categories: performance, errors, model.
- Never log user text. Log only event ids and timing.

Developer ergonomics

- Provide local dev flags to run heuristics-only mode to iterate without model downloads.
- Provide a small set of deterministic fixtures (non-real user data) for local ML smoke tests.

This engineering plan is intentionally practical and minimal — sufficient to implement the product while demonstrating Apple-aligned engineering discipline.