"""Menyalin gambar bukan_daun dari folder lokal ke dataset, merata per subfolder."""
import hashlib, random
from pathlib import Path

import pandas as pd
from PIL import Image, ImageOps
from tqdm.auto import tqdm

import padi_data as pdm

KOLOM = ["file", "split", "kategori", "asal", "sumber", "lisensi"]

def kandidat(cfg):
    akar = Path(cfg["SUMBER_NEGATIF"])
    per = {}
    for p in pdm.daftar_gambar(akar):
        rel = p.relative_to(akar)
        per.setdefault(rel.parts[0] if len(rel.parts) > 1 else "campuran", []).append(p)
    rng = random.Random(cfg["SEED"])
    for k in sorted(per):
        rng.shuffle(per[k])
    return per

def bergiliran(per):
    """Satu gambar dari tiap subfolder secara bergantian."""
    antre = [(k, iter(per[k])) for k in sorted(per)]
    while antre:
        for item in list(antre):
            p = next(item[1], None)
            if p is None:
                antre.remove(item)
            else:
                yield item[0], p

def ukuran_padi(cfg):
    """Sisi gambar padi bila seragam persegi, selain itu None."""
    peta = pdm.peta_folder(cfg["DATASET"])["train"]
    ukuran = []
    for k in pdm.KELAS_ASLI:
        for p in pdm.daftar_gambar(peta[k])[:20]:
            try:
                with Image.open(p) as im:
                    ukuran.append(im.size)
            except Exception:
                pass
    (w, h) = max(set(ukuran), key=ukuran.count)
    return w if w == h and ukuran.count((w, h)) >= 0.8 * len(ukuran) else None

def isi(cfg, target):
    """Kembalikan (catatan, daftar_path_ood)."""
    kerja, data = Path(cfg["KERJA"]), Path(cfg["DATASET"])
    csv = kerja / "sumber_negatif.csv"
    lama = pd.read_csv(csv) if csv.exists() else pd.DataFrame(columns=KOLOM)
    buatan = set(lama.file)
    tujuan = {s: pdm.peta_folder(data)[s].get(pdm.NEGATIF, data / s / pdm.NEGATIF) for s in pdm.SPLITS}
    for s, d in tujuan.items():
        asing = [p for p in pdm.daftar_gambar(d) if p.relative_to(data).as_posix() not in buatan] if d.exists() else []
        if asing:
            raise RuntimeError(f"{d} berisi {len(asing)} file di luar catatan notebook (sisa percobaan lama?). "
                               "Hapus folder bukan_daun tersebut di train, valid, dan test, lalu jalankan ulang.")
    berkas_tolak = kerja / "negatif_ditolak.txt"
    berkas_tolak.touch()
    tolak = {x.strip() for x in berkas_tolak.read_text(encoding="utf-8").splitlines() if x.strip()}

    per = kandidat(cfg)
    ood_nama = set(cfg["FOLDER_OOD"])
    ood = [str(p) for k in sorted(ood_nama & set(per)) for p in per[k][:cfg["OOD_PER_FOLDER"]]]
    latih = {k: v for k, v in per.items() if k not in ood_nama}
    if not latih:
        raise RuntimeError(f"Tidak ada gambar di {cfg['SUMBER_NEGATIF']}")
    print(f"Subfolder dipakai: {len(latih)} | gambar tersedia: {sum(map(len, latih.values()))}")

    # urutan split diselang-seling agar tiap split mendapat campuran jenis yang sama
    urutan = sorted(((i + 0.5) / target[s], s) for s in pdm.SPLITS for i in range(target[s]))
    ukuran, sumber_gbr, rows, md5 = ukuran_padi(cfg), bergiliran(latih), [], set()
    for d in tujuan.values():
        d.mkdir(exist_ok=True)
    try:
        for _, split in tqdm(urutan, desc="Menyalin bukan_daun"):
            for kategori, asal in sumber_gbr:
                nama = f"neg_{hashlib.sha1(asal.relative_to(cfg['SUMBER_NEGATIF']).as_posix().encode()).hexdigest()[:16]}.jpg"
                if nama in tolak:
                    continue
                try:
                    with Image.open(asal) as im:
                        im = ImageOps.exif_transpose(im).convert("RGB")
                except Exception as e:
                    print(f"Dilewati (rusak): {asal} - {e}")
                    continue
                kunci = hashlib.md5(im.tobytes()).hexdigest()
                if kunci in md5:
                    continue
                md5.add(kunci)
                keluar = tujuan[split] / nama
                rel = keluar.relative_to(data).as_posix()
                if not (rel in buatan and keluar.exists()):
                    if ukuran:
                        im = im.resize((ukuran, ukuran), Image.BICUBIC)
                    buatan.add(rel)
                    im.save(keluar, "JPEG", quality=92)
                rows.append({"file": rel, "split": split, "kategori": kategori, "asal": str(asal),
                             "sumber": cfg["SUMBER_NEGATIF_KET"], "lisensi": cfg["LISENSI_NEGATIF"]})
                break
    except BaseException:
        # dihentikan di tengah jalan: tetap catat semua file buatan agar bisa dilanjutkan
        pd.concat([lama, pd.DataFrame({"file": sorted(buatan - set(lama.file))})]).to_csv(csv, index=False)
        raise
    baru = pd.DataFrame(rows, columns=KOLOM)
    for f in buatan - set(baru.file):              # hanya salinan buatan notebook yang dihapus
        (data / f).unlink(missing_ok=True)
    baru.to_csv(csv, index=False)
    return baru, ood
