#!/usr/bin/env bash
# Quick local developer checks for the SmartActions package
# - runs swift build
# - runs swift test --parallel
# - optional: runs xcodebuild (commented by default)

set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

echo "Running swift build..."
swift build

echo
echo "Running swift test --parallel..."
swift test --parallel

# If you want to run an Xcode build (macOS only), uncomment the lines below.
# Note: Xcode project is not committed; prefer opening Package.swift in Xcode.
# echo
# echo "Running xcodebuild (example) — requires a checked-in .xcodeproj or opening Package.swift in Xcode"
# xcodebuild -project SmartActionsApp.xcodeproj -scheme SmartActionsApp -configuration Debug clean build CODE_SIGN_IDENTITY=\"\" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO -sdk macosx

echo
echo "All checks passed."
