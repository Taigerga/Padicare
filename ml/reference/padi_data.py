"""Pemindaian dataset, pemetaan kelas, hashing, dan pengelompokan duplikat."""
import hashlib, re
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
import pandas as pd
from PIL import Image, ImageOps
from scipy.fft import dctn
from tqdm.auto import tqdm

EXT = {".jpg", ".jpeg", ".png", ".bmp", ".webp"}
SPLITS = ("train", "valid", "test")
NEGATIF = "bukan_daun"
KELAS_ASLI = ["Bacterial Leaf Blight", "Blast", "Brown Spot", "Harvest Stage", "Healthy",
              "Hispa Paddy", "Neck Blast", "Sheath Blight", "Tungro"]
NAMA_ID = {"Bacterial Leaf Blight": "Hawar Daun Bakteri", "Blast": "Blas",
           "Brown Spot": "Bercak Cokelat", "Harvest Stage": "Fase Panen", "Healthy": "Sehat",
           "Hispa Paddy": "Hispa Padi", "Neck Blast": "Blas Leher",
           "Sheath Blight": "Busuk Pelepah Daun", "Tungro": "Tungro", NEGATIF: "Bukan Daun Padi"}

def _kunci(s):
    return re.sub(r"[^a-z0-9]", "", re.sub(r"\(.*?\)", "", s).lower())

_PETA = {_kunci(k): k for k in KELAS_ASLI + [NEGATIF]}

def peta_folder(root):
    """{split: {kelas_kanonik: Path}}. Error jika ada kelas asli hilang atau folder tak dikenal."""
    hasil, masalah = {}, []
    for s in SPLITS:
        hasil[s] = {}
        for d in sorted(p for p in (Path(root) / s).iterdir() if p.is_dir()):
            kelas = _PETA.get(_kunci(d.name))
            if kelas is None:
                masalah.append(f"{s}: folder tidak dikenal '{d.name}'")
            elif kelas in hasil[s]:
                masalah.append(f"{s}: dua folder untuk kelas '{kelas}'")
            else:
                hasil[s][kelas] = d
        masalah += [f"{s}: kelas '{k}' tidak ada" for k in KELAS_ASLI if k not in hasil[s]]
    if masalah:
        raise ValueError("Struktur dataset bermasalah:\n- " + "\n- ".join(masalah))
    return hasil

def daftar_gambar(folder):
    return sorted(p for p in Path(folder).rglob("*")
                  if p.is_file() and p.suffix.lower() in EXT and not p.name.startswith("._"))

def _phash_array(a):
    d = dctn(a, norm="ortho")[:8, :8].ravel()
    return d > np.median(d[1:])

def hash_varian(img):
    """pHash untuk 8 orientasi (asli, rotasi, cermin) -> array bool (8, 64)."""
    a = np.asarray(img.convert("L").resize((32, 32), Image.BILINEAR), dtype=np.float32)
    var = [np.rot90(b, k) for b in (a, np.fliplr(a)) for k in range(4)]
    return np.stack([_phash_array(v) for v in var])

def baca_info(path):
    """Metadata satu gambar. Gambar rusak ditandai, tidak menghentikan proses."""
    info = {"path": str(path), "ok": False, "error": "", "format": "", "mode": "", "w": 0, "h": 0,
            "md5": "", "tajam": 0.0, "terang": 0.0, "hash": None}
    try:
        with Image.open(path) as im:
            info.update(format=im.format, mode=im.mode)
            im = ImageOps.exif_transpose(im).convert("RGB")     # load penuh: mendeteksi file terpotong
        info["w"], info["h"] = im.size
        info["md5"] = hashlib.md5(f"{im.size}".encode() + im.tobytes()).hexdigest()
        g = np.asarray(im.convert("L").resize((256, 256)), dtype=np.float32)
        lap = -4 * g[1:-1, 1:-1] + g[:-2, 1:-1] + g[2:, 1:-1] + g[1:-1, :-2] + g[1:-1, 2:]
        info.update(tajam=float(lap.var()), terang=float(g.mean()), hash=hash_varian(im), ok=True)
    except Exception as e:
        info["error"] = f"{type(e).__name__}: {e}"
    return info

def pindai(root, workers=8):
    rows = []
    for s, kelas_map in peta_folder(root).items():
        for kelas, d in kelas_map.items():
            rows += [(str(p), s, kelas) for p in daftar_gambar(d)]
    with ThreadPoolExecutor(workers) as ex:
        info = list(tqdm(ex.map(lambda r: baca_info(r[0]), rows), total=len(rows), desc="Memindai"))
    df = pd.DataFrame(info)
    df["split"] = [r[1] for r in rows]
    df["kelas"] = [r[2] for r in rows]
    return df

