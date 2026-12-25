"""Buat fixture uji Dart dari dataset test + input sintetis.

Output ke ``test/fixtures/`` (tidak ikut APK):
- images/<name>.<ext>
- expected/<name>.tensor.bin  (float32 NCHW 1x3x224x224 hasil preprocessing Python)
- expected/<name>.json        (logits & hasil postprocessing PyTorch)
- manifest.json
"""

from __future__ import annotations

import argparse
import json
import random
import re
import shutil
import sys
from pathlib import Path
from typing import Any

import numpy as np
import torch
from PIL import Image, ImageDraw

from padi_common import (
    CHECKPOINT,
    EXPORTS_DIR,
    LABEL_MAPPING,
    METADATA_DIR,
    load_model_from_checkpoint,
    preprocess_path,
)
from verify_parity import postprocess

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_TEST_DIR = Path(r"E:\Padi\IPYNB\KlasifikasiPenyakitPadi\test")
DEFAULT_OUT = ROOT / "test" / "fixtures"


def kunci(name: str) -> str:
    return re.sub(r"[^a-z0-9]", "", re.sub(r"\(.*?\)", "", name).lower())


def save_expected(
    out: Path,
    name: str,
    image_path: Path,
    model: torch.nn.Module,
    meta: dict[str, Any],
) -> dict[str, Any]:
    x = preprocess_path(image_path)
    with torch.no_grad():
        logits = model(x).float().cpu().numpy()[0]
    result = postprocess(logits)
    tensor_path = out / "expected" / f"{name}.tensor.bin"
    tensor_path.write_bytes(x.contiguous().numpy().astype("<f4").tobytes())
    info = {
        "name": name,
        "image": f"images/{image_path.name}",
        "kind": meta.get("kind"),
        "tensor": f"expected/{name}.tensor.bin",
        "shape": list(x.shape),
        "width": meta.get("width"),
        "height": meta.get("height"),
        "source": meta.get("source"),
        "label": meta.get("label"),
        "index": meta.get("index"),
        "logits": logits.tolist(),
        "probabilities": result["probabilities"],
        "top1": result["top1"],
        "top3": result["top3"],
        "confidence": result["confidence"],
        "energy": result["energy"],
        "status": result["status"],
    }
    (out / "expected" / f"{name}.json").write_text(
        json.dumps(info, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    return info


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Generate Dart test fixtures")
    parser.add_argument("--test-dir", type=Path, default=DEFAULT_TEST_DIR)
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT)
    parser.add_argument("--seed", type=int, default=7)
    args = parser.parse_args(argv)

    out = args.out
    images_dir = out / "images"
    expected_dir = out / "expected"
    if out.exists():
        for sub in (images_dir, expected_dir):
            if sub.exists():
                shutil.rmtree(sub)
    images_dir.mkdir(parents=True, exist_ok=True)
    expected_dir.mkdir(parents=True, exist_ok=True)

    kelas = json.loads(LABEL_MAPPING.read_text(encoding="utf-8"))["kelas"]
    model = load_model_from_checkpoint(CHECKPOINT)
    manifest: list[dict[str, Any]] = []
    errors: list[str] = []

    # 1. Satu gambar nyata per kelas (deterministik).
    rng = random.Random(args.seed)
    folder_map = {kunci(d.name): d for d in sorted(args.test_dir.iterdir()) if d.is_dir()}
    for index, label in enumerate(kelas):
        folder = folder_map[kunci(label)]
        images = sorted(
            p
            for p in folder.iterdir()
            if p.is_file() and p.suffix.lower() in {".jpg", ".jpeg", ".png", ".bmp", ".webp"}
        )
        chosen = rng.choice(images)
        name = f"kelas_{index:02d}"
        dest = images_dir / f"{name}{chosen.suffix.lower()}"
        shutil.copy2(chosen, dest)
        with Image.open(dest) as im:
            w, h = im.size
        meta = {
            "width": w,
            "height": h,
            "source": str(chosen),
            "label": label,
            "index": index,
            "kind": "real",
        }
        manifest.append(save_expected(out, name, dest, model, meta))

    # 2. Input sintetis dengan pola asimetris & ukuran bervariasi.
    base = Image.new("RGB", (640, 480))
    px = base.load()
    for y in range(480):
        for x in range(640):
            px[x, y] = ((x * 255) // 639, (y * 255) // 479, ((x + y) * 255) // 1118)
    draw = ImageDraw.Draw(base)
    draw.rectangle((20, 20, 180, 140), fill=(240, 30, 30))
    draw.rectangle((460, 340, 620, 460), fill=(30, 240, 30))
    draw.ellipse((240, 130, 420, 310), fill=(240, 220, 40))
    draw.line((0, 479, 639, 0), fill=(255, 255, 255), width=9)

    base_path = images_dir / "synthetic_rgb_640x480.png"
    base.save(base_path)
    manifest.append(
        save_expected(
            out,
            "synthetic_rgb_640x480",
            base_path,
            model,
            {"width": 640, "height": 480, "source": "synthetic", "kind": "synthetic"},
        )
    )

    small = base.resize((300, 200), Image.Resampling.LANCZOS)
    gray_path = images_dir / "synthetic_grayscale.png"
    small.convert("L").save(gray_path)
    manifest.append(
        save_expected(
            out,
            "synthetic_grayscale",
            gray_path,
            model,
            {"width": 300, "height": 200, "source": "synthetic", "kind": "synthetic"},
        )
    )

    rgba_path = images_dir / "synthetic_rgba.png"
    rgba = small.convert("RGBA")
    for y in range(0, 200, 2):
        for x in range(0, 300, 2):
            rgba.putpixel((x, y), (10, 200, 10, 128))
    rgba.save(rgba_path)
    manifest.append(
        save_expected(
            out,
            "synthetic_rgba",
            rgba_path,
            model,
            {"width": 300, "height": 200, "source": "synthetic", "kind": "synthetic"},
        )
    )

    webp_path = images_dir / "synthetic_webp.webp"
    small.save(webp_path, quality=90)
    manifest.append(
        save_expected(
            out,
            "synthetic_webp",
            webp_path,
            model,
            {"width": 300, "height": 200, "source": "synthetic", "kind": "synthetic"},
        )
    )

    for orientation, name in ((6, "synthetic_exif_rot6"), (3, "synthetic_exif_rot3")):
        exif = Image.Exif()
        exif[0x0112] = orientation
        rotated = base.copy()
        if orientation == 6:
            rotated = base.rotate(90, expand=True)
        elif orientation == 3:
            rotated = base.rotate(180, expand=True)
        path = images_dir / f"{name}.jpg"
        rotated.save(path, exif=exif, quality=98, subsampling=0)
        with Image.open(path) as im:
            w, h = im.size
        manifest.append(
            save_expected(
                out,
                name,
                path,
                model,
                {"width": w, "height": h, "source": "synthetic", "kind": "exif", "orientation": orientation},
            )
        )

    corrupt_path = images_dir / "corrupt.jpg"
    corrupt_path.write_bytes(b"\xff\xd8\xff\xe0bukan-jpeg-valid")
    manifest.append(
        {
            "name": "corrupt",
            "image": "images/corrupt.jpg",
            "kind": "corrupt",
            "expect_error": True,
        }
    )

    (out / "manifest.json").write_text(
        json.dumps(
            {
                "seed": args.seed,
                "checkpoint_sha256": "903e41c8c1613ff78fb955ea0f2f46522affa2960b9901222230656d5543c033",
                "fixtures": manifest,
            },
            indent=2,
            ensure_ascii=False,
        )
        + "\n",
        encoding="utf-8",
    )
    print(f"OK: {len(manifest)} fixture ditulis ke {out}")
    return 0 if not errors else 1


if __name__ == "__main__":
    raise SystemExit(main())
