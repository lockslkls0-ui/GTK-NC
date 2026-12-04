extends Node2D
const GeoScript = preload("res://monde/GeopolitiqueNC.gd")
const EventsScript = preload("res://monde/EvenementsEtAvantPostes.gd")
var geo = null

const AccueilScript = preload("res://ui/MenuAccueil.gd")
const PauseScript = preload("res://ui/MenuPause.gd")
const JournalScript = preload("res://ui/JournalMissions.gd")
var journal_missions = null
var menu_pause = null
const TactileScript = preload("res://ui/ControlesTactiles.gd")
const BarreArmesScript = preload("res://ui/BarreArmesEtIcones.gd")
const TropheesScript = preload("res://monde/TropheesNC.gd")
const FauneScript = preload("res://monde/FauneEtPecheNC.gd")
var faune_node = null
var trophees_ui = null
const BrumeScript = preload("res://monde/BrouillardDecouverte.gd")
const MeteoScript = preload("res://monde/MeteoAmbianceNC.gd"); const AmbSonScript = preload("res://monde/AmbianceSonoreNC.gd")
var menu_accueil = null

const EscouadeScript = preload("res://monde/EscouadeEtVagues.gd")

var LumieresScript = preload("res://monde/EclairageNuitNC.gd")

const CarteScript = preload("res://scripts/CarteNC.gd")
const JoueurScript = preload("res://scripts/Joueur.gd")
const ConstrScript = preload("res://scripts/Construction.gd")
const HudScript = preload("res://scripts/InterfaceHUD.gd")
const ArmesScript = preload("res://scripts/Armes.gd")
const VehiculesScript = preload("res://scripts/Vehicules.gd")
const BatimentsScript = preload("res://scripts/Batiments.gd")
const PopScript = preload("res://scripts/Population.gd")
const MondeScript = preload("res://scripts/MondeVivant.gd")
const AudioScript = preload("res://scripts/Audio.gd")
const EcoScript = preload("res://scripts/EconomieQG.gd")
const PnjScript = preload("res://scripts/PNJDialogues.gd")
const ChunksScript = preload("res://scripts/ChunksNC.gd")

var carte : Node2D
var joueur : KinematicBody2D
var constr : Node2D
var hud : CanvasLayer
var armes : Node2D
var veh : Node2D
var bat : Node2D
var pop : Node2D
var monde : Node2D
var audio : Node
var eco : Node2D
var pnj : Node2D
var chunks : Node2D
var nuit_overlay : CanvasModulate
var lumieres : Node2D

var bois = 140
var metal = 60
var bidons = 2
var vivres = 5
var vague = 1
var niveau := 1
var xp := 0.0
var xp_max := 120.0
var armure := 35.0
var armure_max := 100.0
var tenue_nom := "Tenue Tribu"
var derniere_pos_xp := Vector2.ZERO
var dist_cumul_xp := 0.0
var est_nuit = false
var shake_timer := 0.0
var outil = 1
var temps_cycle = 0.0
var spawn_timer = 0.0
var caisses = []
var projectiles = []

