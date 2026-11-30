extends Node2D

const DrapNC = preload("res://monde/DrapeauxNC.gd")

var avant_postes := Array()
var evenement_actif = null
var _t_event := 28.0
var _t_draw := 0.0

func _ready():
	z_index = 14
	var m = get_parent()
	if m != null and m.get("geo") != null:
		for c in m.geo.communes:
			var ap := Dictionary()
			ap["nom"] = c["nom"]
			ap["pos"] = c["pos"] + Vector2(650.0, -420.0)
			ap["libere"] = (c["inf"] >= 85.0)
			ap["garnison_spawn"] = false
			avant_postes.append(ap)

func _process(delta):
	var m = get_parent()
	if m == null or m.get("joueur") == null: return
	var pj : Vector2 = m.joueur.position

	# 1. Avant-Postes des 33 communes
	for ap in avant_postes:
		if ap["libere"]: continue
		var d : float = pj.distance_to(ap["pos"])
		if d < 1400.0 and not ap["garnison_spawn"]:
			ap["garnison_spawn"] = true
			if m.get("pop") != null:
				for k in range(4):
					m.pop.spawn_ennemi(ap["pos"] + Vector2(cos(k * 1.5) * 140.0, sin(k * 1.5) * 140.0), m.vague + 1)
			m.hud.flash_msg("🏴 AVANT-POSTE ENNEMI : Garnison de " + str(ap["nom"]) + " repérée ! Neutralise les gardes et approche du drapeau !")
		elif d < 110.0 and ap["garnison_spawn"]:
			var gardes := 0
			if m.get("pop") != null:
				for en in m.pop.ennemis:
					if is_instance_valid(en) and en.position.distance_to(ap["pos"]) < 650.0: gardes += 1
			if gardes == 0:
				ap["libere"] = true
				m.eco.argent += 2500; m.metal += 25; m.gagner_xp(200.0, "Avant-Poste " + str(ap["nom"]))
				if m.get("audio") != null: m.audio.p_ok.play()
				if m.get("geo") != null: m.geo.ajouter_influence(ap["pos"], 35.0, "Avant-Poste libéré !")
				m.hud.flash_msg("🏆 AVANT-POSTE DE " + str(ap["nom"]).to_upper() + " LIBÉRÉ ! (+35% Influence, +2500 F, +200 XP)", 6.0)

	# 2. Événements dynamiques aléatoires autour du joueur
	if evenement_actif == null:
		_t_event -= delta
		if _t_event <= 0.0:
			_t_event = 65.0
			_lancer_evenement(m, pj)
	else:
		_maj_evenement(m, pj, delta)

	_t_draw += delta
	if _t_draw >= 0.12:
		_t_draw = 0.0; update()

func _lancer_evenement(m, pj : Vector2):
	var ang := rand_range(0, TAU)
	var pos_ev := pj + Vector2(cos(ang), sin(ang)) * 780.0
	var types := Array(["convoi", "embuscade", "largage"])
	var tp : String = types[randi() % 3]
	evenement_actif = {"type": tp, "pos": pos_ev, "t": 90.0}
	if tp == "convoi":
		m.hud.flash_msg("🚚 ALERTE RADIO : Convoi de ravitaillement adverse repéré à ~50m ! Intercepte-le pour le butin !", 6.0)
		if m.get("pop") != null:
			for _i in range(3): m.pop.spawn_ennemi(pos_ev, m.vague)
	elif tp == "embuscade":
		m.hud.flash_msg("🆘 APPEL DE DÉTRESSE : Un cousin est pris en embuscade tout près ! Porte-lui secours !", 6.0)
		if m.get("pop") != null:
			for _j in range(3): m.pop.spawn_ennemi(pos_ev, m.vague)
	else:
		m.hud.flash_msg("📦 LARGAGE AÉRIEN : Une caisse fumigène dorée vient d'atterrir à proximité !", 6.0)

func _maj_evenement(m, pj : Vector2, delta : float):
	evenement_actif["t"] -= delta
	if evenement_actif["t"] <= 0.0:
		evenement_actif = null; return
	var pe : Vector2 = evenement_actif["pos"]
	var tp : String = evenement_actif["type"]
	if pj.distance_to(pe) < 120.0:
		var en_proches := 0
		if m.get("pop") != null:
			for en in m.pop.ennemis:
				if is_instance_valid(en) and en.position.distance_to(pe) < 480.0: en_proches += 1
		if en_proches == 0:
			if tp == "convoi":
				m.eco.argent += 1800; m.metal += 40; m.armes.reserve += 80; m.gagner_xp(140.0, "Convoi intercepté")
				m.hud.flash_msg("💰 CONVOI PILLÉ ! +1800 F, +40 Métal, +80 Munitions & +140 XP !", 6.0)
			elif tp == "embuscade":
				var a = KinematicBody2D.new(); a.collision_layer = 4; a.collision_mask = 2; a.position = pe
				a.add_child(m.pop.creer_humain_style(Color(0.30, 0.17, 0.10), Color(0.18, 0.68, 0.36), false))
				var col = CollisionShape2D.new(); var sh = CircleShape2D.new(); sh.radius = 15.0; col.shape = sh; a.add_child(col)
				a.set_meta("recrute", true); a.set_meta("cd", 0.0); a.set_meta("dir", Vector2(1, 0))
				m.pop.add_child(a); m.pop.allies.append(a); m.gagner_xp(130.0, "Cousin sauvé")
				m.hud.flash_msg("🤝 COUSIN SAUVÉ ! Il rejoint gratuitement ton escouade (+130 XP) !", 6.0)
			else:
				var arme_n : String = m.armes.debloquer_prochaine_arme()
				m.eco.explosifs += 2; m.gagner_xp(120.0, "Largage récupéré")
				m.hud.flash_msg("🎁 LARGAGE RÉCUPÉRÉ ! +2 Bombes & Déblocage : " + arme_n + " !", 6.0)
			if m.get("audio") != null: m.audio.p_ok.play()
			if m.get("geo") != null: m.geo.ajouter_influence(pe, 10.0, "Événement résolu")
			evenement_actif = null

func _draw():
	var m = get_parent()
	if m == null or m.get("joueur") == null: return
	var pj : Vector2 = m.joueur.position
	for ap in avant_postes:
		var p : Vector2 = ap["pos"]
		if p.distance_squared_to(pj) < 16000000.0:
			var col_f := Color(0.18, 0.90, 0.42) if ap["libere"] else Color(0.95, 0.22, 0.22)
			draw_circle(p, 58.0, Color(col_f.r, col_f.g, col_f.b, 0.22))
			draw_line(p, p + Vector2(0, -52), Color.white, 3.0)
			var camp_j : int = m.geo.camp_joueur if m.get("geo") != null else 0
			var est_kanaky_flag : bool = (camp_j == 0)
			if est_kanaky_flag:
				DrapNC.dessiner_drapeau_kanaky(self, p + Vector2(2, -52), 44.0, 26.0)
			else:
				DrapNC.dessiner_drapeau_kanaky(self, p + Vector2(2, -52), 42.0, 24.0)
	if evenement_actif != null:
		var pe : Vector2 = evenement_actif["pos"]
		draw_circle(pe, 46.0, Color(1.0, 0.78, 0.15, 0.35))
		draw_rect(Rect2(pe - Vector2(18, 18), Vector2(36, 36)), Color(0.98, 0.82, 0.18))
