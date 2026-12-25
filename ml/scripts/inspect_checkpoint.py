"""Audit read-only file checkpoint ResNet50 PadiCare.

Membaca checkpoint dengan ``weights_only=True`` (tanpa mengeksekusi kode acak),
memverifikasi kontrak 10 kelas, lalu menulis laporan JSON.

Pemakaian:
    ml/.venv/Scripts/python.exe ml/scripts/inspect_checkpoint.py
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import torch

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_CHECKPOINT = ROOT / "ml" / "checkpoints" / "best_model.pt"
DEFAULT_LABELS = ROOT / "ml" / "reference" / "label_mapping.json"
DEFAULT_OUT = ROOT / "ml" / "exports" / "checkpoint_report.json"

EXPECTED_KEYS = {"state_dict", "val_loss", "kelas", "tahap"}
NUM_CLASSES = 10


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def inspect_checkpoint(checkpoint_path: Path, labels_path: Path) -> dict[str, Any]:
    if not checkpoint_path.is_file():
        raise FileNotFoundError(f"Checkpoint tidak ditemukan: {checkpoint_path}")
    if not labels_path.is_file():
        raise FileNotFoundError(f"label_mapping.json tidak ditemukan: {labels_path}")

    labels = json.loads(labels_path.read_text(encoding="utf-8"))
    expected_kelas = labels.get("kelas")
    if not isinstance(expected_kelas, list) or len(expected_kelas) != NUM_CLASSES:
        raise ValueError(
            f"label_mapping.json harus berisi {NUM_CLASSES} kelas, "
            f"ditemukan: {expected_kelas}"
        )

    checkpoint = torch.load(checkpoint_path, map_location="cpu", weights_only=True)
    if not isinstance(checkpoint, dict):
        raise ValueError(f"Checkpoint harus dict, ditemukan {type(checkpoint).__name__}")

    missing_keys = EXPECTED_KEYS - set(checkpoint)
    if missing_keys:
        raise ValueError(f"Key checkpoint hilang: {sorted(missing_keys)}")

    kelas = checkpoint["kelas"]
    if list(kelas) != expected_kelas:
        raise ValueError(
            "Urutan kelas checkpoint tidak sama dengan label_mapping.json.\n"
            f"checkpoint : {kelas}\nlabel      : {expected_kelas}"
        )
    if len(kelas) != NUM_CLASSES:
        raise ValueError(f"Jumlah kelas checkpoint {len(kelas)}, harus {NUM_CLASSES}")

    state_dict = checkpoint["state_dict"]
    if not isinstance(state_dict, dict) or not state_dict:
        raise ValueError("state_dict kosong atau bukan dict")

    fc_weight = state_dict.get("fc.1.weight")
    fc_bias = state_dict.get("fc.1.bias")
    conv1_weight = state_dict.get("conv1.weight")
    if fc_weight is None or fc_bias is None:
        raise ValueError("Classifier head fc.1.weight / fc.1.bias tidak ditemukan")
    if tuple(fc_weight.shape) != (NUM_CLASSES, 2048):
        raise ValueError(f"fc.1.weight harus (10, 2048), ditemukan {tuple(fc_weight.shape)}")
    if tuple(fc_bias.shape) != (NUM_CLASSES,):
        raise ValueError(f"fc.1.bias harus (10,), ditemukan {tuple(fc_bias.shape)}")
    if conv1_weight is None or tuple(conv1_weight.shape) != (64, 3, 7, 7):
        raise ValueError("conv1.weight tidak sesuai arsitektur ResNet50")

    total_params = sum(int(t.numel()) for t in state_dict.values())
    devices = sorted({str(t.device) for t in state_dict.values()})
    dtypes = sorted({str(t.dtype) for t in state_dict.values()})

    return {
        "file": str(checkpoint_path),
        "size_bytes": checkpoint_path.stat().st_size,
        "sha256": sha256_file(checkpoint_path),
        "format": "torch.save zip checkpoint dict",
        "keys": list(checkpoint.keys()),
        "tahap": checkpoint["tahap"],
        "val_loss": float(checkpoint["val_loss"]),
        "kelas": list(kelas),
        "num_classes": len(kelas),
        "num_tensors": len(state_dict),
        "total_params": total_params,
        "fc_weight_shape": list(fc_weight.shape),
        "fc_bias_shape": list(fc_bias.shape),
        "conv1_shape": list(conv1_weight.shape),
        "dtypes": dtypes,
        "devices": devices,
        "torch_version": torch.__version__,
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "status": "OK",
    }


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    p = argparse.ArgumentParser(description="Audit checkpoint ResNet50 PadiCare (read-only)")
    p.add_argument("--checkpoint", type=Path, default=DEFAULT_CHECKPOINT)
    p.add_argument("--labels", type=Path, default=DEFAULT_LABELS)
    p.add_argument("--out", type=Path, default=DEFAULT_OUT)
    return p.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    try:
        report = inspect_checkpoint(args.checkpoint, args.labels)
    except Exception as exc:  # noqa: BLE001 - dilaporkan sebagai exit code non-zero
        print(f"GAGAL: {exc}", file=sys.stderr)
        return 1

    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    print(f"OK: {report['num_classes']} kelas, {report['num_tensors']} tensor, "
          f"{report['total_params']} parameter")
    print(f"kelas: {report['kelas']}")
    print(f"sha256: {report['sha256']}")
    print(f"laporan: {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
