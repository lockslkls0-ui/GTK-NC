extends Node2D

var animaux := Array()
var fusees := Array()
var _t := 0.0
var _init_fait := false

func _ready():
	z_index = 8

func _peupler_faune(pj : Vector2):
	_init_fait = true
	for i in range(18):
		var a := Dictionary()
		var ang := float(i) * TAU / 18.0
		a["pos"] = pj + Vector2(cos(ang), sin(ang)) * (450.0 + float((i * 173) % 1400))
		a["dir"] = Vector2(cos(ang + 1.0), sin(ang + 1.0))
		a["type"] = "cerf" if i % 2 == 0 else "tortue"
		animaux.append(a)

func lancer_feu_artifice(pos : Vector2):
	var cols := [Color(1.0, 0.25, 0.25), Color(0.25, 0.95, 0.45), Color(1.0, 0.85, 0.18), Color(0.25, 0.78, 1.0)]
	for k in range(5):
		var f := Dictionary()
		f["pos"] = pos + Vector2(rand_range(-240, 240), rand_range(-220, -80))
		f["t"] = 1.4
		f["col"] = cols[k % 4]
		fusees.append(f)

func action_chasse_peche(m):
	if m == null or m.get("joueur") == null: return
	var pj : Vector2 = m.joueur.position
	for i in range(animaux.size() - 1, -1, -1):
		if animaux[i]["pos"].distance_to(pj) < 220.0:
			var tp : String = animaux[i]["type"]
			animaux.remove(i)
			m.vivres += 3; m.gagner_xp(30.0, "Chasse/Pêche")
			if m.get("audio") != null: m.audio.p_ok.play()
			m.hud.flash_msg("🦌 Cerf rusa chassé (+3 Vivres, +30 XP) !" if tp == "cerf" else "🐢 Prise du lagon (+3 Vivres, +30 XP) !")
			return
	var pres_mer := false
	if m.get("carte") != null:
		for pc in m.carte.points_cotes:
			if pc.distance_squared_to(pj) < 12000.0 * 12000.0: pres_mer = true; break
	if pres_mer or (m.joueur.en_vehicule and m.joueur.vehicule_ref != null and "Bateau" in str(m.joueur.vehicule_ref.get_meta("nom"))):
		m.vivres += 2; m.eco.argent += 150; m.gagner_xp(20.0, "Pêche au lagon")
		if m.get("audio") != null: m.audio.p_ok.play()
		m.hud.flash_msg("🎣 Pêche fructueuse dans le lagon (+2 Vivres, +150 F, +20 XP) !")
	else:
		m.hud.flash_msg("ℹ️ Approche d'un cerf en brousse ou du bord de mer pour chasser/pêcher [F10].")

func _process(delta):
	var m = get_parent()
	if m == null or m.get("joueur") == null: return
	var pj : Vector2 = m.joueur.position
	if not _init_fait: _peupler_faune(pj)
	_t += delta
	if _t >= 0.12:
		_t = 0.0
		for a in animaux:
			if a["pos"].distance_to(pj) > 2600.0:
				var ang := rand_range(0, TAU)
				a["pos"] = pj + Vector2(cos(ang), sin(ang)) * 1100.0
			else:
				if randf() < 0.08: a["dir"] = a["dir"].rotated(rand_range(-0.9, 0.9))
				a["pos"] += a["dir"] * 14.0
		for j in range(fusees.size() - 1, -1, -1):
			fusees[j]["t"] -= 0.12
			if fusees[j]["t"] <= 0.0: fusees.remove(j)
		update()

func _draw():
	for a in animaux:
		var p : Vector2 = a["pos"]
		if a["type"] == "cerf":
			draw_circle(p, 11.0, Color(0.56, 0.34, 0.16))
			draw_circle(p + a["dir"] * 10.0, 6.0, Color(0.64, 0.40, 0.20))
		else:
			draw_circle(p, 10.0, Color(0.14, 0.46, 0.34))
	for f in fusees:
		var p : Vector2 = f["pos"]
		var r : float = (1.4 - float(f["t"])) * 110.0
		var c : Color = f["col"]
		for k in range(16):
			var ang := float(k) * TAU / 16.0
			draw_line(p, p + Vector2(cos(ang), sin(ang)) * r, c, 2.5)
