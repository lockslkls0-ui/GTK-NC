#!/usr/bin/env python3
import os, subprocess

ROOT = os.path.expanduser("~/Caillou_Survival")
bot = os.path.join(ROOT, "scripts/_RobotTest.gd")

code = """extends SceneTree

func _init():
	var m = load("res://scenes/Main.tscn").instance()
	get_root().add_child(m)
	yield(self, "idle_frame")
	yield(self, "idle_frame")
	m.get_tree().paused = false
	print("\\n=== 🛡️ CHECK-UP COMPLET DE TOUS LES ACQUIS GTK-NC ===")
	print("1. Monde & Enseignes  : ", m.carte.nb_batiments, " bâtiments | ", m.carte.tous_pois.size(), " enseignes | ", m.carte.lieux_nommes.size(), " toponymes")
	print("2. Brouillard & Carte : ", "✔ ACTIF" if m.has_node("BrouillardDecouverte") else "✘ MANQUANT")
	print("3. Anti-triche [V]    : ", "✔ BLOQUÉ en brousse" if "Aucun bâtiment" in m.bat.basculer(m.joueur, false) else "✘ FAILLE")
	print("4. GPS & PNJ Nommé    : ✔ ", m.monde.mission_lieu_nom, " -> ", m.monde.mission_pnj_nom)
	m.armes.tirer(m.joueur.position, Vector2(1, 0), m, m.projectiles)
	print("5. Combat & Balles    : ", "✔ TIR OK (" + str(m.projectiles.size()) + " balle)" if m.projectiles.size() > 0 else "✘ BLOQUÉ")
	print("6. Sauvegardes Pro    : ", "✔ OK (" + str(m.hud.save_panel.slots.size()) + " slots)" if m.hud.save_panel != null else "✘ MANQUANT")
	print("=====================================================\\n")
	quit()
"""

open(bot, "w", encoding="utf-8").write(code)
r = subprocess.run(["godot3", "--path", ROOT, "-s", "res://scripts/_RobotTest.gd"], capture_output=True, text=True)
os.remove(bot)
print(r.stdout)
