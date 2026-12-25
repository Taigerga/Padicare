"""Konstanta & helper bersama untuk pipeline model PadiCare (tidak mengubah checkpoint)."""

from __future__ import annotations

from pathlib import Path
from typing import Any

import torch
from PIL import Image, ImageOps
from torch import nn
from torchvision import transforms as T

ROOT = Path(__file__).resolve().parents[2]
CHECKPOINT = ROOT / "ml" / "checkpoints" / "best_model.pt"
LABEL_MAPPING = ROOT / "ml" / "reference" / "label_mapping.json"
MODEL_CONFIG = ROOT / "ml" / "reference" / "model_config.json"
METADATA_DIR = ROOT / "assets" / "models"
EXPORTS_DIR = ROOT / "ml" / "exports"

NUM_CLASSES = 10
IMG_SIZE = 224
MEAN = (0.485, 0.456, 0.406)
STD = (0.229, 0.224, 0.225)
NEGATIVE_INDEX = 9


def build_model(num_classes: int = NUM_CLASSES) -> nn.Module:
    """ResNet50 + head persis padi_model.buat_model (tanpa mengunduh bobot)."""
    import torchvision

    model = torchvision.models.resnet50(weights=None)
    in_features = model.fc.in_features
    model.fc = nn.Sequential(nn.Dropout(p=0.3), nn.Linear(in_features, num_classes))
    return model


def load_checkpoint(path: Path = CHECKPOINT) -> dict[str, Any]:
    data = torch.load(path, map_location="cpu", weights_only=True)
    if not isinstance(data, dict) or "state_dict" not in data:
        raise ValueError(f"Bukan checkpoint dict yang diharapkan: {path}")
    return data


def load_model_from_checkpoint(path: Path = CHECKPOINT) -> nn.Module:
    data = load_checkpoint(path)
    if list(data["kelas"]) != _expected_kelas():
        raise ValueError("Urutan kelas checkpoint tidak cocok dengan label_mapping.json")
    model = build_model(len(data["kelas"]))
    model.load_state_dict(data["state_dict"], strict=True)
    model.eval()
    return model


def _expected_kelas() -> list[str]:
    import json

    return json.loads(LABEL_MAPPING.read_text(encoding="utf-8"))["kelas"]


def open_rgb(path: str | Path) -> Image.Image:
    """Buka gambar dengan EXIF transpose + konversi RGB seperti padi_model.muat_rgb."""
    with Image.open(path) as im:
        return ImageOps.exif_transpose(im).convert("RGB")


def eval_transform() -> T.Compose:
    """Transformasi evaluasi training: resize langsung 224x224 + normalisasi ImageNet."""
    return T.Compose([T.Resize((IMG_SIZE, IMG_SIZE), antialias=True), T.ToTensor(), T.Normalize(MEAN, STD)])


def preprocess_path(path: str | Path) -> torch.Tensor:
    """-> tensor float32 [1, 3, 224, 224]."""
    x = eval_transform()(open_rgb(path))
    return x.unsqueeze(0)
