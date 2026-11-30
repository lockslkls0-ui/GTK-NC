extends CanvasLayer

var main_ref = null
var panel : ColorRect
var box_liste : VBoxContainer
var lbl_entete : Label
var historique := Array()
var mission_bleue := Dictionary()

func _ready():
	layer = 28
	panel = ColorRect.new(); panel.color = Color(0.04, 0.08, 0.13, 0.97)
	panel.rect_position = Vector2(210, 75); panel.rect_size = Vector2(860, 560); panel.visible = false
	add_child(panel)

	var t := Label.new(); t.text = "📒 GRAND DOSSIER DE SUIVI DES MISSIONS & COMMERCE — GTK-NC [J]"
	t.rect_position = Vector2(24, 16); t.add_color_override("font_color", Color(1.0, 0.88, 0.25)); panel.add_child(t)

	var b_cl := Button.new(); b_cl.text = "❌ Fermer [J]"; b_cl.rect_position = Vector2(700, 12); b_cl.rect_size = Vector2(136, 36); b_cl.focus_mode = 0
	b_cl.connect("pressed", self, "basculer"); panel.add_child(b_cl)

	lbl_entete = Label.new(); lbl_entete.rect_position = Vector2(24, 52); panel.add_child(lbl_entete)

	var sc := ScrollContainer.new(); sc.rect_position = Vector2(24, 86); sc.rect_size = Vector2(812, 450); panel.add_child(sc)
	box_liste = VBoxContainer.new(); box_liste.size_flags_horizontal = 3; sc.add_child(box_liste)
	generer_mission_bleue(Vector2(1800, -14200))

func generer_mission_bleue(pos_ref : Vector2):
	var contrats := Array()
	contrats.append({"titre": "🔵 Livraison de Bois de Kohu (35 Bois)", "req": "bois", "qte": 35, "gain_f": 1400, "gain_xp": 90})
	contrats.append({"titre": "🔵 Collecte de Métal & Tôles (20 Métal)", "req": "metal", "qte": 20, "gain_f": 1600, "gain_xp": 110})
	contrats.append({"titre": "🔵 Ravitaillement Vivres du Clan (6 Vivres)", "req": "vivres", "qte": 6, "gain_f": 1200, "gain_xp": 85})
	contrats.append({"titre": "🔵 Réserve Carburant Stratégique (3 Bidons)", "req": "bidons", "qte": 3, "gain_f": 1800, "gain_xp": 120})
	mission_bleue = contrats[randi() % contrats.size()]
	mission_bleue["pos"] = pos_ref + Vector2(rand_range(-1800, 1800), rand_range(-1800, 1800))

func enregistrer_accomplie(num : int, titre : String, lieu : String, gain : int):
	var dt := OS.get_datetime()
	var h_str := str(dt["hour"]).pad_zeros(2) + "h" + str(dt["minute"]).pad_zeros(2)
	historique.push_front("✅ [" + h_str + "] Mission #" + str(num) + " — " + titre + " (" + lieu + ") | +" + str(gain) + " res. & +2000 F")

func basculer():
	panel.visible = not panel.visible
	if panel.visible: rafraichir()

