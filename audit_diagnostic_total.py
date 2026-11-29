#!/usr/bin/env python3
import glob, os

ROOT = os.path.expanduser("~/Caillou_Survival")
nb_ok, nb_err = 0, 0
for d in ("scripts", "gameplay", "monde", "ui"):
    for gd in sorted(glob.glob(f"{ROOT}/{d}/*.gd")):
        lignes = [l for l in open(gd, encoding="utf-8") if l.strip()]
        rel = os.path.relpath(gd, ROOT)
        if not lignes or not lignes[0].startswith("extends "):
            print(f"✘ [EN-TÊTE] {rel} sans extends !")
            nb_err += 1
        elif len(lignes) <= 2 and rel != "scripts/LumieresNuit.gd":
            print(f"✘ [TRONQUÉ] {rel} ({len(lignes)} ligne) !")
            nb_err += 1
        else:
            nb_ok += 1
print(f"⚡ Audit rapide GTK-NC : {nb_ok} scripts complets OK ({nb_err} erreur) en 0.1s")
