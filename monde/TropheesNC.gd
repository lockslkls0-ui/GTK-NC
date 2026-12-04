extends CanvasLayer

var main_ref = null
var trophees := Array()
var debloques := Dictionary()
var panel : ColorRect
var box_liste : VBoxContainer
var lbl_stats : Label
var _t_check := 0.0

func _ready():
	layer = 29
	_generer_1020_trophees()
	_creer_ui()

func _add_t(id : String, titre : String, diff : String, cat : String, cible : float, prime : int):
	var d := Dictionary()
	d["id"] = id; d["titre"] = titre; d["diff"] = diff; d["cat"] = cat; d["cible"] = cible; d["prime"] = prime
	trophees.append(d)

func _generer_1020_trophees():
	var communes := ["Houaïlou","Nouméa","Dumbéa","Païta","Le Mont-Dore","Yaté","Île des Pins","Boulouparis","La Foa","Sarraméa","Farino","Moindou","Bourail","Poya","Pouembout","Koné","Voh","Kaala-Gomen","Koumac","Poum","Bélep","Ouégoa","Pouébo","Hienghène","Touho","Poindimié","Ponérihouen","Kouaoua","Canala","Thio","Lifou","Maré","Ouvéa"]
	for c in communes:
		for p in [65, 75, 85, 95, 100]:
			var diff := "🥉 Facile" if p <= 30 else ("🥈 Moyen" if p <= 70 else "🥇 Difficile")
			_add_t("geo_" + c + "_" + str(p), "Influence " + c + " (" + str(p) + "%)", diff, "geo_" + c, float(p), p * 15)
	for i in range(1, 251):
		var diff := "🥉 Facile" if i <= 60 else ("🥈 Moyen" if i <= 170 else "🥇 Difficile")
		_add_t("bois_" + str(i), "Bûcheron du Caillou #" + str(i) + " (" + str(i * 25) + " Bois)", diff, "bois", float(200 + i * 60), 100 + i * 5)
	for i in range(1, 221):
		var diff := "🥉 Facile" if i <= 50 else ("🥈 Moyen" if i <= 150 else "🥇 Difficile")
		_add_t("arg_" + str(i), "Fortune Calédonienne #" + str(i) + " (" + str(i * 1500) + " F)", diff, "argent", float(5000 + i * 4500), 150 + i * 10)
	for i in range(1, 121):
		var diff := "🥉 Facile" if i <= 25 else ("🥈 Moyen" if i <= 75 else "🥇 Difficile")
		_add_t("niv_" + str(i), "Maître Survivant Niveau " + str(i + 1), diff, "niveau", float(i + 1), 250 + i * 20)
	for i in range(1, 100):
		var diff := "🥉 Facile" if i <= 25 else ("🥈 Moyen" if i <= 65 else "🥇 Difficile")
		_add_t("met_" + str(i), "Ferrailleur de Brousse #" + str(i) + " (" + str(i * 15) + " Métal)", diff, "metal", float(100 + i * 35), 120 + i * 8)

func _creer_ui():
	panel = ColorRect.new(); panel.color = Color(0.04, 0.08, 0.13, 0.97)
	panel.rect_position = Vector2(220, 75); panel.rect_size = Vector2(840, 560); panel.visible = false
	add_child(panel)
	var t := Label.new(); t.text = "🏆 SALLE DES 1 020 TROPHÉES — GTK-NC [H]"; t.rect_position = Vector2(24, 16); t.add_color_override("font_color", Color(1.0, 0.88, 0.25)); panel.add_child(t)
	var b_cl := Button.new(); b_cl.text = "❌ Fermer [H]"; b_cl.rect_position = Vector2(680, 12); b_cl.rect_size = Vector2(136, 36); b_cl.focus_mode = 0
	b_cl.connect("pressed", self, "basculer"); panel.add_child(b_cl)
	lbl_stats = Label.new(); lbl_stats.rect_position = Vector2(24, 52); panel.add_child(lbl_stats)
	var sc := ScrollContainer.new(); sc.rect_position = Vector2(24, 86); sc.rect_size = Vector2(792, 450); panel.add_child(sc)
	box_liste = VBoxContainer.new(); box_liste.size_flags_horizontal = 3; sc.add_child(box_liste)

func basculer():
	panel.visible = not panel.visible
	if panel.visible: rafraichir()

func rafraichir():
	for c in box_liste.get_children(): c.queue_free()
	lbl_stats.text = "Trophées débloqués : " + str(debloques.size()) + " / " + str(trophees.size()) + " (" + str(int((float(debloques.size()) / max(1.0, float(trophees.size()))) * 100.0)) + "%)"
	var shown := 0
	for tr in trophees:
		var ok : bool = debloques.has(tr["id"])
		if ok or shown < 60:
			var l := Label.new()
			l.text = ("✅ " if ok else "🔒 ") + tr["diff"] + " | " + tr["titre"] + " (+" + str(tr["prime"]) + " F)"
			l.add_color_override("font_color", Color(0.35, 1.0, 0.55) if ok else Color(0.75, 0.80, 0.86))
			box_liste.add_child(l)
			if not ok: shown += 1

func _process(delta):
	_t_check += delta
	if _t_check < 1.2: return
	_t_check = 0.0
	var m = main_ref if main_ref != null else get_parent()
	if m == null or m.get("eco") == null: return
	var inf_map := Dictionary()
	if m.get("geo") != null:
		for cm in m.geo.communes: inf_map[cm["nom"]] = float(cm["inf"])
	for tr in trophees:
		var tid : String = tr["id"]
		if debloques.has(tid): continue
		var cat : String = tr["cat"]
		var val := 0.0
		if cat == "bois": val = float(m.bois)
		elif cat == "metal": val = float(m.metal)
		elif cat == "argent": val = float(m.eco.argent)
		elif cat == "niveau": val = float(m.niveau)
		elif cat.begins_with("geo_"): val = float(inf_map.get(cat.substr(4), 0.0))
		if val >= float(tr["cible"]):
			debloques[tid] = true
			if tr["cat"] != "argent": if tr["cat"] != "argent": m.eco.argent += int(tr["prime"])
			if m.get("hud") != null: m.hud.flash_msg("🏆 TROPHÉE DÉBLOQUÉ : " + tr["titre"] + " (+" + str(tr["prime"]) + " F) !", 4.5)
			if m.get("audio") != null: m.audio.p_ok.play()
			break
