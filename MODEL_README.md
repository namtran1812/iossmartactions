# On-device embedding model (recommended workflow)

This project is designed to accept an on-device sentence embedding model called `SentenceEmbedder` (Core ML). The codebase contains a `CoreMLEmbeddingProvider` which expects a model that:

- accepts a single string input named `text` (Type: String) and
- returns an `embedding` output as an MLMultiArray of floats (1-D)

Recommended model family
- `sentence-transformers/all-MiniLM-L6-v2` (Hugging Face). It's small and provides good embeddings for semantic similarity and retrieval.

Conversion approach (high level)
1. Use Python + transformers to load a sentence-transformers model.
2. Use `onnx` or `torch` export to convert to a backend supported by `coremltools`.
3. Use `coremltools.convert(...)` to produce a `.mlmodel` and optionally compile it with `coremltools.utils.save_spec` / `MLModel.compileModel`.

See `tools/convert_to_coreml.py` for a runnable helper script with exact commands and environment suggestions.

Developer workflow
1. Run the conversion script locally (it will download the HF model). Example environment setup:

   python -m venv .venv
   source .venv/bin/activate
   pip install -U pip
   pip install transformers torch coremltools onnx onnxruntime

2. Run the converter:

   python tools/convert_to_coreml.py --hf-model sentence-transformers/all-MiniLM-L6-v2 --out Resources/Models/SentenceEmbedder.mlmodel

3. Commit `Resources/Models/SentenceEmbedder.mlmodel` (or `SentenceEmbedder.mlmodelc`) into the repo. Model files can be large; consider using Git LFS.

4. The app's `ModelManager` will automatically detect and use `SentenceEmbedder` if present.

Security & privacy
- Converting and bundling an on-device model keeps data private (no network calls). Be mindful of licensing for the model you use.
# Model README

This file describes how to generate and add a test SentenceEmbedder CoreML model for local development and CI.

Local generation (recommended for testing)

1. Install dependencies (macOS, Python 3.8+):

```bash
python3 -m pip install coremltools tensorflow numpy
```

2. Generate a test model (creates `Resources/Models/SentenceEmbedder.mlmodel`):

```bash
python3 tools/generate_dummy_model.py --output Resources/Models/SentenceEmbedder.mlmodel
```

3. (Optional) Compile and test locally:

```bash
swift tools/check_model.swift Resources/Models/SentenceEmbedder.mlmodel
swift test --parallel
```

4. Commit the model (if you want CI to run with it):

```bash
git add Resources/Models/SentenceEmbedder.mlmodel
git commit -m "Add test SentenceEmbedder.mlmodel"
git push
```

CI approach (avoid committing binaries)

- Upload the produced `.mlmodel` to a private storage location (S3, GitHub Release asset, etc.).
- Add a repository secret `TEST_EMBEDDER_URL` containing a time-limited URL or private download link.
- Our GitHub Actions workflow will download the model to `Resources/Models` and run a quick sanity check before running tests.

PR checklist for maintainers

- If a PR modifies the embedder model path or model schema, ensure the CI `check_model.swift` test still passes.
- If you intentionally change the model's input/output names, update `CoreMLEmbeddingProvider.swift` to match and document the change.
- Prefer CI-based fetching for private or large models; only commit tiny test artifacts if necessary.
