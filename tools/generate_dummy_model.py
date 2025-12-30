"""
Generate a trivial CoreML model that maps an input string 'text' to a constant 'paraphrase' string.

Requires: coremltools

Usage:
  python3 tools/generate_dummy_model.py --output Resources/Models/ParaphraseLite.mlmodel

This script creates a tiny mlmodel that accepts a string input named 'text' and returns a constant string.
"""
import argparse
try:
    import coremltools as ct
    import numpy as np
except Exception as e:
    print("coremltools is required. Install via: pip install coremltools")
    raise

def build_model(output_path: str):
    # We'll create a simple model using a NeuralNetwork that ignores input and returns a constant.
    # CoreML doesn't support raw string outputs easily; instead we create a model that maps to an 'int' class
    # and provide a mapping via metadata. For simplicity, create a model with a single input and single output float.

    # Build a simple Keras model that returns a constant
    try:
        from tensorflow import keras
        from tensorflow.keras import layers
    except Exception:
        print("TensorFlow is required to build the dummy model. Install via: pip install tensorflow")
        raise

    inp = keras.Input(shape=(1,), name='text')
    out = layers.Lambda(lambda x: x * 0 + 1.0, name='paraphrase')(inp)
    model = keras.Model(inputs=inp, outputs=out)

    # Convert to CoreML
    mlmodel = ct.convert(model, inputs=[ct.TensorType(name='text', shape=(1,))])
    mlmodel.short_description = 'Dummy paraphrase model'
    mlmodel.save(output_path)
    print(f"Saved dummy model to {output_path}")

if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--output', required=True, help='Output .mlmodel path')
    args = parser.parse_args()
    build_model(args.output)
