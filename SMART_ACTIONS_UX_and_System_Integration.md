Smart Actions — UX & System Integration

Goal

Provide a minimal, HIG-aligned UX and a clear integration plan with Siri, Shortcuts, and Spotlight so Smart Actions feels native, discoverable, and privacy-preserving.

Key surfaces

1) Run Action
- Purpose: allow quick paste/enter and run an action with parameter pickers
- Elements:
  - Text entry (multi-line) with clear placeholder
  - Action selector (Summarize / Extract / Rewrite / Log)
  - Parameter controls (summary style, bullets toggle, tone picker, max points)
  - Preview pane (shows generated result before saving/sharing)
  - Run button, Share, Save (if history enabled)

2) History
- Chronological list with search
- Each row: intent icon, short summary, timestamp, chevron
- Actions on row: Re-run, Share, Delete
- Spotlight indexed entries (Core Spotlight) for quick recall

3) Settings
- Privacy: Save history toggle, retention policy, export/clear data
- Models: model version, download larger/smaller model toggle
- About: short privacy statement

Siri & App Intents

- Implement the App Intents defined in `AppIntentsSpec.swift`.
- Provide sample phrases and parameter mappings in Info.plist for each intent.
- Examples (user utterances):
  - "Summarize this article briefly"
  - "Extract five key points from the last message"
  - "Rewrite this to be shorter and friendlier"
  - "Log a quick note: follow up with Sarah"

Shortcuts

- Once App Intents are available, each becomes a Shortcut action.
- Provide suggested shortcuts in-app based on frequency (e.g., "Summarize last clipboard"), and a Quick Action widget for the last-used intent.

Spotlight integration

- Index recent history entries with Core Spotlight using a small content snippet and intent metadata.
- When the user taps a Spotlight result, deep link into the app with the intent parameters and optionally re-run the action.

Accessibility & Localization

- Localize all UI labels and Siri phrases.
- Support Dynamic Type and VoiceOver for all screens.

HIG notes

- Use native controls, compact layouts, and clear, short system-style labels.
- Avoid marketing language about "AI" in core UI; prefer "On-device processing" and "Summary".

Developer hooks

- Deep links: universal link scheme that encodes intent + parameters for re-run/sharing.
- Shortcuts donation: donate common actions to Siri suggestions for quick access.

Implementation sketch

- SwiftUI views for RunActionView, HistoryView, and SettingsView.
- App Intents implemented in a separate Intent module that calls into the Action layer.
- Use Core Spotlight for indexing and NSUserActivity for donating activity states.

This document pairs with the `AppIntentsSpec.swift` and `SMART_ACTIONS_Product_Definition.md` files to form a complete integration approach.