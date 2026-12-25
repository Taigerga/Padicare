"""Inferensi untuk aplikasi web.
    from padi_infer import Pendeteksi
    hasil = Pendeteksi("folder_artefak").prediksi("foto.jpg")
"""
import json
from pathlib import Path

import numpy as np
import torch
from PIL import Image

import padi_model as pm

NEGATIF = "bukan_daun"

def softmax(z):
    z = z - z.max(1, keepdims=True)
    e = np.exp(z)
    return e / e.sum(1, keepdims=True)

def energi(z):
    m = z.max(1, keepdims=True)
    return -(m[:, 0] + np.log(np.exp(z - m).sum(1)))

def putuskan(logits, kelas, T, ambang_conf, ambang_energi):
    """-> (prediksi, confidence, status). Urutan aturan: bukan_daun, keyakinan, energi."""
    p = softmax(logits / T)
    pred, conf = p.argmax(1), p.max(1)
    status = np.full(len(pred), "DITERIMA", dtype=object)
    status[energi(logits) > ambang_energi] = "OBJEK_ASING"
    status[conf < ambang_conf] = "TIDAK_YAKIN"
    status[pred == kelas.index(NEGATIF)] = "BUKAN_DAUN"
    return pred, conf, status

class Pendeteksi:
    def __init__(self, folder="."):
        folder = Path(folder)
        self.cfg = json.loads((folder / "model_config.json").read_text(encoding="utf-8"))
        label = json.loads((folder / "label_mapping.json").read_text(encoding="utf-8"))
        self.kelas, self.nama_id = label["kelas"], label["nama_indonesia"]
        data = torch.load(folder / "best_model.pt", map_location="cpu", weights_only=True)
        if data["kelas"] != self.kelas:
            raise ValueError("Urutan kelas checkpoint tidak cocok dengan label_mapping.json")
        self.model = pm.buat_model(len(self.kelas))
        self.model.load_state_dict(data["state_dict"])
        self.model.to(pm.device()).eval()
        self.tf = pm.buat_transform(self.cfg["img_size"])

    @torch.no_grad()
    def prediksi(self, gambar):
        """gambar: path, file-like (upload web), atau PIL.Image."""
        try:
            img = gambar.convert("RGB") if isinstance(gambar, Image.Image) else pm.muat_rgb(gambar)
        except Exception as e:
            return {"status": "ERROR", "pesan": f"Gambar tidak bisa dibaca: {e}"}
        x = self.tf(img).unsqueeze(0).to(pm.device())
        with pm.autocast():
            logits = self.model(x).float().cpu().numpy()
        c = self.cfg
        pred, conf, status = putuskan(logits, self.kelas, c["temperature"], c["ambang_confidence"],
                                      c["ambang_energi"])
        p = softmax(logits / c["temperature"])[0]
        kelas, st = self.kelas[pred[0]], status[0]
        pesan = {
            "DITERIMA": f"Terdeteksi: {kelas} ({self.nama_id[kelas]}), keyakinan {conf[0]:.1%}.",
            "BUKAN_DAUN": "Gambar ditolak: bukan daun/tanaman padi. Unggah foto padi yang jelas.",
            "TIDAK_YAKIN": f"Tidak dapat dipastikan (keyakinan {conf[0]:.1%} di bawah ambang). "
                           "Foto ulang dari dekat dengan cahaya cukup, atau konsultasikan ke ahli.",
            "OBJEK_ASING": "Gambar ditolak: tampak di luar data yang dikenal model, kemungkinan bukan padi.",
        }[st]
        return {"status": st, "pesan": pesan, "kelas": kelas if st == "DITERIMA" else None,
                "kelas_teratas": kelas, "confidence": float(conf[0]),
                "top3": [(self.kelas[i], float(p[i])) for i in np.argsort(p)[::-1][:3]]}