func _ready():
	randomize()
	OS.low_processor_usage_mode = true
	Engine.target_fps = 24
	carte = CarteScript.new(); add_child(carte); carte.construire_carte("res://carte_noumea.json")
	constr = ConstrScript.new(); add_child(constr)
	armes = ArmesScript.new(); add_child(armes)
	veh = VehiculesScript.new(); veh.z_index = 8; add_child(veh); veh.generer_flotte_et_stations()
	bat = BatimentsScript.new(); bat.z_index = 7; add_child(bat)
	pop = PopScript.new(); pop.z_index = 9; add_child(pop); pop.peupler(); add_child(EscouadeScript.new())
	monde = MondeScript.new(); monde.z_index = 7; add_child(monde); monde.initialiser_trafic(carte.points_routes, carte.lieux_nommes, carte.tous_pois)
	audio = AudioScript.new(); add_child(audio); var amb_s = AmbSonScript.new(); amb_s.name = "AmbianceSonoreNC"; add_child(amb_s)
	eco = EcoScript.new(); add_child(eco)
	pnj = PnjScript.new(); pnj.z_index = 9; add_child(pnj)
	chunks = ChunksScript.new(); add_child(chunks)
	joueur = JoueurScript.new(); joueur.z_index = 10; joueur.pv = 100.0; joueur.pv_max = 100.0; add_child(joueur)
	joueur.position = monde.gps_vers_jeu(-21.2652, 165.6159)
	carte.peupler_zone_depart(joueur.position)
	for ic in range(10):
		var c_box = ColorRect.new()
		c_box.rect_size = Vector2(28, 22); c_box.color = Color(0.76, 0.52, 0.18)
		c_box.rect_position = joueur.position + Vector2(cos(ic * 0.62) * (160 + ic * 35), sin(ic * 0.62) * (160 + ic * 35))
		c_box.set_meta("ouvert", false); add_child(c_box); caisses.append(c_box)
	pnj.creer_pnj_mission(monde.mission_cible, monde.mission_pnj_nom)
	if veh != null and veh.vehicules.size() > 0:
		for iv in range(min(3, veh.vehicules.size())):
			veh.vehicules[iv].position = joueur.position + Vector2(85.0 * (iv + 1), 40.0)
	nuit_overlay = CanvasModulate.new(); nuit_overlay.visible = false; add_child(nuit_overlay)
	lumieres = LumieresScript.new(); add_child(lumieres); add_child(MeteoScript.new())
	hud = HudScript.new(); var br := BrumeScript.new(); br.name = "BrouillardDecouverte"; add_child(br)
	geo = GeoScript.new(); geo.name = "GeopolitiqueNC"; add_child(geo)
	var ev_node := EventsScript.new(); ev_node.name = "EvenementsNC"; add_child(ev_node)
	add_child(hud)
	add_child(TactileScript.new())
	var ba = BarreArmesScript.new()
	ba.layer = 20
	add_child(ba)
	trophees_ui = TropheesScript.new()
	trophees_ui.main_ref = self
	add_child(trophees_ui)
	faune_node = FauneScript.new()
	add_child(faune_node)
	if hud.get("save_panel") != null: hud.save_panel.main_ref = self
	if hud.get("respawn_panel") != null: hud.respawn_panel.main_ref = self
	hud.btn_aide.text = "⏸️ Pause [Échap]"
	if menu_pause != null: hud.btn_aide.connect("pressed", menu_pause, "basculer")
	hud.btn_carte.connect("pressed", self, "_toggle_carte")
	hud.btn_zoom_in.connect("pressed", self, "_zoom_plus")
	hud.btn_zoom_out.connect("pressed", self, "_zoom_moins")
	generer_caisses(120)
	pnj.creer_pnj_mission(monde.mission_cible, monde.mission_pnj_nom)
	pnj.spawner_civils_a_secourir(monde.mission_cible, 3)
	hud.flash_msg("🌴 " + monde.mission_titre)
	journal_missions = JournalScript.new(); journal_missions.main_ref = self; add_child(journal_missions)
	menu_pause = PauseScript.new(); menu_pause.main_ref = self; add_child(menu_pause)
	menu_accueil = AccueilScript.new(); menu_accueil.main_ref = self; add_child(menu_accueil); menu_accueil.actualiser()
	get_tree().paused = true

func _toggle_aide():
	hud.aide_panel.visible = not hud.aide_panel.visible
	hud.carte_panel.visible = false

func _zoom_plus():
	var z_min := 0.35
	joueur.cam.zoom = Vector2(max(z_min, joueur.cam.zoom.x * 0.72), max(z_min, joueur.cam.zoom.y * 0.72))

func _zoom_moins():
	var z_max := 2.6 if (OS.get_name() == "Android" or OS.get_name() == "iOS") else 85.0
	joueur.cam.zoom = Vector2(min(z_max, joueur.cam.zoom.x * 1.40), min(z_max, joueur.cam.zoom.y * 1.40))

func _toggle_carte():
	hud.carte_panel.visible = not hud.carte_panel.visible
	if hud.carte_panel.visible and hud.vue_carte_pro != null: hud.vue_carte_pro.charger_silhouette(); hud.vue_carte_pro.update()
	hud.aide_panel.visible = false

func generer_caisses(nb : int):
	for i in range(nb):
		var c = Node2D.new()
		c.position = Vector2(75, 55) if i == 0 else Vector2(rand_range(-2800, 3200), rand_range(-4500, 2800))
		var vis = Polygon2D.new()
		vis.polygon = PoolVector2Array([Vector2(-15,-15), Vector2(15,-15), Vector2(15,15), Vector2(-15,15)])
		var t = i % 5
		vis.color = [Color(0.88,0.62,0.20), Color(0.55,0.68,0.78), Color(0.20,0.88,0.35), Color(0.95,0.88,0.15), Color(0.90,0.30,0.25)][t]
		c.add_child(vis); c.set_meta("type", t); c.z_index = 6; add_child(c); caisses.append(c)

