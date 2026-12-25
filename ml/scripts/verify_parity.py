"""Verifikasi parity PyTorch vs ExecuTorch (Python runtime) pada gambar test.

Target: 10 gambar per kelas (100 total), Top-1 sama 100%, selisih probabilitas
maksimal <= 0.01, status keputusan sama 100%.
"""

from __future__ import annotations

import argparse
import json
import math
import random
import re
import sys
import tempfile
from pathlib import Path
from typing import Any

import numpy as np
import torch
from PIL import Image, ImageDraw, ImageOps

from padi_common import (
    CHECKPOINT,
    EXPORTS_DIR,
    LABEL_MAPPING,
    NEGATIVE_INDEX,
    NUM_CLASSES,
    load_model_from_checkpoint,
    open_rgb,
    preprocess_path,
)

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_PTE = EXPORTS_DIR / "resnet50_padi.pte"
DEFAULT_TEST_DIR = Path(r"E:\Padi\IPYNB\KlasifikasiPenyakitPadi\test")
DEFAULT_OUT = EXPORTS_DIR / "parity_report.json"

TEMPERATURE = 1.7600121995210045
CONF_THRESHOLD = 0.795
ENERGY_THRESHOLD = -2.7554872035980225
MAX_PROB_DIFF = 0.01


def kunci(name: str) -> str:
    return re.sub(r"[^a-z0-9]", "", re.sub(r"\(.*?\)", "", name).lower())


def load_kelas() -> list[str]:
    return json.loads(LABEL_MAPPING.read_text(encoding="utf-8"))["kelas"]


def softmax(z: np.ndarray) -> np.ndarray:
    z = z - z.max(axis=1, keepdims=True)
    e = np.exp(z)
    return e / e.sum(axis=1, keepdims=True)


def energy(logits: np.ndarray) -> np.ndarray:
    z = logits.astype(np.float64)
    m = z.max(axis=1, keepdims=True)
    return -(m[:, 0] + np.log(np.exp(z - m).sum(axis=1)))


def postprocess(logits: np.ndarray) -> dict[str, Any]:
    """Sama dengan padi_infer.putuskan."""
    logits = np.asarray(logits, dtype=np.float64).reshape(1, -1)
    p = softmax(logits / TEMPERATURE)[0]
    pred = int(np.argmax(p))
    conf = float(p[pred])
    eng = float(energy(logits)[0])
    status = "DITERIMA"
    if eng > ENERGY_THRESHOLD:
        status = "OBJEK_ASING"
    if conf < CONF_THRESHOLD:
        status = "TIDAK_YAKIN"
    if pred == NEGATIVE_INDEX:
        status = "BUKAN_DAUN"
    order = np.argsort(p)[::-1]
    top3 = [int(i) for i in order[:3]]
    return {
        "probabilities": p.tolist(),
        "top1": pred,
        "top3": top3,
        "confidence": conf,
        "energy": eng,
        "status": status,
    }


def pilih_gambar(test_dir: Path, kelas: list[str], per_kelas: int, seed: int) -> list[tuple[str, int, Path]]:
    if not test_dir.is_dir():
        raise FileNotFoundError(f"Folder test tidak ditemukan: {test_dir}")
    folder_map: dict[str, tuple[str, Path]] = {}
    for d in sorted(p for p in test_dir.iterdir() if p.is_dir()):
        folder_map[kunci(d.name)] = (d.name, d)

    rng = random.Random(seed)
    hasil: list[tuple[str, int, Path]] = []
    for index, label in enumerate(kelas):
        k = kunci(label)
        if k not in folder_map:
            raise FileNotFoundError(f"Folder kelas '{label}' tidak ada di {test_dir}")
        dname, folder = folder_map[k]
        images = sorted(
            p for p in folder.iterdir()
            if p.is_file() and p.suffix.lower() in {".jpg", ".jpeg", ".png", ".bmp", ".webp"}
        )
        if len(images) < per_kelas:
            raise ValueError(f"Kelas {dname} hanya punya {len(images)} gambar (< {per_kelas})")
        for path in rng.sample(images, per_kelas):
            hasil.append((label, index, path))
    return hasil


def run_model(model: torch.nn.Module, x: torch.Tensor) -> np.ndarray:
    with torch.no_grad():
        return model(x).float().cpu().numpy()


