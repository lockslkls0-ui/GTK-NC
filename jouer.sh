#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
command -v godot3 >/dev/null 2>&1 || sudo apt update && sudo apt install -y godot3 python3
mkdir -p triangulation
[ ! -f triangulation/nc_monde_propre.bin ] && python3 triangulation/reparer_et_tuiler_nc.py
[ ! -f triangulation/nc_reseau_arbres.bin ] && python3 triangulation/compiler_reseau_arbres.py
godot3 --path .
