#!/usr/bin/env python3
import json, os, struct

ROOT = os.path.expanduser("~/Caillou_Survival")
OUT = os.path.join(ROOT, "triangulation", "nc_monde_propre.bin")

def aire_ok(x0, y0, x1, y1, x2, y2, seuil=15.0):
    return abs((x1 - x0)*(y2 - y0) - (y1 - y0)*(x2 - x0)) > seuil

def charger_json(rel):
    p = os.path.join(ROOT, rel)
    return json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}

tous = []
d_ter = charger_json("SAVE_CARTE_PARFAITE_SCELLEE/terrain_scelle_rapide_MASTER.json") or charger_json("terrain_scelle_rapide.json")
for t in d_ter.get("tris", []):
    if len(t) >= 8:
        cx, cy, x0, y0, x1, y1, x2, y2 = t[:8]
        if aire_ok(x0, y0, x1, y1, x2, y2, 20.0):
            tous.append((1, 1, cx, cy, x0, y0, x1, y1, x2, y2))

for r in charger_json("recifs_nc.json").get("recifs", []):
    if len(r) >= 8:
        cx, cy, x0, y0, x1, y1, x2, y2 = r[:8]
        if aire_ok(x0, y0, x1, y1, x2, y2, 10.0):
            tous.append((2, int(r[-1]) if len(r) > 8 else 1, cx, cy, x0, y0, x1, y1, x2, y2))

for rl in charger_json("relief_nc_couches.json").get("relief", []):
    if len(rl) >= 9:
        cx, cy, x0, y0, x1, y1, x2, y2 = rl[:8]
        if aire_ok(x0, y0, x1, y1, x2, y2, 15.0):
            tous.append((3, int(rl[-1]), cx, cy, x0, y0, x1, y1, x2, y2))

for fo in charger_json("forets_et_arbres_nc.json").get("forets_tris", []):
    if len(fo) >= 8:
        cx, cy, x0, y0, x1, y1, x2, y2 = fo[:8]
        if aire_ok(x0, y0, x1, y1, x2, y2, 15.0):
            tous.append((4, 1, cx, cy, x0, y0, x1, y1, x2, y2))

for lt in charger_json("lacs_nc.json").get("eau_tris", []):
    if len(lt) >= 9:
        cx, cy, x0, y0, x1, y1, x2, y2 = lt[:8]
        if aire_ok(x0, y0, x1, y1, x2, y2, 5.0):
            tous.append((5, int(lt[-1]), cx, cy, x0, y0, x1, y1, x2, y2))

with open(OUT, "wb") as f:
    f.write(struct.pack("<I", len(tous)))
    for row in tous:
        f.write(struct.pack("<BBffffffff", *row))

print(f"✔ TRIANGULATION COMPILÉE : {len(tous)} triangles valides ({os.path.getsize(OUT)//1024} Ko)")
