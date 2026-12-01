"""Configuración compartida del pipeline de ML.

IMPORTANTE: estos valores DEBEN coincidir con los de la app Flutter
(lib/core/constants/ml_constants.dart). Si cambias uno, cambia el otro.
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "data"
MODELS_DIR = ROOT / "models"

# Señas sugeridas (las que graba collect_data.py si no eliges ninguna).
# El modelo se entrena SOLO con las que tengan grabaciones en data/,
# así que puedes grabar únicamente las palabras que quieras.
ACTIONS = [
    "hola",
    "gracias",
    "por_favor",
    "si",
    "no",
    "ayuda",
    "agua",
    "te_quiero",
]

# Cuántos frames forman una seña (≈1 s a 30 fps)
SEQUENCE_LENGTH = 30
# Cuántas secuencias grabar por seña en la recolección
SEQUENCES_PER_ACTION = 40

# 2 manos x 21 landmarks x (x, y, z)
LANDMARKS_PER_HAND = 21
COORDS_PER_LANDMARK = 3
NUM_HANDS = 2
NUM_FEATURES = NUM_HANDS * LANDMARKS_PER_HAND * COORDS_PER_LANDMARK  # 126

# Entrenamiento
EPOCHS = 200
BATCH_SIZE = 32
TEST_SIZE = 0.15
SEED = 42

KERAS_MODEL_PATH = MODELS_DIR / "sign_lstm.keras"
TFLITE_MODEL_PATH = MODELS_DIR / "sign_lstm.tflite"
LABELS_PATH = MODELS_DIR / "labels.txt"


def normalize_action(name):
    """'Buenos días' -> 'buenos_días' (nombre de carpeta y etiqueta)."""
    return "_".join(name.strip().lower().split())


def discover_actions():
    """Señas con al menos una grabación en data/.

    Orden: primero las de ACTIONS (en su orden) y después las nuevas por
    orden alfabético. Ese orden define el índice de cada clase y labels.txt.
    """
    if not DATA_DIR.exists():
        return []
    recorded = {p.name for p in DATA_DIR.iterdir() if p.is_dir() and any(p.glob("*.npy"))}
    known = [a for a in ACTIONS if a in recorded]
    extra = sorted(recorded - set(ACTIONS))
    return known + extra
