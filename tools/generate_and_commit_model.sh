#!/bin/bash
set -euo pipefail

# Usage: tools/generate_and_commit_model.sh
# Generates a dummy SentenceEmbedder.mlmodel using the Python generator,
# places it in Resources/Models, commits it, and runs swift tests.

MODEL_DIR=Resources/Models
MODEL_PATH="$MODEL_DIR/SentenceEmbedder.mlmodel"

echo "Creating model directory: $MODEL_DIR"
mkdir -p "$MODEL_DIR"

echo "Running Python generator..."
python3 tools/generate_dummy_model.py --output "$MODEL_PATH"

if [ -f "$MODEL_PATH" ]; then
  echo "Model generated at $MODEL_PATH"
  git add "$MODEL_PATH"
  git commit -m "Add test SentenceEmbedder.mlmodel" || echo "No changes to commit or commit failed"
  echo "Running tests..."
  swift test --parallel
else
  echo "Model generation failed: $MODEL_PATH not found"
  exit 1
fi
