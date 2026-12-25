"""Hasilkan metadata kontrak model untuk aplikasi dari artefak training.

Output ke ``assets/models/``:
- labels.json
- preprocessing_config.json
- thresholds.json
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LABEL_MAPPING = ROOT / "ml" / "reference" / "label_mapping.json"
MODEL_CONFIG = ROOT / "ml" / "reference" / "model_config.json"
OUT_DIR = ROOT / "assets" / "models"

CLASS_CONTRACT = [
    ("bacterial_leaf_blight", "Bacterial Leaf Blight", "Hawar Daun Bakteri", "penyakit"),
    ("blast", "Blast", "Blas", "penyakit"),
    ("brown_spot", "Brown Spot", "Bercak Cokelat", "penyakit"),
    ("harvest_stage", "Harvest Stage", "Fase Panen", "fase_pertumbuhan"),
    ("healthy", "Healthy", "Sehat", "normal"),
    ("hispa_paddy", "Hispa Paddy", "Hispa Padi", "hama"),
    ("neck_blast", "Neck Blast", "Blas Leher", "penyakit"),
    ("sheath_blight", "Sheath Blight", "Busuk Pelepah Daun", "penyakit"),
    ("tungro", "Tungro", "Tungro", "penyakit"),
    ("bukan_daun", "bukan_daun", "Bukan Daun Padi", "bukan_daun"),
]


def write_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def build_labels() -> dict:
    mapping = json.loads(LABEL_MAPPING.read_text(encoding="utf-8"))
    kelas = mapping["kelas"]
    nama_id = mapping["nama_indonesia"]
    if len(kelas) != len(CLASS_CONTRACT):
        raise ValueError("Jumlah kelas label_mapping tidak cocok dengan kontrak 10 kelas")

    classes = []
    for index, (class_id, model_label, _name_id, category) in enumerate(CLASS_CONTRACT):
        if kelas[index] != model_label:
            raise ValueError(
                f"Urutan kelas indeks {index}: checkpoint '{kelas[index]}' "
                f"!= kontrak '{model_label}'"
            )
        classes.append({
            "index": index,
            "id": class_id,
            "model_label": model_label,
            "name_en": "Non-Paddy Leaf" if class_id == "bukan_daun" else model_label,
            "name_id": nama_id[model_label],
            "category": category,
        })

    return {
        "version": 1,
        "model": "resnet50_padi",
        "negative_class_id": "bukan_daun",
        "negative_class_index": 9,
        "classes": classes,
    }


def build_preprocessing() -> dict:
    return {
        "version": 1,
        "input_size": [224, 224],
        "resize": "direct_square_stretch",
        "interpolation_reference": "torchvision.transforms.Resize((224,224), antialias=True)",
        "color_mode": "RGB",
        "exif_transpose": True,
        "scale": "divide_by_255",
        "mean": [0.485, 0.456, 0.406],
        "std": [0.229, 0.224, 0.225],
        "layout": "NCHW",
        "dtype": "float32",
        "input_shape": [1, 3, 224, 224],
    }


def build_thresholds(cfg: dict) -> dict:
    return {
        "version": 1,
        "temperature": float(cfg["temperature"]),
        "confidence_threshold": float(cfg["ambang_confidence"]),
        "energy_threshold": float(cfg["ambang_energi"]),
        "negative_class_id": "bukan_daun",
        "negative_class_index": 9,
        "top_k": 3,
        "decision_priority": [
            {"status": "BUKAN_DAUN", "condition": "argmax(p) == 9"},
            {"status": "TIDAK_YAKIN", "condition": "max(p) < confidence_threshold"},
            {"status": "OBJEK_ASING", "condition": "energy(logits) > energy_threshold"},
            {"status": "DITERIMA", "condition": "otherwise"},
        ],
        "notes": "confidence adalah skor prediksi model, bukan persentase kepastian diagnosis",
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Generate metadata model PadiCare")
    parser.add_argument("--out-dir", type=Path, default=OUT_DIR)
    args = parser.parse_args(argv)

    cfg = json.loads(MODEL_CONFIG.read_text(encoding="utf-8"))
    write_json(args.out_dir / "labels.json", build_labels())
    write_json(args.out_dir / "preprocessing_config.json", build_preprocessing())
    write_json(args.out_dir / "thresholds.json", build_thresholds(cfg))

    print(f"Metadata ditulis ke {args.out_dir}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