def extra_images(tmp: Path) -> dict[str, Path]:
    """Buat variasi input: grayscale, RGBA PNG, WebP, EXIF-rotated JPEG, dan file rusak."""
    base = Image.new("RGB", (320, 240), (30, 130, 40))
    draw = ImageDraw.Draw(base)
    draw.ellipse((40, 30, 280, 210), fill=(80, 170, 60))
    draw.line((20, 200, 300, 40), fill=(200, 190, 60), width=12)

    out: dict[str, Path] = {}
    p = tmp / "grayscale.png"
    base.convert("L").save(p)
    out["grayscale_png"] = p

    p = tmp / "rgba.png"
    rgba = base.convert("RGBA")
    px = rgba.putpixel((0, 0), (0, 0, 0, 0))
    rgba.save(p)
    out["rgba_png"] = p

    p = tmp / "foto.webp"
    base.save(p)
    out["webp"] = p

    p = tmp / "rotated_exif.jpg"
    exif = Image.Exif()
    exif[0x0112] = 6  # orientasi: perlu rotasi 90 derajat
    base.rotate(90, expand=True).save(p, exif=exif, quality=90)
    out["exif_rotated_jpg"] = p

    p = tmp / "rusak.jpg"
    p.write_bytes(b"\xff\xd8\xff\xe0bukan-jpeg-valid")
    out["corrupt_jpg"] = p
    return out


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Verifikasi parity PyTorch vs ExecuTorch")
    parser.add_argument("--checkpoint", type=Path, default=CHECKPOINT)
    parser.add_argument("--pte", type=Path, default=DEFAULT_PTE)
    parser.add_argument("--test-dir", type=Path, default=DEFAULT_TEST_DIR)
    parser.add_argument("--per-class", type=int, default=10)
    parser.add_argument("--seed", type=int, default=42)
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT)
    args = parser.parse_args(argv)

    try:
        from executorch.runtime import Runtime

        kelas = load_kelas()
        model = load_model_from_checkpoint(args.checkpoint)
        runtime = Runtime.get()
        program = runtime.load_program(str(args.pte))
        method = program.load_method("forward")
        if method is None:
            raise RuntimeError("Method 'forward' tidak ditemukan di .pte")

        samples = pilih_gambar(args.test_dir, kelas, args.per_class, args.seed)
        rows: list[dict[str, Any]] = []
        probs_torch: list[list[float]] = []
        probs_et: list[list[float]] = []
        failures: list[str] = []

        for label, index, path in samples:
            x = preprocess_path(path)
            logits_torch = run_model(model, x)[0]
            outputs = method.execute((x,))
            logits_et = outputs[0].float().cpu().numpy().reshape(-1)
            pt = postprocess(logits_torch)
            pe = postprocess(logits_et)
            probs_torch.append(pt["probabilities"])
            probs_et.append(pe["probabilities"])
            max_prob_diff = float(
                np.max(np.abs(np.array(pt["probabilities"]) - np.array(pe["probabilities"])))
            )
            max_logit_diff = float(np.max(np.abs(logits_torch - logits_et)))
            row = {
                "label": label,
                "index": index,
                "file": str(path),
                "torch_top1": pt["top1"],
                "et_top1": pe["top1"],
                "torch_status": pt["status"],
                "et_status": pe["status"],
                "torch_confidence": pt["confidence"],
                "et_confidence": pe["confidence"],
                "max_prob_diff": max_prob_diff,
                "max_logit_diff": max_logit_diff,
                "top1_match": pt["top1"] == pe["top1"],
                "top3_match": pt["top3"] == pe["top3"],
                "status_match": pt["status"] == pe["status"],
            }
            rows.append(row)
            if not row["top1_match"]:
                failures.append(f"top1 beda: {path.name} {label} torch={pt['top1']} et={pe['top1']}")
            if max_prob_diff > MAX_PROB_DIFF:
                failures.append(f"prob diff {max_prob_diff:.6f} > {MAX_PROB_DIFF}: {path.name}")
            if not row["status_match"]:
                failures.append(f"status beda: {path.name} {pt['status']} vs {pe['status']}")

        n = len(rows)
        summary = {
            "num_images": n,
            "per_class": args.per_class,
            "seed": args.seed,
            "test_dir": str(args.test_dir),
            "torch_version": torch.__version__,
            "pte": str(args.pte),
            "temperature": TEMPERATURE,
            "confidence_threshold": CONF_THRESHOLD,
            "energy_threshold": ENERGY_THRESHOLD,
            "top1_match": sum(r["top1_match"] for r in rows),
            "top1_match_rate": sum(r["top1_match"] for r in rows) / n,
            "top3_match_rate": sum(r["top3_match"] for r in rows) / n,
            "status_match_rate": sum(r["status_match"] for r in rows) / n,
            "max_prob_diff": max(r["max_prob_diff"] for r in rows),
            "mean_prob_diff": float(np.mean([r["max_prob_diff"] for r in rows])),
            "max_logit_diff": max(r["max_logit_diff"] for r in rows),
            "threshold_max_prob_diff": MAX_PROB_DIFF,
            "failures": failures,
        }

        # Uji tambahan format gambar non-RGB dan file rusak.
        extra: dict[str, Any] = {}
        with tempfile.TemporaryDirectory() as td:
            paths = extra_images(Path(td))
            for name, path in paths.items():
                if name == "corrupt_jpg":
                    try:
                        preprocess_path(path)
                        extra[name] = {"rejected": False, "error": None}
                    except Exception as exc:  # noqa: BLE001
                        extra[name] = {"rejected": True, "error": f"{type(exc).__name__}: {exc}"}
                    continue
                x = preprocess_path(path)
                lt = run_model(model, x)[0]
                le = method.execute((x,))[0].float().cpu().numpy().reshape(-1)
                pt, pe = postprocess(lt), postprocess(le)
                diff = float(np.max(np.abs(np.array(pt["probabilities"]) - np.array(pe["probabilities"]))))
                extra[name] = {
                    "torch_top1": pt["top1"],
                    "et_top1": pe["top1"],
                    "top1_match": pt["top1"] == pe["top1"],
                    "status_match": pt["status"] == pe["status"],
                    "max_prob_diff": diff,
                }
                if pt["top1"] != pe["top1"] or diff > MAX_PROB_DIFF:
                    failures.append(f"extra {name}: top1/status/prob diff gagal")

        report = {"summary": summary, "extra_inputs": extra, "rows": rows}
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

        md_path = args.out.with_suffix(".md")
        lines = [
            "# Laporan Parity PyTorch vs ExecuTorch",
            "",
            f"- Gambar uji: {n} ({args.per_class}/kelas, seed {args.seed})",
            f"- Top-1 sama: {summary['top1_match']}/{n} ({summary['top1_match_rate']:.2%})",
            f"- Top-3 sama: {summary['top3_match_rate']:.2%}",
            f"- Status keputusan sama: {summary['status_match_rate']:.2%}",
            f"- Selisih probabilitas maksimum: {summary['max_prob_diff']:.6f} (target <= {MAX_PROB_DIFF})",
            f"- Selisih logits maksimum: {summary['max_logit_diff']:.6f}",
            f"- Kegagalan: {len(failures)}",
            "",
            "## Uji input tambahan",
            "",
            "| Input | Top-1 sama | Status sama | Max prob diff |",
            "|---|---|---|---|",
        ]
        for name, item in extra.items():
            if name == "corrupt_jpg":
                lines.append(f"| {name} | ditolak: {item['rejected']} | - | - |")
            else:
                lines.append(
                    f"| {name} | {item['top1_match']} | {item['status_match']} | {item['max_prob_diff']:.6f} |"
                )
        if failures:
            lines += ["", "## Kegagalan", ""] + [f"- {f}" for f in failures]
        md_path.write_text("\n".join(lines) + "\n", encoding="utf-8")

        print(f"Gambar: {n} | Top-1 sama: {summary['top1_match']}/{n} | "
              f"max prob diff: {summary['max_prob_diff']:.6f} | status sama: {summary['status_match_rate']:.2%}")
        print(f"laporan: {args.out}")
        if failures:
            for f in failures[:20]:
                print(f"GAGAL: {f}", file=sys.stderr)
            return 1
        return 0
    except Exception as exc:  # noqa: BLE001
        print(f"GAGAL parity: {type(exc).__name__}: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
