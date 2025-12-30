// AppIntentsSpec.swift
// Swift-like spec for Smart Actions App Intents

import Foundation
import AppIntents

// Enums for typed parameters
enum SummaryStyle: String, Codable {
    case brief
    case detailed
}

enum OutputFormat: String, Codable {
    case paragraph
    case bullets
}

enum ConfidenceThreshold: String, Codable {
    case low
    case medium
    case high
}

enum Tone: String, Codable {
    case neutral
    case friendly
    case formal
}

enum Visibility: String, Codable {
    case `private`
    case pinned
}

// MARK: - SummarizeTextIntent
struct SummarizeTextIntent: AppIntent {
    static var title: LocalizedStringResource = "Summarize Text"

    @Parameter(title: "Text to summarize")
    var inputText: String

    @Parameter(title: "Style")
    var style: SummaryStyle = .brief

    @Parameter(title: "Format")
    var format: OutputFormat = .paragraph

    @Parameter(title: "Language", default: nil)
    var language: Locale?

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        // Implementation: run sentence ranking, assemble summary deterministically
        // Return summary string (or error code on low confidence)
        return .result(value: "")
    }
}

// MARK: - ExtractKeyPointsIntent
struct ExtractKeyPointsIntent: AppIntent {
    static var title: LocalizedStringResource = "Extract Key Points"

    @Parameter(title: "Text to extract")
    var inputText: String

    @Parameter(title: "Max points")
    var maxPoints: Int = 3

    @Parameter(title: "Min confidence")
    var minConfidence: ConfidenceThreshold = .medium

    @Parameter(title: "Include context")
    var includeContext: Bool = false

    func perform() async throws -> some IntentResult & ReturnsValue<[String]> {
        // Implementation: embedding -> rank -> threshold -> format
        return .result(value: [])
    }
}

// MARK: - RewriteConciseIntent
struct RewriteConciseIntent: AppIntent {
    static var title: LocalizedStringResource = "Rewrite Concisely"

    @Parameter(title: "Text to rewrite")
    var inputText: String

    @Parameter(title: "Max length (words)")
    var maxLength: Int?

    @Parameter(title: "Tone")
    var tone: Tone = .neutral

    @Parameter(title: "Preserve named entities")
    var preserveNamedEntities: Bool = true

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        // Implementation: paraphrase model -> entity preservation -> length enforcement
        return .result(value: "")
    }
}

// MARK: - LogNoteIntent
struct LogNoteIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Note"

    @Parameter(title: "Note text")
    var noteText: String

    @Parameter(title: "Tags")
    var tags: [String]?

    @Parameter(title: "Timestamp")
    var timestamp: Date? = nil

    @Parameter(title: "Visibility")
    var visibility: Visibility = .private

    func perform() async throws -> some IntentResult & ReturnsValue<UUID> {
        // Implementation: persist encrypted locally and return entry id
        return .result(value: UUID())
    }
}

// Example suggested Siri phrases (for Info.plist or intent registration):
// "Summarize this text briefly"
// "Extract key points from the last message"
// "Make this paragraph shorter and friendlier"
// "Log a quick note: [note]"

// Note: This file is a design spec. Implementations must include parameter validation,
// confidence handling, truncation flags, and non-hallucination fallbacks as described in the product definition.