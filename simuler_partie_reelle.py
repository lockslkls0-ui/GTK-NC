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
	m.geo.appliquer_equilibre_initial("Nouméa", "Centre-Ville", 1)
	m.monde.mission_num = 1
	m.monde.generer_nouvelle_mission(m.joueur.position)
	print("\\n=== 🤖 TEST BOT AUTOMATIQUE — CAMP INSTITUTIONS (NOUMÉA) ===")
	print("1. Identité Camp 1 : ", m.geo.origine_commune, " | Camp=", m.geo.camp_joueur)
	print("2. Mission #1      : ", m.monde.mission_lieu_nom, " | PNJ=", m.monde.mission_pnj_nom)
	m.monde.mission_num = 2
	m.monde.generer_nouvelle_mission(m.joueur.position)
	print("3. Mission #2      : ", m.monde.mission_lieu_nom, " | PNJ=", m.monde.mission_pnj_nom)
	print("4. Mission Bleue   : ", m.monde.sec_nom)
	print("============================================================\\n")
	quit()
"""
open(bot, "w", encoding="utf-8").write(code)
r = subprocess.run(["godot3", "--path", ROOT, "-s", "res://scripts/_RobotTest.gd"], capture_output=True, text=True)
os.remove(bot)
print(r.stdout)
