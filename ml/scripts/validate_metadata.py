"""Validasi metadata model terhadap checkpoint dan file .pte (bila ada)."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path
from typing import Any

import torch

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_CHECKPOINT = ROOT / "ml" / "checkpoints" / "best_model.pt"
DEFAULT_METADATA_DIR = ROOT / "assets" / "models"


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def load_json(path: Path) -> dict[str, Any]:
    if not path.is_file():
        raise FileNotFoundError(f"File metadata tidak ditemukan: {path}")
    return json.loads(path.read_text(encoding="utf-8"))


def validate(checkpoint_path: Path, metadata_dir: Path) -> list[str]:
    errors: list[str] = []
    checkpoint = torch.load(checkpoint_path, map_location="cpu", weights_only=True)
    checkpoint_kelas = list(checkpoint["kelas"])

    labels = load_json(metadata_dir / "labels.json")
    classes = labels.get("classes", [])
    if len(classes) != 10:
        errors.append(f"labels.json harus 10 kelas, ditemukan {len(classes)}")
    if [c.get("index") for c in classes] != list(range(10)):
        errors.append("indeks kelas harus 0..9 berurutan")
    if [c.get("model_label") for c in classes] != checkpoint_kelas:
        errors.append("urutan model_label labels.json tidak sama dengan checkpoint['kelas']")
    ids = [c.get("id") for c in classes]
    if len(set(ids)) != len(ids):
        errors.append("id kelas harus unik")
    if ids[-1:] != ["bukan_daun"]:
        errors.append("kelas indeks 9 harus 'bukan_daun'")
    required_fields = {"index", "id", "model_label", "name_en", "name_id", "category"}
    for c in classes:
        missing = required_fields - set(c)
        if missing:
            errors.append(f"kelas {c.get('id')} kurang field {sorted(missing)}")

    prep = load_json(metadata_dir / "preprocessing_config.json")
    if prep.get("input_size") != [224, 224]:
        errors.append("preprocessing input_size harus [224, 224]")
    if prep.get("color_mode") != "RGB" or prep.get("exif_transpose") is not True:
        errors.append("preprocessing harus RGB + exif_transpose")
    if prep.get("mean") != [0.485, 0.456, 0.406] or prep.get("std") != [0.229, 0.224, 0.225]:
        errors.append("mean/std preprocessing tidak sesuai training")
    if prep.get("layout") != "NCHW" or prep.get("dtype") != "float32":
        errors.append("layout harus NCHW float32")

    thr = load_json(metadata_dir / "thresholds.json")
    for key in ("temperature", "confidence_threshold", "energy_threshold"):
        value = thr.get(key)
        if not isinstance(value, (int, float)) or isinstance(value, bool):
            errors.append(f"thresholds.{key} harus angka")
    if thr.get("temperature") != 1.7600121995210045:
        errors.append("temperature tidak sesuai model_config training")
    if thr.get("confidence_threshold") != 0.795:
        errors.append("confidence_threshold tidak sesuai model_config training")
    if thr.get("energy_threshold") != -2.7554872035980225:
        errors.append("energy_threshold tidak sesuai model_config training")

    manifest_path = metadata_dir / "model_manifest.json"
    if manifest_path.is_file():
        manifest = load_json(manifest_path)
        pte_name = manifest.get("pte_file", "resnet50_padi.pte")
        pte_path = metadata_dir / pte_name
        if not pte_path.is_file():
            errors.append(f"manifest menyebut {pte_name} tetapi file tidak ada")
        else:
            if manifest.get("pte_sha256") != sha256_file(pte_path):
                errors.append("pte_sha256 di manifest tidak cocok dengan file .pte")
            if manifest.get("source_checkpoint_sha256") != sha256_file(checkpoint_path):
                errors.append("source_checkpoint_sha256 tidak cocok dengan checkpoint")
    else:
        print("Catatan: model_manifest.json belum ada (dibuat saat ekspor .pte).")

    return errors


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Validasi metadata model PadiCare")
    parser.add_argument("--checkpoint", type=Path, default=DEFAULT_CHECKPOINT)
    parser.add_argument("--metadata-dir", type=Path, default=DEFAULT_METADATA_DIR)
    args = parser.parse_args(argv)

    errors = validate(args.checkpoint, args.metadata_dir)
    if errors:
        for err in errors:
            print(f"GAGAL: {err}", file=sys.stderr)
        return 1
    print("OK: metadata valid terhadap checkpoint")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