func _physics_process(delta):
	chunks.verifier_chunks(joueur.position)
	if armes.mode_lunette and armes.arme_idx == 4:
		joueur.cam.offset = (get_global_mouse_position() - joueur.position) * 0.45
	elif shake_timer > 0.0:
		shake_timer -= delta
		joueur.cam.offset = Vector2(rand_range(-32.0, 32.0), rand_range(-32.0, 32.0))
	else:
		joueur.cam.offset = Vector2.ZERO
	if joueur.pv <= 0:
		if hud.get("respawn_panel") != null and not hud.respawn_panel.visible: hud.respawn_panel.visible = true
		return
	temps_cycle += delta
	if temps_cycle >= 75.0:
		temps_cycle = 0.0; est_nuit = not est_nuit; joueur.lampe.visible = est_nuit
		nuit_overlay.color = Color(0.14, 0.18, 0.30) if est_nuit else Color(1, 1, 1)
		if not est_nuit: vague += 1
		else:
			pass
			hud.flash_msg("🌙 LA NUIT TOMBE ! Des attaquants en noir approchent de ton camp !")
	if joueur.en_vehicule and joueur.vehicule_ref != null:
		var ess = joueur.vehicule_ref.get_meta("essence")
		if ess <= 0.0:
			joueur.vehicule_ref.set_meta("vit", 0.0)
			hud.flash_msg("⛽ PANNE SÈCHE ! Appuie sur [T] avec un bidon ou à la station !")
		else:
			joueur.vehicule_ref.set_meta("vit", joueur.vehicule_ref.get_meta("vit_max"))
			if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_RIGHT):
				joueur.vehicule_ref.set_meta("essence", max(0.0, ess - 0.25 * delta))
	for fc in lumieres.feux_vis:
		if joueur.position.distance_to(fc["pos"]) < 150.0:
			joueur.energie = min(joueur.energie_max, joueur.energie + 18.0 * delta)
	if armes.cooldown > 0: armes.cooldown -= delta
	if Input.is_key_pressed(KEY_SPACE) and armes.cooldown <= 0 and not hud.aide_panel.visible and not hud.carte_panel.visible:
		var dir_tir := Vector2.RIGHT.rotated(joueur.corps_visuel.rotation) if (OS.get_name() == "Android" or OS.get_name() == "iOS") else (get_global_mouse_position() - joueur.position).normalized()
		var err = armes.tirer(joueur.position, dir_tir, self, projectiles)
		if err == "": (get_node("AmbianceSonoreNC").jouer_machette() if (armes.arme_idx == 1 and has_node("AmbianceSonoreNC")) else (audio.p_boom.play() if armes.arme_idx == 6 else audio.p_tir.play()))
		else: hud.flash_msg(err)
	if false and est_nuit:
		spawn_timer -= delta
		if spawn_timer <= 0:
			spawn_timer = max(1.2, 4.0 - vague * 0.3)
			pop.spawn_ennemi(joueur.position, vague)
	var gain = monde.maj_trafic_et_mission(delta, joueur.position, hud)
	if monde.mission_type == "defense" and joueur.position.distance_to(monde.mission_cible) < 220.0 and randf() < 0.025:
		pop.spawn_ennemi(joueur.position, vague)
	for civ in pnj.civils_mission:
		if joueur.position.distance_to(civ.position) < 95.0:
			civ.set_meta("sauve", true)
		if civ.get_meta("sauve") and civ.position.distance_to(joueur.position) > 85.0:
			civ.move_and_slide((joueur.position - civ.position).normalized() * 320.0)
	if gain > 0:
		bois += gain
		metal += gain / 2
		eco.argent += 1500
		pnj.creer_pnj_mission(monde.mission_cible, monde.mission_pnj_nom)
		pnj.spawner_civils_a_secourir(monde.mission_cible, 3)
		audio.p_ok.play()
	monde.maj_radar(hud, joueur.position, pop.allies, veh.vehicules, carte.points_cotes)
	var msg_b = eco.maj_bombes(delta, pop.ennemis, joueur)
	if msg_b != "":
		hud.flash_msg(msg_b); audio.p_boom.play(); shake_timer = 0.45; gagner_xp(40.0, "Explosif")
	gerer_combat(delta)
	var nb_al = 0
	for a in pop.allies:
		var cd_a = a.get_meta("cd") - delta; a.set_meta("cd", cd_a)
		if a.get_meta("recrute"):
			nb_al += 1
			if joueur.en_vehicule and joueur.vehicule_ref != null and nb_al < joueur.vehicule_ref.get_meta("places"):
				a.visible = false; a.position = joueur.position
			else:
				a.visible = true
				if a.position.distance_to(joueur.position) > 110.0:
					a.look_at(joueur.position); a.move_and_slide((joueur.position - a.position).normalized() * 340.0)
			for en_d in pop.ennemis:
				if a.visible and a.position.distance_to(en_d.position) < 420.0 and cd_a <= 0:
					a.set_meta("cd", 0.65); a.look_at(en_d.position)
					armes.creer_balle(a.position, (en_d.position - a.position).normalized(), 1.2, 30, Color(0.3, 1.0, 0.5), self, projectiles)
					break
	var ess_act = joueur.vehicule_ref.get_meta("essence") if (joueur.en_vehicule and joueur.vehicule_ref != null) else 100.0
	var nom_v = joueur.vehicule_ref.get_meta("nom") if (joueur.en_vehicule and joueur.vehicule_ref != null) else ""
	if derniere_pos_xp == Vector2.ZERO: derniere_pos_xp = joueur.position
	dist_cumul_xp += joueur.position.distance_to(derniere_pos_xp)
	derniere_pos_xp = joueur.position
	if dist_cumul_xp >= 1650.0:
		dist_cumul_xp = 0.0
		gagner_xp(8.0, "Exploration 100 m")
	var pv_veh_txt := ""
	if joueur.en_vehicule and joueur.vehicule_ref != null:
		if not joueur.vehicule_ref.has_meta("pv_veh"): joueur.vehicule_ref.set_meta("pv_veh", 100.0)
		pv_veh_txt = " | 🚙 Vie Véhicule: " + str(int(joueur.vehicule_ref.get_meta("pv_veh"))) + "%"
	if hud.xp_bar != null:
		hud.xp_bar.max_value = xp_max
		hud.xp_bar.value = xp
		hud.lbl_stats_perso.text = "Niv." + str(niveau) + " (" + str(int(xp)) + "/" + str(int(xp_max)) + " XP) | 🛡️ Armure [" + tenue_nom + "]: " + str(int(armure)) + "%" + pv_veh_txt
	hud._maj_bars(armure, float(joueur.vehicule_ref.get_meta("pv_veh")) if (joueur.en_vehicule and joueur.vehicule_ref != null and joueur.vehicule_ref.has_meta("pv_veh")) else 0.0)
	hud.maj_texte(joueur.pv, joueur.energie, ess_act, est_nuit, vague, bois, metal, bidons, vivres, armes.noms[armes.arme_idx], armes.chargeurs[armes.arme_idx], armes.reserve, nb_al, nom_v)

