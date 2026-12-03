#!/usr/bin/env python3
import json, math, os

root = os.path.expanduser("~/Caillou_Survival")
print("\n=== 🔬 AUDIT SPÉCIAL TRIANGULATION & COUCHES GÉOGRAPHIQUES GTK-NC ===")

# 1. Terrain principal (terrain_scelle_rapide.json)
p_ter = f"{root}/terrain_scelle_rapide.json"
tris = json.load(open(p_ter, encoding="utf-8")).get("tris", []) if os.path.exists(p_ter) else []
plats_ter = 0
for t in tris:
    _, _, x0, y0, x1, y1, x2, y2 = t[:8]
    if abs((x1 - x0)*(y2 - y0) - (y1 - y0)*(x2 - x0)) <= 10.0:
        plats_ter += 1
print(f"🗺️  Terrain Monde     : {len(tris)} triangles | Plats/Invalides (<=10 px²) : {plats_ter}")

# 2. Couches complètes (récifs, forêts, routes/sentiers, rivières, bâtiments, sommets)
p_cc = f"{root}/couches_completes_nc.json"
cc = json.load(open(p_cc, encoding="utf-8")) if os.path.exists(p_cc) else {}
recifs = cc.get("recifs", [])
plats_rec = sum(1 for r in recifs if abs((r[4]-r[2])*(r[7]-r[3]) - (r[5]-r[3])*(r[6]-r[2])) <= 10.0)
routes = cc.get("routes", [])
pistes = sum(1 for r in routes if r[4] <= 35.0)
forets = cc.get("forets", [])
forets_ok = sum(1 for f in forets if f[2] > 0 and f[3] > 0)
bats = cc.get("bats", [])
bats_ok = sum(1 for b in bats if b[2] > 0 and b[3] > 0)
rivs = cc.get("rivieres", [])
soms = cc.get("sommets", [])

print(f"🪸  Récifs & Patates  : {len(recifs)} triangles | Plats/Invalides (<=10 px²) : {plats_rec}")
print(f"🛣️  Routes & Sentiers : {len(routes)} segments ({len(routes)-pistes} routes | {pistes} pistes/sentiers)")
print(f"🌲  Forêts & Massifs  : {len(forets)} polygones | Valides : {forets_ok}")
print(f"🏠  Bâtiments réels   : {len(bats)} emprises | Valides : {bats_ok}")
print(f"🌊  Cours d'eau       : {len(rivs)} segments")
print(f"⛰️  Sommets relief    : {len(soms)} sommets")

# 3. Toponymes & Carte Menu [M]
p_topo = f"{root}/nc_toponymes.json"
topos = json.load(open(p_topo, encoding="utf-8")).get("toponymes", []) if os.path.exists(p_topo) else []
p_map = f"{root}/nc_carte_rapide.json"
t_map = json.load(open(p_map, encoding="utf-8")).get("tris_map", []) if os.path.exists(p_map) else []
plats_map = sum(1 for m in t_map if abs((m[2]-m[0])*(m[5]-m[1]) - (m[3]-m[1])*(m[4]-m[0])) <= 0.5)

print(f"📍  Toponymes NC      : {len(topos)} lieux officiels")
print(f"🧭  Carte Menu [M]    : {len(t_map)} triangles | Plats/Invalides (<=0.5 px²) : {plats_map}")
print("======================================================================\n")
