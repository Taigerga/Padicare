"""Verifikasi tensor preprocessing Dart terhadap pipeline Python.

Membaca tensor float32 hasil ``dart run tool/export_dart_tensors.dart``
(default ``build/dart_tensors``), menjalankan model PyTorch + ExecuTorch
Python pada tensor tersebut, lalu membandingkan hasilnya dengan output
pipeline Python penuh (preprocessing Python + model).

Target: Top-1 sama 100%, selisih probabilitas maksimum <= 0.03, status sama.
Selisih kecil berasal dari decoder JPEG yang berbeda (Dart murni vs libjpeg
Pillow); pada input PNG lossless tensor Dart hanya berbeda <= 1 level piksel.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any

import numpy as np
import torch

from padi_common import CHECKPOINT, EXPORTS_DIR, load_model_from_checkpoint

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_FIXTURES = ROOT / "test" / "fixtures"
DEFAULT_DART_TENSORS = ROOT / "build" / "dart_tensors"
DEFAULT_PTE = EXPORTS_DIR / "resnet50_padi.pte"
DEFAULT_OUT = EXPORTS_DIR / "dart_parity_report.json"
MAX_PROB_DIFF = 0.03


def postprocess(logits: np.ndarray) -> dict[str, Any]:
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    from verify_parity import postprocess as _postprocess

    return _postprocess(logits)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Verifikasi preprocessing Dart vs Python")
    parser.add_argument("--fixtures", type=Path, default=DEFAULT_FIXTURES)
    parser.add_argument("--dart-tensors", type=Path, default=DEFAULT_DART_TENSORS)
    parser.add_argument("--pte", type=Path, default=DEFAULT_PTE)
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT)
    args = parser.parse_args(argv)

    from executorch.runtime import Runtime

    manifest = json.loads((args.fixtures / "manifest.json").read_text(encoding="utf-8"))
    model = load_model_from_checkpoint(CHECKPOINT)
    runtime = Runtime.get()
    method = runtime.load_program(str(args.pte)).load_method("forward")
    if method is None:
        raise RuntimeError("Method 'forward' tidak ditemukan di .pte")

    rows: list[dict[str, Any]] = []
    failures: list[str] = []
    for item in manifest["fixtures"]:
        if item.get("expect_error"):
            continue
        name = item["name"]
        dart_path = args.dart_tensors / f"{name}.tensor.bin"
        expected = json.loads(
            (args.fixtures / "expected" / f"{name}.json").read_text(encoding="utf-8")
        )
        if not dart_path.is_file():
            failures.append(f"tensor Dart tidak ada: {dart_path}")
            continue

        raw = np.frombuffer(dart_path.read_bytes(), dtype="<f4")
        if raw.size != 3 * 224 * 224:
            failures.append(f"{name}: ukuran tensor Dart {raw.size} tidak sesuai")
            continue
        x = torch.from_numpy(raw.reshape(1, 3, 224, 224).copy())

        with torch.no_grad():
            logits_pt = model(x).float().cpu().numpy()[0]
        logits_et = method.execute((x,))[0].float().cpu().numpy().reshape(-1)
        res_pt = postprocess(logits_pt)
        res_et = postprocess(logits_et)
        exp_probs = np.asarray(expected["probabilities"], dtype=np.float64)

        prob_diff = float(np.max(np.abs(np.asarray(res_pt["probabilities"]) - exp_probs)))
        logit_diff = float(
            np.max(np.abs(logits_pt - np.asarray(expected["logits"], dtype=np.float64)))
        )
        et_prob_diff = float(
            np.max(np.abs(np.asarray(res_et["probabilities"]) - np.asarray(res_pt["probabilities"])))
        )
        row = {
            "name": name,
            "kind": item.get("kind"),
            "expected_top1": expected["top1"],
            "dart_top1": res_pt["top1"],
            "et_top1": res_et["top1"],
            "top1_match": res_pt["top1"] == expected["top1"] == res_et["top1"],
            "expected_status": expected["status"],
            "dart_status": res_pt["status"],
            "et_status": res_et["status"],
            "status_match": res_pt["status"] == expected["status"] == res_et["status"],
            "max_prob_diff_vs_python": prob_diff,
            "max_logit_diff_vs_python": logit_diff,
            "max_prob_diff_et_vs_torch": et_prob_diff,
            "expected_confidence": expected["confidence"],
            "dart_confidence": res_pt["confidence"],
            "et_confidence": res_et["confidence"],
        }
        rows.append(row)
        if not row["top1_match"]:
            failures.append(
                f"{name}: top1 beda (python={expected['top1']} dart={res_pt['top1']} et={res_et['top1']})"
            )
        if not row["status_match"]:
            failures.append(
                f"{name}: status beda (python={expected['status']} dart={res_pt['status']} et={res_et['status']})"
            )
        if prob_diff > MAX_PROB_DIFF:
            failures.append(f"{name}: selisih probabilitas {prob_diff:.6f} > {MAX_PROB_DIFF}")
        if et_prob_diff > MAX_PROB_DIFF:
            failures.append(f"{name}: selisih probabilitas ET vs Torch {et_prob_diff:.6f} > {MAX_PROB_DIFF}")

    n = len(rows)
    summary = {
        "num_images": n,
        "top1_match": sum(r["top1_match"] for r in rows),
        "status_match": sum(r["status_match"] for r in rows),
        "max_prob_diff_vs_python": max((r["max_prob_diff_vs_python"] for r in rows), default=0.0),
        "mean_prob_diff_vs_python": float(
            np.mean([r["max_prob_diff_vs_python"] for r in rows]) if rows else 0.0
        ),
        "max_logit_diff_vs_python": max((r["max_logit_diff_vs_python"] for r in rows), default=0.0),
        "max_prob_diff_et_vs_torch": max((r["max_prob_diff_et_vs_torch"] for r in rows), default=0.0),
        "threshold_max_prob_diff": MAX_PROB_DIFF,
        "failures": failures,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(
        json.dumps({"summary": summary, "rows": rows}, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    print(
        f"Gambar: {n} | Top-1 sama: {summary['top1_match']}/{n} | "
        f"Status sama: {summary['status_match']}/{n} | "
        f"max prob diff vs Python: {summary['max_prob_diff_vs_python']:.6f} | "
        f"max prob diff ET vs Torch: {summary['max_prob_diff_et_vs_torch']:.6f}"
    )
    for r in rows:
        print(
            f"  {r['name']:24s} top1 {r['expected_top1']}->{r['dart_top1']}/{r['et_top1']} "
            f"status {r['expected_status']}->{r['dart_status']} "
            f"prob_diff {r['max_prob_diff_vs_python']:.6f} logit_diff {r['max_logit_diff_vs_python']:.4f}"
        )
    if failures:
        for failure in failures:
            print(f"GAGAL: {failure}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
