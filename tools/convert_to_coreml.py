#!/usr/bin/env python3
"""
Helper: convert a Hugging Face sentence-transformers model to Core ML.

This script is intended for local use. It downloads a HF sentence-transformers model,
builds a simple ONNX/torch export, and converts to Core ML using coremltools.

Requirements:
  pip install transformers torch coremltools onnx onnxruntime

Usage:
  python tools/convert_to_coreml.py --hf-model sentence-transformers/all-MiniLM-L6-v2 --out Resources/Models/SentenceEmbedder.mlmodel

Notes:
 - This is a minimal example. Depending on the model backbone, you may need to adjust tokenization and tracing.
 - Recommended to run on a machine with enough RAM. The conversion may take time.
"""
import argparse
import pathlib
import sys

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--hf-model", required=True, help="Hugging Face model id to convert")
    parser.add_argument("--out", required=True, help="Output .mlmodel path")
    args = parser.parse_args()

    hf_model = args.hf_model
    out = pathlib.Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)

    print(f"Converting {hf_model} -> {out}")

    try:
        from transformers import AutoTokenizer, AutoModel
        import torch
        import coremltools as ct
    except Exception as e:
        print("Missing packages. Please install: transformers torch coremltools onnx onnxruntime")
        sys.exit(1)

    print("Loading model and tokenizer from Hugging Face (this may take a while)")
    tokenizer = AutoTokenizer.from_pretrained(hf_model)
    model = AutoModel.from_pretrained(hf_model)
    model.eval()

    # Create a simple wrapper that returns the pooled_output or mean pooling
    class EmbedModelWrapper(torch.nn.Module):
        def __init__(self, m):
            super().__init__()
            self.m = m

        def forward(self, input_ids, attention_mask):
            # Convert incoming int32 tokens to int64 which the HF model expects
            if input_ids.dtype != torch.int64:
                input_ids = input_ids.to(torch.int64)
            if attention_mask.dtype != torch.int64:
                attention_mask = attention_mask.to(torch.int64)

            outputs = self.m(input_ids=input_ids, attention_mask=attention_mask, return_dict=True)
            # mean pool over tokens (simple, compatible with many models)
            last = outputs.last_hidden_state
            mask = attention_mask.unsqueeze(-1).to(last.dtype)
            summed = (last * mask).sum(1)
            counts = mask.sum(1).clamp(min=1)
            mean_pooled = summed / counts
            # return the mean pooled vector
            return mean_pooled

    wrapper = EmbedModelWrapper(model)

    # Build dummy inputs
    sample_text = "This is a sample sentence for conversion."
    inputs = tokenizer(sample_text, return_tensors="pt")

    # Convert tokenizer outputs to int32 for tracing (coremltools supports int32, not int64)
    inputs["input_ids"] = inputs["input_ids"].to(torch.int32)
    inputs["attention_mask"] = inputs["attention_mask"].to(torch.int32)

    # Trace / script the model with int32 inputs (wrapper will cast to int64 internally)
    with torch.no_grad():
        traced = torch.jit.trace(wrapper, (inputs["input_ids"], inputs["attention_mask"]))

    print("Converting to Core ML spec...")
    # Convert using coremltools
    example_input = {
        "input_ids": inputs["input_ids"],
        "attention_mask": inputs["attention_mask"],
    }

    import numpy as np

    mlmodel = ct.convert(
        traced,
        inputs=[
            ct.TensorType(name="input_ids", shape=tuple(inputs["input_ids"].shape), dtype=np.int32),
            ct.TensorType(name="attention_mask", shape=tuple(inputs["attention_mask"].shape), dtype=np.int32),
        ],
        convert_to="neuralnetwork",
    )

    # Wrap the Core ML model with a simple string->tokens preprocessing stage is outside scope.
    # For now we save the model as-is and the iOS-side code should handle tokenization before calling the model.
    print(f"Saving .mlmodel to {out}")
    mlmodel.save(str(out))
    print("Done. You may want to compile the model with MLModel.compileModel() before bundling.")

if __name__ == "__main__":
    main()
