"""Dataset, transformasi, model, dan training ResNet50. CLI: python padi_model.py --stage tl|ft1|ft2"""
import argparse, json, os, random, sys, time
from pathlib import Path

import numpy as np
import pandas as pd
import torch
import torch.nn as nn
import torchvision
from PIL import Image, ImageOps
from torch.utils.data import DataLoader, Dataset
from torchvision import transforms as T

MEAN, STD = (0.485, 0.456, 0.406), (0.229, 0.224, 0.225)

def set_seed(seed):
    random.seed(seed); np.random.seed(seed)
    torch.manual_seed(seed); torch.cuda.manual_seed_all(seed)

def device():
    return torch.device("cuda" if torch.cuda.is_available() else "cpu")

def muat_rgb(path):
    with Image.open(path) as im:
        return ImageOps.exif_transpose(im).convert("RGB")

class TurunResolusi:
    def __init__(self, p=0.2): self.p = p
    def __call__(self, img):
        if random.random() > self.p:
            return img
        s = random.randint(96, 180)
        return img.resize((s, s), Image.BILINEAR).resize(img.size, Image.BICUBIC)

def buat_transform(size=224, latih=False):
    akhir = [T.ToTensor(), T.Normalize(MEAN, STD)]
    if not latih:
        return T.Compose([T.Resize((size, size), antialias=True), *akhir])
    return T.Compose([
        TurunResolusi(),
        T.RandomRotation(15, interpolation=T.InterpolationMode.BILINEAR),
        T.RandomResizedCrop(size, scale=(0.75, 1.0), ratio=(0.9, 1.1), antialias=True),
        T.RandomHorizontalFlip(), T.RandomVerticalFlip(p=0.2),
        T.ColorJitter(brightness=0.2, contrast=0.2, saturation=0.1, hue=0.01),
        T.RandomApply([T.GaussianBlur(3, sigma=(0.1, 1.0))], p=0.1),
        *akhir])

class GambarDataset(Dataset):
    def __init__(self, paths, labels, tf):
        self.paths, self.labels, self.tf = list(paths), list(labels), tf
    def __len__(self): return len(self.paths)
    def __getitem__(self, i):
        return self.tf(muat_rgb(self.paths[i])), int(self.labels[i])

def buat_loader(ds, batch, workers, acak=False, seed=42):
    g = torch.Generator().manual_seed(seed)
    return DataLoader(ds, batch_size=batch, shuffle=acak, num_workers=workers, generator=g,
                      pin_memory=torch.cuda.is_available(), persistent_workers=workers > 0)

def buat_model(n_kelas, pretrained=False):
    w = torchvision.models.ResNet50_Weights.IMAGENET1K_V2 if pretrained else None
    m = torchvision.models.resnet50(weights=w)
    m.fc = nn.Sequential(nn.Dropout(0.3), nn.Linear(m.fc.in_features, n_kelas))
    return m

def atur_beku(m, buka):
    for p in m.parameters():
        p.requires_grad = False
    for nama in ["fc", *buka]:
        for mod in getattr(m, nama).modules():
            if not isinstance(mod, nn.BatchNorm2d):
                for p in mod.parameters(recurse=False):
                    p.requires_grad = True

def mode_latih(m):
    m.train()
    for mod in m.modules():
        if isinstance(mod, nn.BatchNorm2d):
            mod.eval()                       # statistik BatchNorm ImageNet dipertahankan

def autocast():
    cuda = torch.cuda.is_available()
    dtype = torch.bfloat16 if cuda and torch.cuda.is_bf16_supported() else torch.float16
    return torch.autocast("cuda", dtype=dtype, enabled=cuda)

class EarlyStopping:
    def __init__(self, patience, best=float("inf")):
        self.patience, self.best, self.tunggu = patience, best, 0
    def step(self, val_loss):
        membaik = val_loss < self.best - 1e-4
        self.best, self.tunggu = (val_loss, 0) if membaik else (self.best, self.tunggu + 1)
        return membaik
    @property
    def berhenti(self): return self.tunggu >= self.patience

class ModelCheckpoint:
    def __init__(self, path): self.path = Path(path)
    def simpan(self, model, val_loss, kelas, tahap):
        tmp = self.path.with_suffix(".tmp")
        torch.save({"state_dict": model.state_dict(), "val_loss": val_loss, "kelas": kelas, "tahap": tahap}, tmp)
        os.replace(tmp, self.path)

def jalankan_epoch(m, loader, crit, dev, opt=None, scaler=None, tag=""):
    latih = opt is not None
    mode_latih(m) if latih else m.eval()
    total = benar = n = 0
    t0 = time.time()
    with torch.set_grad_enabled(latih):
        for i, (x, y) in enumerate(loader, 1):
            x, y = x.to(dev, non_blocking=True), y.to(dev, non_blocking=True)
            with autocast():
                logits = m(x)
            loss = crit(logits.float(), y)
            if not torch.isfinite(loss):
                raise FloatingPointError("Loss NaN/inf: turunkan learning rate")
            if latih:
                opt.zero_grad(set_to_none=True)
                scaler.scale(loss).backward()
                scaler.step(opt); scaler.update()
            total += loss.item() * len(y); benar += (logits.argmax(1) == y).sum().item(); n += len(y)
            if i == 1 or i % 50 == 0 or i == len(loader):
                print(f"  {tag} batch {i}/{len(loader)} loss {total / n:.4f} ({time.time() - t0:.0f}s)", flush=True)
    return total / n, benar / n

