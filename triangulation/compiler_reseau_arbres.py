#!/usr/bin/env python3
import json, os, struct

ROOT = os.path.expanduser("~/Caillou_Survival")
OUT = os.path.join(ROOT, "triangulation", "nc_reseau_arbres.bin")

def charger_json(rel):
    p = os.path.join(ROOT, rel)
    return json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}

cc = charger_json("couches_completes_nc.json")
routes = [tuple(r[:5]) for r in cc.get("routes", []) if len(r) >= 5]
bats = [tuple(b[:4]) for b in cc.get("bats", []) if len(b) >= 4]
rivs = [(rv[0], rv[1], rv[2], rv[3], rv[4] if len(rv) > 4 else 65.0) for rv in charger_json("rivieres_et_sommets_nc.json").get("rivieres", []) if len(rv) >= 4]
arbres = [(ar[0], ar[1], ar[2], int(ar[3])) for ar in charger_json("forets_et_arbres_nc.json").get("arbres", []) if len(ar) >= 4]

with open(OUT, "wb") as f:
    f.write(struct.pack("<IIII", len(routes), len(bats), len(rivs), len(arbres)))
    for row in routes: f.write(struct.pack("<fffff", *row))
    for row in bats: f.write(struct.pack("<ffff", *row))
    for row in rivs: f.write(struct.pack("<fffff", *row))
    for row in arbres: f.write(struct.pack("<fffB", *row))

print(f"✔ RÉSEAU & ARBRES COMPILÉS ({os.path.getsize(OUT)//1024} Ko) : {len(routes)} routes | {len(bats)} bâtiments | {len(rivs)} rivières | {len(arbres)} arbres")