func rafraichir():
	for c in box_liste.get_children(): c.queue_free()
	if main_ref == null: return
	var md = main_ref.monde
	lbl_entete.text = "Missions Jaunes réussies : " + str(historique.size()) + " | Solde : " + str(main_ref.eco.argent) + " F CFP | Niveau : " + str(main_ref.niveau)

	_titre_sec("🟡 MISSION PRINCIPALE EN COURS (JAUNE)")
	_ligne("Objectif #" + str(md.mission_num) + " : " + md.mission_titre + " — Lieu : " + md.mission_lieu_nom)
	var b_tp_m := Button.new(); b_tp_m.text = "🧭 Centrer le GPS sur cette Mission Jaune"; b_tp_m.rect_min_size = Vector2(780, 36); b_tp_m.focus_mode = 0
	b_tp_m.connect("pressed", self, "_gps_jaune"); box_liste.add_child(b_tp_m)

	_titre_sec("🔵 MISSION SECONDAIRE & LOGISTIQUE (BLEUE)")
	_ligne(str(mission_bleue.get("titre", "")) + " -> Récompense : +" + str(mission_bleue.get("gain_f", 0)) + " F & +" + str(mission_bleue.get("gain_xp", 0)) + " XP")
	var b_val_b := Button.new(); b_val_b.text = "✅ Livrer et Valider la Mission Bleue maintenant"; b_val_b.rect_min_size = Vector2(780, 38); b_val_b.focus_mode = 0
	b_val_b.connect("pressed", self, "_valider_bleue"); box_liste.add_child(b_val_b)

	_titre_sec("💰 COMPTOIR DE COMMERCE AVANCÉ (ÉCHANGE DIRECT)")
	var b_c1 := Button.new(); b_c1.text = "🪵 Vendre 25 Bois -> +650 F CFP"; b_c1.rect_min_size = Vector2(780, 36); b_c1.focus_mode = 0
	b_c1.connect("pressed", self, "_commerce", Array([1])); box_liste.add_child(b_c1)
	var b_c2 := Button.new(); b_c2.text = "🔩 Vendre 15 Métal -> +850 F CFP"; b_c2.rect_min_size = Vector2(780, 36); b_c2.focus_mode = 0
	b_c2.connect("pressed", self, "_commerce", Array([2])); box_liste.add_child(b_c2)
	var b_c3 := Button.new(); b_c3.text = "🔫 Acheter Caisse Munitions +60 Balles & +2 Vivres (500 F)"; b_c3.rect_min_size = Vector2(780, 36); b_c3.focus_mode = 0
	b_c3.connect("pressed", self, "_commerce", Array([3])); box_liste.add_child(b_c3)

	_titre_sec("📜 HISTORIQUE DES MISSIONS ACCOMPLIES (" + str(historique.size()) + ")")
	if historique.empty():
		_ligne("Aucune mission terminée dans cette session pour le moment.")
	else:
		for h in historique: _ligne(h)

func _titre_sec(txt : String):
	var l := Label.new(); l.text = "\n" + txt; l.add_color_override("font_color", Color(0.35, 0.88, 1.0)); box_liste.add_child(l)

func _ligne(txt : String):
	var l := Label.new(); l.text = "  • " + txt; box_liste.add_child(l)

func _gps_jaune():
	if main_ref != null:
		main_ref.monde.sec_cible = Vector2.ZERO
		panel.visible = false
		main_ref.hud.flash_msg("🧭 GPS verrouillé sur : " + main_ref.monde.mission_lieu_nom)

func _valider_bleue():
	if main_ref == null: return
	var req : String = str(mission_bleue.get("req", "bois"))
	var qte : int = int(mission_bleue.get("qte", 10))
	var ok := false
	if req == "bois" and main_ref.bois >= qte:
		main_ref.bois -= qte; ok = true
	elif req == "metal" and main_ref.metal >= qte:
		main_ref.metal -= qte; ok = true
	elif req == "vivres" and main_ref.vivres >= qte:
		main_ref.vivres -= qte; ok = true
	elif req == "bidons" and main_ref.bidons >= qte:
		main_ref.bidons -= qte; ok = true
	if not ok:
		main_ref.hud.flash_msg("❌ Ressources insuffisantes pour la mission bleue (" + str(qte) + " " + req + " requis) !"); return
	var gf : int = int(mission_bleue.get("gain_f", 1000))
	var gxp : float = float(mission_bleue.get("gain_xp", 80))
	main_ref.eco.argent += gf; main_ref.gagner_xp(gxp, "Mission Bleue")
	if main_ref.get("audio") != null: main_ref.audio.p_ok.play()
	historique.push_front("🔵 Mission Bleue accomplie : " + str(mission_bleue.get("titre", "")) + " | +" + str(gf) + " F")
	generer_mission_bleue(main_ref.joueur.position)
	rafraichir()
	main_ref.hud.flash_msg("🏆 Mission Bleue validée ! +" + str(gf) + " F & +" + str(int(gxp)) + " XP !")

func _commerce(id : int):
	if main_ref == null: return
	if id == 1 and main_ref.bois >= 25:
		main_ref.bois -= 25; main_ref.eco.argent += 650; main_ref.audio.p_ok.play()
	elif id == 2 and main_ref.metal >= 15:
		main_ref.metal -= 15; main_ref.eco.argent += 850; main_ref.audio.p_ok.play()
	elif id == 3 and main_ref.eco.argent >= 500:
		main_ref.eco.argent -= 500; main_ref.armes.reserve += 60; main_ref.vivres += 2; main_ref.audio.p_ok.play()
	else:
		main_ref.hud.flash_msg("❌ Ressources ou F CFP insuffisants !"); return
	rafraichir()