def stem_sumber(path):
    """Nama foto sumber pada export Roboflow: 'x_jpg.rf.<hash>.jpg' -> 'x_jpg'."""
    n = Path(path).name
    return n.split(".rf.")[0] if ".rf." in n else None

class UnionFind:
    def __init__(self, n): self.p = list(range(n))
    def cari(self, i):
        while self.p[i] != i:
            self.p[i] = self.p[self.p[i]]
            i = self.p[i]
        return i
    def gabung(self, a, b): self.p[self.cari(a)] = self.cari(b)

def pasangan_phash(hashes, maks_jarak, device="cpu", blok=512):
    """Pasangan (i, j) yang jarak Hamming pHash-nya <= maks_jarak pada salah satu orientasi."""
    import torch
    H = torch.from_numpy(np.stack(hashes)).to(device).float() * 2 - 1        # (N, 8, 64)
    asli = H[:, 0]
    varian = H.reshape(-1, 64).T
    batas = 64 - 2 * maks_jarak
    out = []
    for s in tqdm(range(0, len(H), blok), desc="Membandingkan pHash", leave=False):
        sim = (asli[s:s + blok] @ varian).reshape(-1, len(H), 8).amax(2)
        i, j = torch.nonzero(sim >= batas, as_tuple=True)
        i = i + s
        m = i < j
        out += list(zip(i[m].tolist(), j[m].tolist()))
    return out

def pasangan_cosine(feat, ambang, device="cpu", blok=1024):
    """feat: tensor (N, D) ternormalisasi L2."""
    import torch
    F_ = feat.to(device)
    out = []
    for s in tqdm(range(0, len(F_), blok), desc="Membandingkan fitur", leave=False):
        i, j = torch.nonzero(F_[s:s + blok] @ F_.T >= ambang, as_tuple=True)
        i = i + s
        m = i < j
        out += list(zip(i[m].tolist(), j[m].tolist()))
    return out

def susun_manifest(df, pasangan, pasangan_fitur=()):
    """Tentukan gambar yang dipakai. File TIDAK dihapus; hanya diberi alasan pengecualian.

    Aturan:
    1. File rusak dikeluarkan.
    2. Piksel identik dengan label berbeda: semuanya dikeluarkan (label tidak bisa dipercaya).
    3. Foto asal sama (piksel identik / nama sumber .rf.) lintas split: hanya split prioritas
       tertinggi (test > valid > train) dipakai.
    4. Pada test/valid satu gambar per kelompok; pada train salinan identik dibuang.
    5. Kemiripan pHash dan fitur hanya berlaku untuk pasangan LANGSUNG beda split (tidak berantai,
       karena rantai A~B~C bisa menyatukan ribuan foto yang sebenarnya berbeda).
    """
    df = df.reset_index(drop=True).copy()
    uf = UnionFind(len(df))
    kunci = {}
    for i, r in enumerate(df.itertuples()):
        stem = stem_sumber(r.path)
        for k in [("md5", r.md5), ("rf", r.kelas, stem) if stem else None]:
            if k is None: continue
            if k in kunci: uf.gabung(i, kunci[k])
            else: kunci[k] = i
    df["grup"] = [uf.cari(i) for i in range(len(df))]
    df["alasan"] = ""

    konflik = df.groupby("md5").kelas.nunique()
    df.loc[df.md5.isin(konflik[konflik > 1].index), "alasan"] = "label bertentangan"

    prio = df.split.map({"train": 0, "valid": 1, "test": 2})
    tertinggi = prio[df.alasan == ""].groupby(df.grup).max()
    kalah = (df.alasan == "") & (prio < df.grup.map(tertinggi))
    df.loc[kalah, "alasan"] = "duplikat lintas split"

    sisa = df[df.alasan == ""]
    ev = sisa[sisa.split != "train"]
    df.loc[ev[ev.duplicated("grup")].index, "alasan"] = "duplikat dalam valid/test"
    tr = sisa[sisa.split == "train"]
    df.loc[tr[tr.duplicated("md5")].index, "alasan"] = "salinan identik dalam train"

    dipakai = (df.alasan == "").to_numpy()
    p = prio.to_numpy()
    for daftar, ket in [(pasangan, "mirip (pHash) dengan split lain"),
                        (pasangan_fitur, "mirip (fitur) dengan split lain")]:
        buang = {i if p[i] < p[j] else j for i, j in daftar
                 if p[i] != p[j] and dipakai[i] and dipakai[j]}
        df.loc[sorted(buang), "alasan"] = ket
        dipakai = (df.alasan == "").to_numpy()
    return df