func gagner_xp(pts : float, raison : String = ""):
	xp += pts
	while xp >= xp_max:
		xp -= xp_max
		niveau += 1
		xp_max = round(xp_max * 1.45)
		joueur.pv_max += 20; joueur.pv = joueur.pv_max; joueur.energie_max += 15; joueur.energie = joueur.energie_max; joueur.speed += 12.0; armure_max += 10.0; armure = armure_max; eco.argent += niveau * 500; armes.reserve += 40
		hud.flash_msg("⭐ NIVEAU " + str(niveau) + " ATTEINT ! PV Max +10 & Armure +20 (" + raison + ")")

func gerer_combat(delta):
	for i in range(projectiles.size() - 1, -1, -1):
		var p = projectiles[i]; var vp : float = float(p.get_meta("vit")) if p.has_meta("vit") else 950.0; p.position += p.get_meta("dir") * vp * delta; var v = p.get_meta("vie") - delta; p.set_meta("vie", v); var hit = false
		var msg_e = veh.verifier_explosion_pompe(p.position, pop.ennemis, joueur)
		if msg_e != "": hud.flash_msg(msg_e); audio.p_boom.play(); hit = true
		if p.has_meta("ennemi") and p.position.distance_to(joueur.position) < (48.0 if joueur.en_vehicule else 34.0):
			hit = true
			if joueur.en_vehicule and joueur.vehicule_ref != null:
				if not joueur.vehicule_ref.has_meta("pv_veh"): joueur.vehicule_ref.set_meta("pv_veh", 100.0)
				var pv_v = max(0.0, joueur.vehicule_ref.get_meta("pv_veh") - 12.0)
				joueur.vehicule_ref.set_meta("pv_veh", pv_v)
				var e_v = joueur.vehicule_ref.get_meta("essence") - 5.0
				joueur.vehicule_ref.set_meta("essence", max(0.0, e_v))
				hud.flash_msg("💥 Véhicule touché ! Vie véhicule : " + str(int(pv_v)) + "%")
				if pv_v <= 0.0:
					joueur.en_vehicule = false; joueur.vehicule_ref = null
					hud.flash_msg("🔥 Véhicule hors service ! Sors à pied ou répare avec [T] !")
			else:
				var deg : float = p.get_meta("degats")
				if armure > 0.0:
					var abs_arm := min(armure, deg * 0.7)
					armure -= abs_arm
					deg -= abs_arm
				joueur.pv = max(0.0, joueur.pv - deg)
		for j in range(pop.ennemis.size() - 1, -1, -1):
			var en = pop.ennemis[j]
			if not p.has_meta("ennemi") and p.position.distance_to(en.position) < 66.0:
				var crit := randf() < 0.25; var deg_f : float = float(p.get_meta("degats")) * (2.0 if crit else 1.0); var hp = en.get_meta("hp") - deg_f; if crit: hud.flash_msg("💥 COUP CRITIQUE ! (-" + str(int(deg_f)) + " PV)", 1.5); en.set_meta("hp", hp); hit = true; en.modulate = Color(2.5, 0.4, 0.4)
				if hp <= 0:
					en.queue_free()
					pop.ennemis.remove(j)
					bois += 6
					metal += 3
					armes.reserve += 5; gagner_xp(25.0, "Cible neutralisée"); if geo != null: geo.ajouter_influence(joueur.position, 3.0, "Secteur sécurisé")
				break
		if v <= 0 or hit:
			if p.has_meta("grenade"):
				eco._creer_cratere_et_onde(p.position); audio.p_boom.play(); shake_timer = 0.45
				for ig in range(pop.ennemis.size() - 1, -1, -1):
					if pop.ennemis[ig].position.distance_to(p.position) < 250.0:
						pop.ennemis[ig].queue_free(); pop.ennemis.remove(ig); bois += 6; metal += 3; gagner_xp(30.0, "Grenade")
			p.queue_free()
			projectiles.remove(i)
	for k in range(pop.ennemis.size() - 1, -1, -1):
		var en2 = pop.ennemis[k]; var cd = en2.get_meta("cd") - delta; en2.set_meta("cd", cd); en2.look_at(joueur.position)
		pass
		if en2.get_meta("arme") and en2.position.distance_to(joueur.position) < 420.0 and cd <= 0:
			en2.set_meta("cd", 1.8)
			armes.creer_balle(en2.position + (joueur.position - en2.position).normalized() * 24.0, (joueur.position - en2.position).normalized(), 1.2, 12, Color(1.0, 0.2, 0.2), self, projectiles); projectiles.back().set_meta("ennemi", true)
		var veh_roule := Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_RIGHT)
		if joueur.en_vehicule and veh_roule and en2.position.distance_to(joueur.position) < 58.0:
			en2.queue_free(); pop.ennemis.remove(k); bois += 4; gagner_xp(20.0, "Choc véhicule")
			continue
		if joueur.en_vehicule and not veh_roule and en2.position.distance_to(joueur.position) < 52.0 and cd <= 0 and joueur.vehicule_ref != null:
			en2.set_meta("cd", 1.1)
			if not joueur.vehicule_ref.has_meta("pv_veh"): joueur.vehicule_ref.set_meta("pv_veh", 100.0)
			var pv_v2 = max(0.0, joueur.vehicule_ref.get_meta("pv_veh") - 8.0)
			joueur.vehicule_ref.set_meta("pv_veh", pv_v2)
			hud.flash_msg("⚠️ Un assaillant frappe ton véhicule à l'arrêt ! Vie véhicule : " + str(int(pv_v2)) + "%")
			continue
		if not joueur.en_vehicule and not bat.sur_toit and en2.position.distance_to(joueur.position) < 46.0 and cd <= 0:
			en2.set_meta("cd", 1.0)
			joueur.pv = max(0.0, joueur.pv - 12.0)

