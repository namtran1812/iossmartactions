Smart Actions — On-Device ML Plan

Purpose

This document specifies the on-device ML architecture and practical details for the Smart Actions app. It maps model responsibilities to the App Intents (Summarize, Extract Key Points, Rewrite Concise) and specifies input/output shapes, confidence semantics, fallback behaviors, and deployment/testing guidance for CoreML models.

Design principles

- All core inference runs on-device (CPU+Neural Engine) by default.
- Keep models small and quantized; prefer deterministic post-processing to limit hallucination.
- Explicit confidence scores for every model output; never return generative text when confidence below thresholds.
- Trim inputs above safe limits and surface a `truncated` flag to the intents.

Model inventory

1) SentenceEmbedder.mlmodel
- Purpose: Map sentences to fixed-size embeddings for ranking/clustering.
- Input: tokenized sentence (string), or list-of-strings via batching.
- Output: Float32[embeddingDim] (e.g., 256-dim) + L2-normalized flag
- Runtime: CPU/ANE; quantized to 8-bit where possible

2) SentenceRanker.mlmodel
- Purpose: Score sentences for summary relevance
- Input: sentence embedding (Float32[256]) + document-level features (position, length)
- Output: score Float32 (0..1) + confidence Float32
- Notes: Deterministic combination of ranker score + heuristic boosts (e.g., title sentences)

3) ExtractorClassifier.mlmodel
- Purpose: Classify sentences/phrases as candidate key-point labels
- Input: sentence embedding + shallow features
- Output: probability vector (multi-class or multi-label), per-class confidence
- Notes: Use thresholding mapped from `ConfidenceThreshold` parameter

4) ParaphraseLite.mlmodel
- Purpose: Constrained seq2seq for concise rewrites
- Input: source text (clamped to N tokens), tone embedding, max output length parameter
- Output: candidate rewrite + confidence/score
- Safety: Post-checks of named entities and length enforcement; if confidence < threshold, return conservative rewrite or message

Model IO and limits

- Max input document size: 2048 tokens (recommendation). If input > limit → apply chunk selection:
  - For Summarize: rank sentences via SentenceRanker and use top-K sentences for full summarization.
  - For ExtractKeyPoints: use clustering to find representative sentences.
  - For Rewrite: operate on a single paragraph or user-selected text; return `truncated=true` if input clipped.

Confidence semantics & thresholds

- All models return a `score` (0..1) and optional `confidence` metric.
- Default thresholds (configurable per model):
  - low: 0.25
  - medium: 0.5
  - high: 0.75
- Mapping: `ConfidenceThreshold.low` → accept outputs >= 0.25; `medium` → >= 0.5; `high` → >= 0.75
- When model scores < threshold: do not fabricate; either return fewer key points, an abbreviated summary, or a standard error response.

Deterministic post-processing

- Formatting: bullets vs paragraph constructed with deterministic templates.
- Length enforcement: trim sentences or collapse clauses via heuristic rules; do not invent new content.
- Entity preservation: use NLTagger to detect named entities and force-preserve them in rewrites.
- Sorting: key points sorted by score descending.

Performance & resource guidance

- Target inference times (on recent iPhone hardware):
  - Sentence embedding: < 50ms per sentence (batching recommended)
  - Sentence ranking: < 10ms per sentence
  - ParaphraseLite (short paragraphs): 100–300ms depending on model size
- Memory: aim for models < 20–30MB each when quantized.
- Use Core ML model metadata to expose model version and fingerprint to Settings.

Model delivery & updates

- Ship a conservative default model bundled with the app.
- Support in-app optional model downloads (smaller/large) with explicit user consent and clear privacy explanation.

Testing strategy

- Unit tests: model wrapper tests with deterministic fixtures to validate ranking/order and IO shapes.
- Smoke tests: small corpus to ensure paraphrase outputs preserve named entities and respect max length.
- Performance tests: measure latency on device matrix (older and recent iPhones), log via OSLog (no PII).

Failure modes & UX

- Low confidence: UI shows "Result may be incomplete" with action to re-run on smaller input.
- Too-large input: return `truncated=true` and show "Input too long, summarizing top sections" in preview.
- Model mismatch: if a model fails to load, fall back to heuristic-only processing (sentence-first/lead-paragraph summary) and surface a setting for model status.

Privacy & Data handling (ML-specific)

- Models run locally; no text is sent to servers for inference by default.
- Model downloads are optional and clearly labeled as local-only models.
- Any evaluation fixtures used in CI must not contain real user text.

Appendix: Minimal interface sketches

- Model wrapper API (Swift-like):
  - func embed(sentences: [String]) throws -> [[Float]]
  - func rank(sentences: [String], embeddings: [[Float]]) throws -> [Float]
  - func paraphrase(text: String, tone: Tone, maxLen: Int?) throws -> (text: String, score: Float)

This ML plan is intentionally conservative and Apple-aligned: small models, deterministic fallbacks, explicit confidence semantics, and local-only processing.