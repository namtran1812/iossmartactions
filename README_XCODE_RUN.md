# Running SmartActions in Xcode (recommended: SPM-first)

This repository is organized as a Swift Package with an executable SwiftUI app target `SmartActionsApp` and a library `SmartActionsCore`.

Preferred workflow (recommended)

1. Open Xcode 14.3+ or 15+.
2. In Xcode choose File → Open... and select this repository's `Package.swift` (or open the project folder). Xcode will treat this as a Swift package and show package targets in the navigator.
3. Choose the `SmartActionsApp` scheme and a simulator (e.g. iPhone 14). Press Cmd+R to build & run.
4. For SwiftUI previews, open any SwiftUI file (for example `RunActionView.swift`) and use the Canvas.

Command-line (build & tests)

```bash
cd /path/to/iossmartactions
swift build
swift test --parallel
```

Optional: checked-in Xcode project

By default I recommend the package-first flow. Hand-editing or checking in `.xcodeproj` files is brittle and easy to break. If you need a committed Xcode project (for a specific CI workflow or tooling), I can generate a fresh `.xcodeproj`/`.xcworkspace` and validate it with `xcodebuild` before committing. Options:

- I can create a checked-in `.xcodeproj` that contains a `SmartActionsCore` framework target and the `SmartActionsApp` app target. I will validate with the Xcode toolchain and ensure `xcodebuild` succeeds before committing.
- Alternatively, prefer `Package.swift` in Xcode (ephemeral workspace) — this requires no manual pbxproj maintenance and works well with Xcode's package integration.

If you want the checked-in Xcode project, reply: "Generate clean xcodeproj" and I'll create and validate it for you.