func pres_dun_batiment() -> bool:
	var gx := int(floor(joueur.position.x / 12000.0)); var gy := int(floor(joueur.position.y / 12000.0))
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			var cl := str(gx + dx) + "_" + str(gy + dy)
			if carte.grille_bats_rapide.has(cl):
				for b in carte.grille_bats_rapide[cl]:
					var ab := Array(b)
					if ab.size() >= 1 and ab.pop_front().distance_to(joueur.position) < 260.0: return true
	return false

func _un_menu_ouvert() -> bool:
	if hud == null: return false
	if hud.carte_panel.visible or hud.aide_panel.visible or hud.tel_panel.visible or hud.save_panel.visible or hud.respawn_panel.visible or hud.ens_panel.visible: return true
	if journal_missions != null and journal_missions.panel.visible: return true
	if menu_pause != null and menu_pause.panel.visible: return true
	if geo != null and geo.panneau != null and geo.panneau.visible: return true
	return false

func _input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == BUTTON_LEFT and not _un_menu_ouvert():
			var coupe = carte.recolter_arbre_proche(joueur.position, 115.0) if (not joueur.en_vehicule and arme_ou_hache_proche()) else 0
			if coupe > 0:
				bois += coupe; gagner_xp(12.0, "Récolte de bois"); audio.p_ok.play()
				hud.flash_msg("🪓 Arbre coupé ! +" + str(coupe) + " bois & +12 XP (Total : " + str(bois) + ")")
			elif armes.cooldown <= 0:
				var dir_tir := Vector2.RIGHT.rotated(joueur.corps_visuel.rotation) if (OS.get_name() == "Android" or OS.get_name() == "iOS") else (get_global_mouse_position() - joueur.position).normalized()
				var err = armes.tirer(joueur.position, dir_tir, self, projectiles)
				if err == "": (get_node("AmbianceSonoreNC").jouer_machette() if (armes.arme_idx == 1 and has_node("AmbianceSonoreNC")) else (audio.p_boom.play() if armes.arme_idx == 6 else audio.p_tir.play()))
				else: hud.flash_msg(err)
		elif false and event.button_index == BUTTON_RIGHT and not hud.aide_panel.visible and not joueur.en_vehicule:
			if outil == 1 and bois >= 10:
				bois -= 10; constr.poser_structure(get_global_mouse_position(), joueur.position, 1); gagner_xp(15.0, "Palissade")
				hud.flash_msg("🪵 Palissade construite ! (-10 bois)")
			elif outil == 2 and bois >= 20 and metal >= 10:
				bois -= 20; metal -= 10; constr.poser_structure(get_global_mouse_position(), joueur.position, 2); gagner_xp(30.0, "Cabane / Faré")
				hud.flash_msg("🛖 Cabane / Faré refuge construit ! (-20 bois, -10 métal)")
			elif outil == 3 and bois >= 15 and metal >= 15:
				bois -= 15; metal -= 15; constr.poser_structure(get_global_mouse_position(), joueur.position, 3); gagner_xp(25.0, "Tourelle")
				hud.flash_msg("🔫 Tourelle installée ! (-15 bois, -15 métal)")
			else:
				hud.flash_msg("❌ Ressources insuffisantes pour construire (Outil " + str(outil) + ") !")
		elif event.button_index == BUTTON_WHEEL_UP: _zoom_plus()
		elif event.button_index == BUTTON_WHEEL_DOWN: _zoom_moins()
		elif event.button_index == BUTTON_MIDDLE:
			hud.flash_msg(armes.changer_arme()); joueur.maj_visuel_arme(armes.arme_idx)
	elif event is InputEventKey and event.pressed:
		match event.scancode:
			KEY_ESCAPE: menu_pause.basculer()
			KEY_TAB:
				hud.flash_msg(armes.changer_arme())
				joueur.maj_visuel_arme(armes.arme_idx)
			KEY_L:
				if not joueur.en_vehicule: hud.flash_msg(bat.monter_echelle(joueur, pres_dun_batiment()))
			KEY_V:
				if not joueur.en_vehicule: hud.flash_msg(bat.basculer(joueur, pres_dun_batiment()))
			KEY_C:
				if vivres > 0:
					vivres -= 1; joueur.pv = min(joueur.pv_max, joueur.pv + 25.0); joueur.energie = 100.0; audio.p_ok.play()
					hud.flash_msg("🥫 Vivres consommés (+25 PV & Énergie 100%) !")
			KEY_E:
				var fait_e := false
				if bat.interieur_actif:
					fait_e = true; var rb : Dictionary = bat.fouiller_ou_repos(joueur); hud.flash_msg(rb["msg"]); audio.p_ok.play()
					if rb["butin"]: bois += 8; metal += 4; vivres += 1; gagner_xp(25.0, "Fouille bâtiment")
				for i in range(caisses.size() - 1, -1, -1):
					var c_pos : Vector2 = caisses[i].rect_position if caisses[i] is Control else caisses[i].position
					if joueur.position.distance_to(c_pos) < 125.0:
						var t = caisses[i].get_meta("type") if caisses[i].has_meta("type") else (i % 5)
						caisses[i].queue_free(); caisses.remove(i); fait_e = true
						if t == 0: bois += 25
						elif t == 1: metal += 20
						elif t == 2: joueur.pv = min(joueur.pv_max, joueur.pv + 30.0)
						elif t == 3: armes.reserve += 35
						else: bidons += 1; vivres += 2
						gagner_xp(20.0, "Coffre fouillé"); audio.p_ok.play(); hud.flash_msg("📦 Coffre fouillé : +Bois / +Métal / +Santé / +Munitions (+20 XP) !"); break
				if not fait_e:
					var liste_e : Array = carte.tous_pois
					if liste_e.empty():
						for ch_e in carte.get_children():
							if ch_e.get("tous_pois") != null and ch_e.tous_pois.size() > 0: liste_e = ch_e.tous_pois; break
					for po in liste_e:
						var apo := Array(po)
						if apo.size() < 3: continue
						var pp : Vector2 = apo.pop_front()
						if pp.distance_to(joueur.position) < 460.0:
							var cat : String = apo.pop_front(); var nom_p : String = apo.pop_front(); if hud.get("ens_panel") != null: hud.ens_panel.ouvrir(self, cat, nom_p); fait_e = true; monde.mission_action_faite = true; gagner_xp(40.0, nom_p); if geo != null: geo.ajouter_influence(joueur.position, 4.0, nom_p)
							if cat == "station":
								bidons += 1
								if joueur.en_vehicule and joueur.vehicule_ref != null:
									joueur.vehicule_ref.set_meta("essence", 100.0); joueur.vehicule_ref.set_meta("pv_veh", 100.0)
								hud.flash_msg("⛽ [" + nom_p + "] : Plein + Réparation 100% + 1 bidon !")
							elif cat == "hopital":
								joueur.pv = joueur.pv_max; joueur.energie = joueur.energie_max; vivres += 1
								hud.flash_msg("🏥 [" + nom_p + "] : Soins complets (100%) + 1 vivre !")
							elif cat == "police":
								armes.reserve += 25; tenue_nom = "Gilet Tactique"; armure = 100.0
								hud.flash_msg("🚓 [" + nom_p + "] : +25 balles + Gilet Tactique (Armure 100%) !")
							else:
								vivres += 3; bois += 15; metal += 10
								hud.flash_msg("🏪 [" + nom_p + "] : Ravitaillement (+3 vivres, +15 bois, +10 métal) !")
							audio.p_ok.play(); break
				if not fait_e and joueur.position.distance_to(monde.mission_cible) < 220.0:
					fait_e = true; monde.mission_action_faite = true; vivres += 3; bois += 15; audio.p_ok.play()
					hud.flash_msg("🏪 Ravitaillement récupéré à " + monde.mission_lieu_nom + " ! Parle à " + monde.mission_pnj_nom + " [Y] !")
				if not fait_e: hud.flash_msg("ℹ️ Approche-toi d'un coffre, magasin, station, dispensaire ou gendarmerie [E].")
			KEY_Y:
				var anc_titre : String = monde.mission_titre; var anc_lieu : String = monde.mission_lieu_nom; var anc_num : int = monde.mission_num
				var gain_m = monde.valider_dialogue_pnj(joueur.position, hud)
				if gain_m > 0:
					bois += gain_m; metal += gain_m / 2; vivres += 2; eco.argent += 2000; if journal_missions != null: journal_missions.enregistrer_accomplie(anc_num, anc_titre, anc_lieu, gain_m)
					var nouv_a : String = armes.debloquer_prochaine_arme(); gagner_xp(140.0 + monde.mission_num * 30.0, "Mission + Arme : " + nouv_a)
					pnj.creer_pnj_mission(monde.mission_cible, monde.mission_pnj_nom); pnj.spawner_civils_a_secourir(monde.mission_cible, 3); audio.p_ok.play()
			999991:
				if bois >= 3:
					bois -= 3; lumieres.allumer_feu(joueur.position + Vector2(36, 0).rotated(joueur.corps_visuel.rotation)); audio.p_ok.play()
					hud.flash_msg("🔥 Feu de camp allumé au briquet ! (-3 bois, éclaire la nuit & recharge l'énergie)")
				else: hud.flash_msg("🪵 Il faut 3 bois pour allumer un feu de camp au briquet [B] !")
			KEY_U:
				joueur.lampe.visible = not joueur.lampe.visible
				hud.flash_msg("🔦 Lampe torche : " + ("ALLUMÉE" if joueur.lampe.visible else "ÉTEINTE"))
			KEY_T:
				var rp = veh.faire_le_plein(joueur.position, joueur.vehicule_ref, bidons); bidons = rp["bidons"]; hud.flash_msg(rp["msg"])
				if joueur.en_vehicule and joueur.vehicule_ref != null and metal >= 5:
					metal -= 5; joueur.vehicule_ref.set_meta("pv_veh", 100.0); hud.msg_label.text += " | 🔧 Carrosserie réparée (100%) !"
				if rp["ok"]: audio.p_ok.play()
			KEY_F:
				if joueur.en_vehicule:
					joueur.en_vehicule = false; joueur.corps_visuel.visible = true; joueur.position += Vector2(0, 48); joueur.vehicule_ref = null
					var idx_s := 0
					for al in pop.allies:
						if is_instance_valid(al) and al.get_meta("recrute"):
							al.visible = true; al.position = joueur.position + Vector2(52.0 * cos(idx_s * 1.2), 52.0 * sin(idx_s * 1.2)); idx_s += 1
				else:
					for v in veh.vehicules:
						if joueur.position.distance_to(v.position) < 120.0:
							joueur.en_vehicule = true; joueur.vehicule_ref = v; joueur.corps_visuel.visible = false; joueur.position = v.position
							hud.flash_msg("🚙 Véhicule : " + v.get_meta("nom")); break
			KEY_G:
				for a in pop.allies:
					if not a.get_meta("recrute") and joueur.position.distance_to(a.position) < 380.0:
						a.set_meta("recrute", true); if a.has_meta("cible_feu"): a.remove_meta("cible_feu"); audio.p_ok.play(); gagner_xp(30.0, "Cousin recruté"); if geo != null: geo.ajouter_influence(joueur.position, 2.0, "Ralliement")
						hud.flash_msg("🤝 Cousin / Allié recruté dans ton équipe !"); break
			KEY_O:
				var trouve_o := false
				var fp_o = File.new()
				if fp_o.open("res://pois_nc.json", File.READ) == OK:
					var jp_o = JSON.parse(fp_o.get_as_text()); fp_o.close()
					if jp_o.error == OK and typeof(jp_o.result) == TYPE_DICTIONARY:
						var best_d_o := 520.0; var best_cat_o := ""; var best_nom_o := ""
						for p in jp_o.result.get("pois", Array()):
							var pp := Vector2(float(p["x"]), float(p["y"]))
							var d_o : float = pp.distance_to(joueur.position)
							if d_o < best_d_o:
								best_d_o = d_o; best_cat_o = str(p["cat"]).to_lower(); best_nom_o = str(p["nom"]); trouve_o = true
						if trouve_o and hud.get("ens_panel") != null:
							hud.ens_panel.ouvrir(self, best_cat_o, best_nom_o)
				if not trouve_o: hud.flash_msg("ℹ️ Approche-toi d'un magasin, station, dispensaire ou gendarmerie (< 30m) puis appuie sur [O].")
			KEY_J:
				if journal_missions != null: journal_missions.basculer()
			KEY_H:
				if trophees_ui != null: trophees_ui.basculer()
			KEY_F8:
				if faune_node != null: faune_node.lancer_feu_artifice(joueur.position); audio.p_boom.play(); hud.flash_msg("🎆 Feu d'artifice du Clan lancé !")
			KEY_F10:
				if faune_node != null: faune_node.action_chasse_peche(self)
			KEY_I:
				if joueur.en_vehicule:
					joueur.pilote_auto = not joueur.pilote_auto
					hud.flash_msg("🧭 Pilote automatique : " + ("ACTIVÉ [I]" if joueur.pilote_auto else "DÉSACTIVÉ"))
			KEY_B:
				if joueur.en_vehicule and joueur.vehicule_ref != null:
					if joueur.remorque_bateau != null:
						joueur.remorque_bateau = null; hud.flash_msg("⚓ Bateau mis à l'eau / remorque détachée !")
					else:
						for vb in veh.vehicules:
							if vb != joueur.vehicule_ref and ("Bateau" in str(vb.get_meta("nom")) or "Vedette" in str(vb.get_meta("nom"))) and vb.position.distance_to(joueur.position) < 220.0:
								joueur.remorque_bateau = vb; hud.flash_msg("🚤 Remorque porte-bateau attelée ! ([B] pour mettre à l'eau)"); break
			KEY_N:
				if geo != null: geo.basculer_panneau()
			KEY_P:
				hud.tel_panel.visible = not hud.tel_panel.visible
			999992: pass
			KEY_K:
				if not joueur.en_vehicule: hud.flash_msg(eco.poser_coffre_qg(joueur.position))
			KEY_F1:
				joueur.position = Vector2(0, 0); hud.carte_panel.visible = false; hud.flash_msg("🚁 Voyage rapide : Nouméa (Anse Vata)")
			KEY_F2:
				joueur.position = Vector2(-2404668.3, -2049300.0); hud.carte_panel.visible = false; hud.flash_msg("🚁 Voyage rapide : Koné / Pouembout")
			KEY_F3:
				joueur.position = Vector2(-1440327.9, -1209450.0); hud.carte_panel.visible = false; hud.flash_msg("🚁 Voyage rapide : Bourail")
			KEY_F4:
				joueur.position = Vector2(1593749.1, 599775.0); hud.carte_panel.visible = false; hud.flash_msg("🚤 Voyage rapide : Île des Pins (Kuto)")
			KEY_F6:
				joueur.position = Vector2(1209509.1, -2284920.0); hud.carte_panel.visible = false; hud.flash_msg("🛩️ Voyage rapide : Lifou (Wé)")
			KEY_F7:
				joueur.position = monde.gps_vers_jeu(-21.2652, 165.6159); hud.carte_panel.visible = false; hud.flash_msg("🌴 Voyage rapide : Houaïlou (Tribu)")
			KEY_1:
				outil = 1; hud.flash_msg("🔨 Construction [Clic Droit] : 1 = Palissade (10 bois)")
			KEY_2:
				outil = 2; hud.flash_msg("🛖 Construction [Clic Droit] : 2 = Cabane / Faré (20 bois, 10 métal)")
			KEY_3:
				outil = 3; hud.flash_msg("🔫 Construction [Clic Droit] : 3 = Tourelle (15 bois, 15 métal)")

func arme_ou_hache_proche() -> bool:
	for en in pop.ennemis:
		if en.position.distance_to(joueur.position) < 450.0: return false
	return true

func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_FOCUS_OUT or what == MainLoop.NOTIFICATION_APP_PAUSED:
		if hud != null and hud.get("save_panel") != null and (menu_accueil == null or not menu_accueil.visible):
			hud.save_panel._on_save()
