Smart Actions — MMR tuning

Where to find the setting

- In the app: Settings → Developer → "MMR lambda"
- In development: also available in SwiftUI previews and the browser preview at `tools/ui_preview.html`

Preset mapping (per-request)

- Focused: lambda = 1.0 (favor relevance)
- Balanced: lambda = 0.7 (default)
- Diverse: lambda = 0.0 (favor diversity)

Notes

- Higher lambda prioritizes sentences that are most similar to the document embedding (relevance).
- Lower lambda encourages diversity by penalizing similarity to already-selected sentences.
- Use the per-request presets in the main composer to tune behavior per summary without changing global settings.