def latih_tahap(cfg, tahap, workers):
    set_seed(cfg["SEED"] + list(cfg["TAHAP"]).index(tahap))
    t = cfg["TAHAP"][tahap]
    kerja, dev = Path(cfg["KERJA"]), device()
    kelas = json.loads((kerja / "label_mapping.json").read_text(encoding="utf-8"))["kelas"]
    df = pd.read_csv(kerja / "manifest.csv", keep_default_na=False)
    df = df[df.alasan == ""]
    tr, va = df[df.split == "train"], df[df.split == "valid"]
    idx = {k: i for i, k in enumerate(kelas)}
    size, bs = cfg["IMG_SIZE"], cfg["BATCH_SIZE"]
    dl_tr = buat_loader(GambarDataset(tr.path, tr.kelas.map(idx), buat_transform(size, True)),
                        bs, workers, True, cfg["SEED"])
    dl_va = buat_loader(GambarDataset(va.path, va.kelas.map(idx), buat_transform(size)), bs, workers)

    ckpt = ModelCheckpoint(kerja / "best_model.pt")
    model = buat_model(len(kelas), pretrained=(tahap == "tl" and cfg["PRETRAINED"]))
    best = float("inf")
    if tahap != "tl":
        data = torch.load(ckpt.path, map_location="cpu", weights_only=True)
        model.load_state_dict(data["state_dict"]); best = data["val_loss"]
    atur_beku(model, t["buka"])
    model.to(dev)

    jumlah = tr.kelas.map(idx).value_counts().reindex(range(len(kelas))).values
    bobot = torch.tensor(np.sqrt(len(tr) / (len(kelas) * jumlah)), dtype=torch.float32, device=dev)
    crit_tr, crit_va = nn.CrossEntropyLoss(weight=bobot), nn.CrossEntropyLoss()
    grup = [{"params": [p for p in model.fc.parameters()], "lr": t["lr_head"]}]
    backbone = [p for nama, p in model.named_parameters() if p.requires_grad and not nama.startswith("fc.")]
    if backbone:
        grup.append({"params": backbone, "lr": t["lr_backbone"]})
    opt = torch.optim.AdamW(grup, weight_decay=1e-4)
    plateau = torch.optim.lr_scheduler.ReduceLROnPlateau(opt, factor=0.3, patience=2, min_lr=1e-7)
    scaler = torch.amp.GradScaler("cuda", enabled=torch.cuda.is_available() and not torch.cuda.is_bf16_supported())
    stop, riwayat = EarlyStopping(t["patience"], best), []
    print(f"[{tahap}] train {len(tr)} | valid {len(va)} | device {dev}", flush=True)
    for ep in range(1, t["epochs"] + 1):
        l1, a1 = jalankan_epoch(model, dl_tr, crit_tr, dev, opt, scaler, f"{tahap} ep{ep} train")
        l2, a2 = jalankan_epoch(model, dl_va, crit_va, dev, tag=f"{tahap} ep{ep} valid")
        lr = opt.param_groups[-1]["lr"]
        plateau.step(l2)
        membaik = stop.step(l2)
        if membaik:
            ckpt.simpan(model, l2, kelas, tahap)
        riwayat.append({"tahap": tahap, "epoch": ep, "loss": l1, "accuracy": a1,
                        "val_loss": l2, "val_accuracy": a2, "lr": lr})
        pd.DataFrame(riwayat).to_csv(kerja / f"history_{tahap}.csv", index=False)
        print(f"[{tahap}] epoch {ep}/{t['epochs']} loss {l1:.4f} acc {a1:.4f} | val_loss {l2:.4f} "
              f"val_acc {a2:.4f}{'  *terbaik*' if membaik else ''}", flush=True)
        if stop.berhenti:
            print(f"[{tahap}] EarlyStopping", flush=True)
            break

@torch.no_grad()
def keluaran(model, paths, size, batch=32, workers=0):
    """Mengembalikan (logits, fitur 2048-d) sebagai numpy."""
    dev = device(); model.to(dev).eval()
    simpan = []
    h = model.avgpool.register_forward_hook(lambda m, i, o: simpan.append(o.flatten(1).float().cpu()))
    logits = []
    for x, _ in buat_loader(GambarDataset(paths, [0] * len(paths), buat_transform(size)), batch, workers):
        with autocast():
            logits.append(model(x.to(dev)).float().cpu())
    h.remove()
    return torch.cat(logits).numpy(), torch.cat(simpan).numpy()

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--config", required=True)
    ap.add_argument("--stage", required=True)
    ap.add_argument("--workers", type=int, default=4)
    a = ap.parse_args()
    latih_tahap(json.loads(Path(a.config).read_text(encoding="utf-8")), a.stage, a.workers)
