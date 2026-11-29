#!/usr/bin/env python3
import glob, os, subprocess

ROOT = os.path.expanduser("~/Caillou_Survival")
print("\n=== 🔬 AUDIT TOTAL GTK-NC (SCRIPTS, MONDE, UI, GPS & RUNTIME) ===")
dossiers = Array = ["scripts", "gameplay", "monde", "ui"]
nb_ok, nb_err = 0, 0
for d in dossiers:
    for gd in sorted(glob.glob(f"{ROOT}/{d}/*.gd")):
        r = subprocess.run(["godot3", "--path", ROOT, "--check-only", "-s", gd], capture_output=True, text=True)
        if r.returncode != 0 or "SCRIPT ERROR" in r.stderr:
            print(f"✘ [SYNTAXE] {os.path.relpath(gd, ROOT)} -> {r.stderr.strip().splitlines()[-1]}")
            nb_err += 1
        else:
            nb_ok += 1
print(f"✔ [1. SYNTAXE] {nb_ok} scripts vérifiés ({nb_err} erreur)")
rt = subprocess.run(["godot3", "--path", ROOT, "--quit"], capture_output=True, text=True)
errs = [l for l in rt.stderr.splitlines() if "SCRIPT ERROR:" in l]
print(f"{'✔' if not errs else '✘'} [2. RUNTIME] {len(errs)} erreur(s) GDScript au démarrage" + (f" -> {errs[0]}" if errs else ""))
