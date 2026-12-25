"""Ekspor best_model.pt -> ExecuTorch .pte (XNNPACK) + model_manifest.json.

Checkpoint asli hanya dibaca. Arsitektur direkonstruksi persis seperti training.
"""

from __future__ import annotations

import argparse
import hashlib
import importlib.util
import json
import os
import sys
from datetime import datetime, timezone
from importlib import metadata as importlib_metadata
from pathlib import Path

import torch

from padi_common import (
    CHECKPOINT,
    EXPORTS_DIR,
    IMG_SIZE,
    LABEL_MAPPING,
    METADATA_DIR,
    NUM_CLASSES,
    load_checkpoint,
    load_model_from_checkpoint,
)

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUT = EXPORTS_DIR / "resnet50_padi.pte"


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_file(path: Path) -> str:
    return sha256_bytes(path.read_bytes())


def write_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def _ensure_flatc_windows() -> None:
    """ExecuTorch 1.6.0 wheel di Windows menyertakan flatc.exe, tetapi
    ``_get_flatc_path`` mencarinya tanpa ekstensi .exe. Set FLATC_EXECUTABLE
    agar pemanggilan flatc memakai binary bawaan paket."""
    if os.name != "nt" or os.environ.get("FLATC_EXECUTABLE"):
        return
    spec = importlib.util.find_spec("executorch")
    if spec is None:
        return
    roots: list[Path] = []
    if spec.origin:
        roots.append(Path(spec.origin).parent)
    if spec.submodule_search_locations:
        roots.extend(Path(p) for p in spec.submodule_search_locations)
    for root in roots:
        flatc = root / "data" / "bin" / "flatc.exe"
        if flatc.is_file():
            os.environ["FLATC_EXECUTABLE"] = str(flatc)
            return


def export(checkpoint_path: Path, out_path: Path) -> bytes:
    _ensure_flatc_windows()
    data = load_checkpoint(checkpoint_path)
    if list(data["kelas"]) != json.loads(LABEL_MAPPING.read_text(encoding="utf-8"))["kelas"]:
        raise ValueError("Urutan kelas checkpoint tidak cocok dengan label_mapping.json")

    model = load_model_from_checkpoint(checkpoint_path)
    example_inputs = (torch.randn(1, 3, IMG_SIZE, IMG_SIZE, dtype=torch.float32),)

    from executorch.backends.xnnpack.partition.xnnpack_partitioner import XnnpackPartitioner
    from executorch.exir import to_edge_transform_and_lower

    with torch.no_grad():
        exported_program = torch.export.export(model, example_inputs)

    edge_program = to_edge_transform_and_lower(
        exported_program,
        partitioner=[XnnpackPartitioner()],
    )
    et_program = edge_program.to_executorch()
    pte_bytes = bytes(et_program.buffer)

    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_bytes(pte_bytes)
    return pte_bytes


def build_manifest(checkpoint_path: Path, out_path: Path, pte_bytes: bytes) -> dict:
    def meta(path: Path) -> str:
        return sha256_file(path) if path.is_file() else ""

    return {
        "model_name": "resnet50_padi",
        "version": "1.0.0",
        "architecture": "resnet50",
        "source_checkpoint": str(checkpoint_path.relative_to(ROOT)).replace("\\", "/"),
        "source_checkpoint_sha256": sha256_file(checkpoint_path),
        "pte_file": out_path.name,
        "pte_sha256": sha256_bytes(pte_bytes),
        "pte_size_bytes": len(pte_bytes),
        "num_classes": NUM_CLASSES,
        "input_shape": [1, 3, IMG_SIZE, IMG_SIZE],
        "input_dtype": "float32",
        "output": "logits",
        "backend": "xnnpack",
        "quantization": "none (float32)",
        "executorch_version": importlib_metadata.version("executorch"),
        "torch_version": torch.__version__,
        "torchvision_version": importlib_metadata.version("torchvision"),
        "exported_at": datetime.now(timezone.utc).isoformat(),
        "labels_sha256": meta(METADATA_DIR / "labels.json"),
        "preprocessing_sha256": meta(METADATA_DIR / "preprocessing_config.json"),
        "thresholds_sha256": meta(METADATA_DIR / "thresholds.json"),
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Ekspor checkpoint ResNet50 PadiCare ke .pte")
    parser.add_argument("--checkpoint", type=Path, default=CHECKPOINT)
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT)
    parser.add_argument("--assets-dir", type=Path, default=METADATA_DIR)
    args = parser.parse_args(argv)

    try:
        pte_bytes = export(args.checkpoint, args.out)
    except Exception as exc:  # noqa: BLE001
        print(f"GAGAL ekspor: {type(exc).__name__}: {exc}", file=sys.stderr)
        return 1

    # Salin .pte ke aset aplikasi.
    args.assets_dir.mkdir(parents=True, exist_ok=True)
    asset_pte = args.assets_dir / args.out.name
    asset_pte.write_bytes(pte_bytes)
    manifest = build_manifest(args.checkpoint, args.out, pte_bytes)
    write_json(args.out.parent / "model_manifest.json", manifest)
    write_json(args.assets_dir / "model_manifest.json", manifest)

    print(f"OK: {args.out} ({len(pte_bytes)} byte)")
    print(f"sha256: {manifest['pte_sha256']}")
    print(f"asset: {asset_pte}")
    print(f"manifest: {args.assets_dir / 'model_manifest.json'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
