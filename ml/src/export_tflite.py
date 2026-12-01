"""Convierte el modelo Keras a TFLite para usarlo en Flutter (tflite_flutter).

Uso:
    python src/export_tflite.py --copy-to-app

Se fija el batch a 1 para que el LSTM se convierta en el op nativo
UNIDIRECTIONAL_SEQUENCE_LSTM y NO necesite Flex/SELECT_TF_OPS en el móvil.
(Por eso el modelo NO usa capa Masking: rompe la fusión del LSTM.)
"""
import argparse
import shutil
import tempfile
from pathlib import Path

import tensorflow as tf

from config import KERAS_MODEL_PATH, TFLITE_MODEL_PATH, LABELS_PATH, SEQUENCE_LENGTH, NUM_FEATURES

APP_ASSETS = Path(__file__).resolve().parents[2] / "app" / "assets" / "models"


def to_mobile_model(trained):
    """Reconstruye la misma red con entrada [1, 30, 126] y LSTM desenrolladas."""
    inp = tf.keras.Input(shape=(SEQUENCE_LENGTH, NUM_FEATURES), batch_size=1)
    x = inp
    for layer in trained.layers:
        cfg = layer.get_config()
        if isinstance(layer, tf.keras.layers.LSTM):
            cfg["unroll"] = True
        x = layer.__class__.from_config(cfg)(x)
    mobile = tf.keras.Model(inp, x)
    mobile.set_weights(trained.get_weights())
    return mobile


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--copy-to-app", action="store_true", help="Copiar a app/assets/models")
    parser.add_argument("--fp16", action="store_true", help="Cuantización float16 (modelo más ligero)")
    args = parser.parse_args()

    trained = tf.keras.models.load_model(KERAS_MODEL_PATH)

    # Copia del modelo con batch fijo = 1 y LSTM "desenrollada" (unroll=True):
    # así TFLite solo usa ops nativos (sin Flex) y el teléfono puede ejecutarlo.
    # Los pesos son exactamente los mismos que los del modelo entrenado.
    model = to_mobile_model(trained)

    # Ruta estable: Keras -> SavedModel -> TFLite. (Convertir directo desde una
    # tf.function falla con Keras 3.x + TF 2.16: "missing attribute 'value'").
    with tempfile.TemporaryDirectory() as tmp:
        model.export(tmp, format="tf_saved_model")
        converter = tf.lite.TFLiteConverter.from_saved_model(tmp)
        converter.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS]
        if args.fp16:
            converter.optimizations = [tf.lite.Optimize.DEFAULT]
            converter.target_spec.supported_types = [tf.float16]
        tflite_model = converter.convert()

    TFLITE_MODEL_PATH.write_bytes(tflite_model)
    print(f"TFLite guardado en {TFLITE_MODEL_PATH} ({len(tflite_model) / 1024:.1f} KB)")

    if args.copy_to_app:
        APP_ASSETS.mkdir(parents=True, exist_ok=True)
        shutil.copy(TFLITE_MODEL_PATH, APP_ASSETS / TFLITE_MODEL_PATH.name)
        shutil.copy(LABELS_PATH, APP_ASSETS / LABELS_PATH.name)
        print(f"Copiado a {APP_ASSETS}")


if __name__ == "__main__":
    main()
