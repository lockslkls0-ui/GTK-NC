#!/usr/bin/env python3
import json, os, struct

ROOT = os.path.expanduser("~/Caillou_Survival")
print("\n=== 🔬 SUPER-DIAGNOSTIC INTÉGRAL TERRITOIRE & TRIANGULATION GTK-NC ===")

# 1. Inventaire réel sur le disque dur
sources = [
    ("terrain_scelle_rapide.json", "tris", "Côtes & Terre Maître"),
    ("recifs_nc.json", "recifs", "Récifs, Barrière, Platiers & Plages"),
    ("lacs_nc.json", "eau_tris", "Lacs, Barrages, Marais & Piscines"),
    ("relief_nc_couches.json", "relief", "Relief Topographique (Chaîne Centrale)"),
    ("forets_et_arbres_nc.json", "forets_tris", "Massifs Forestiers"),
    ("forets_et_arbres_nc.json", "arbres", "Arbres 2.5D Récoltables"),
    ("couches_completes_nc.json", "routes", "Routes, Pistes & Sentiers"),
    ("couches_completes_nc.json", "bats", "Bâtiments Réels 2.5D"),
    ("rivieres_et_sommets_nc.json", "rivieres", "Fleuves, Rivières & Criques"),
    ("pois_nc.json", "pois", "Magasins, Stations, Police & Hôpitaux")
]

cache = {}
for fn, cle, titre in sources:
    p = os.path.join(ROOT, fn)
    if not os.path.exists(p):
        print(f"✘ {titre:<38} │ FICHIER ABSENT ({fn})")
        continue
    if fn not in cache:
        cache[fn] = json.load(open(p, encoding="utf-8"))
    arr = cache[fn].get(cle, [])
    ex = arr if arr else "VIDE"
    print(f"✔ {titre:<38} │ {len(arr):>7} éléments │ ex={str(ex)[:52]}")

# 2. Vérification des 2 fichiers binaires compilés
for bname in ["nc_monde_propre.bin", "nc_reseau_arbres.bin"]:
    bp = os.path.join(ROOT, "triangulation", bname)
    if os.path.exists(bp):
        print(f"📦 Binaire {bname:<24} │ {os.path.getsize(bp)//1024:>6} Ko")
    else:
        print(f"✘ Binaire {bname:<24} │ ABSENT !")
print("======================================================================\n")
