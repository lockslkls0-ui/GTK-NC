extends ColorRect

var lbl_info : Label
var champ_ip : LineEdit
var champ_nom : LineEdit

func _ready():
    color = Color(0.05, 0.09, 0.14, 0.96)
    rect_position = Vector2(290, 90); rect_size = Vector2(700, 520); visible = false
    var titre := Label.new(); titre.text = "📱 RADIO DU CLAN, GPS LIEUX & MULTIJOUEUR — GTK-NC"; titre.rect_position = Vector2(24, 14); add_child(titre)
    lbl_info = Label.new(); lbl_info.rect_position = Vector2(24, 42); lbl_info.text = "Géolocalise un lieu proche sur le GPS, appelle le clan ou joue en réseau :"; add_child(lbl_info)
    _btn_gps("🏪 Magasin", Vector2(24, 74), "magasin")
    _btn_gps("⛽ Station", Vector2(180, 74), "station")
    _btn_gps("🏥 Hôpital", Vector2(336, 74), "hopital")
    _btn_gps("🚓 Police", Vector2(492, 74), "police")
    _btn("📦 Parachutage Clan (1000 F : +1 Bombe, +30 Balles, +1 Bidon)", Vector2(24, 126), "_on_para")
    _btn("🚙 Appeler Cousins en Renfort (800 F : +2 Alliés armés)", Vector2(24, 174), "_on_renfort")
    _btn("📡 Nouvelle Mission d'Urgence Radio (Gratuit)", Vector2(24, 222), "_on_mission")
    champ_nom = LineEdit.new(); champ_nom.text = "Guerrier NC"; champ_nom.rect_position = Vector2(24, 280); champ_nom.rect_size = Vector2(280, 36); add_child(champ_nom)
    champ_ip = LineEdit.new(); champ_ip.placeholder_text = "IP serveur (LAN ou En Ligne)"; champ_ip.rect_position = Vector2(316, 280); champ_ip.rect_size = Vector2(360, 36); add_child(champ_ip)
    var b_host := Button.new(); b_host.text = "🌐 Héberger (LAN + En Ligne)"; b_host.rect_position = Vector2(24, 326); b_host.rect_size = Vector2(320, 42); b_host.focus_mode = 0
    b_host.connect("pressed", self, "_on_host"); add_child(b_host)
    var b_join := Button.new(); b_join.text = "🔗 Rejoindre la partie"; b_join.rect_position = Vector2(356, 326); b_join.rect_size = Vector2(320, 42); b_join.focus_mode = 0
    b_join.connect("pressed", self, "_on_join"); add_child(b_join)
    var b_4x4 := Button.new(); b_4x4.text = "🚙 Livraison 4x4 Blindé (3+ Communes | 1200 F)"; b_4x4.rect_position = Vector2(24, 376); b_4x4.rect_size = Vector2(320, 38); b_4x4.focus_mode = 0
    b_4x4.connect("pressed", self, "_on_livrer_4x4"); add_child(b_4x4)
    var b_hel := Button.new(); b_hel.text = "🚁 Hélico du Clan (8+ Communes | 2500 F)"; b_hel.rect_position = Vector2(356, 376); b_hel.rect_size = Vector2(320, 38); b_hel.focus_mode = 0
    b_hel.connect("pressed", self, "_on_livrer_helico"); add_child(b_hel)
    _btn("❌ Fermer la Radio [P]", Vector2(24, 462), "_on_fermer")

func _btn_gps(txt : String, pos : Vector2, cat : String):
    var b := Button.new(); b.text = txt; b.rect_position = pos; b.rect_size = Vector2(148, 40); b.focus_mode = 0
    var args := Array(); args.append(cat)
    b.connect("pressed", self, "_gps_vers", args); add_child(b)

func _gps_vers(cat_v : String):
    var m = get_parent().get_parent() if get_parent() != null else null
    if m == null or m.get("joueur") == null: m = get_tree().get_root().get_node_or_null("Main")
    if m == null or m.get("joueur") == null: return
    var pj : Vector2 = m.joueur.position
    var best_pos := Vector2.ZERO; var best_nom := ""; var d_min := 1e18
    var src_pois := Array()
    var fp = File.new()
    if fp.open("res://pois_nc.json", File.READ) == OK:
        var jp = JSON.parse(fp.get_as_text()); fp.close()
        if jp.error == OK and typeof(jp.result) == TYPE_DICTIONARY:
            for p in jp.result.get("pois", Array()):
                var it := Array(); it.append(Vector2(float(p["x"]), float(p["y"]))); it.append(str(p["cat"])); it.append(str(p["nom"]))
                src_pois.append(it)
    for po in src_pois:
        var a := Array(po)
        if a.size() < 3: continue
        var pp : Vector2 = a.pop_front(); var c : String = a.pop_front().to_lower(); var nom_p : String = a.pop_front()
        var match_c := (cat_v == "magasin" and not ("stat" in c or "fuel" in c or "hop" in c or "disp" in c or "pharma" in c or "pol" in c or "gend" in c)) or (cat_v == "station" and ("stat" in c or "fuel" in c or "ess" in c)) or (cat_v == "hopital" and ("hop" in c or "disp" in c or "pharma" in c or "med" in c)) or (cat_v == "police" and ("pol" in c or "gend" in c))
        if match_c:
            var d : float = pp.distance_to(pj)
            if d > 60.0 and d < d_min:
                d_min = d; best_pos = pp; best_nom = nom_p if nom_p != "" else cat_v.capitalize()
    if best_nom == "":
        lbl_info.text = "❌ Aucun lieu trouvé sur la carte pour : " + cat_v; return
    m.monde.mission_cible = best_pos; m.monde.mission_lieu_nom = best_nom
    if m.monde.balise_sol != null: m.monde.balise_sol.position = best_pos
    var dist_m := int(d_min / 16.5)
    var d_str := (str(dist_m) + " m") if dist_m < 1000 else (str(stepify(float(dist_m) / 1000.0, 0.1)) + " km")
    m.hud.flash_msg("🧭 GPS Téléphone -> " + best_nom + " (" + d_str + ")", 5.0)
    visible = false

func _btn(txt : String, pos : Vector2, fn : String):
    var b := Button.new(); b.text = txt; b.rect_position = pos; b.rect_size = Vector2(652, 40); b.focus_mode = 0
    b.connect("pressed", self, fn); add_child(b)

func _on_host():
    var m = get_tree().get_root().get_node_or_null("Main")
    if m != null and m.has_node("MultijoueurNC"): lbl_info.text = m.get_node("MultijoueurNC").heberger(champ_nom.text)

func _on_join():
    var m = get_tree().get_root().get_node_or_null("Main")
    if m != null and m.has_node("MultijoueurNC"): lbl_info.text = m.get_node("MultijoueurNC").rejoindre(champ_ip.text, champ_nom.text)

func _on_para():
    var m = get_tree().get_root().get_node_or_null("Main")
    if m.eco.argent >= 1000:
        m.eco.argent -= 1000; m.eco.explosifs += 1; m.armes.reserve += 30; m.bidons += 1; m.audio.p_ok.play()
        lbl_info.text = "✅ Parachutage livré ! Solde : " + str(m.eco.argent) + " F"
    else: lbl_info.text = "❌ Solde insuffisant (" + str(m.eco.argent) + " F / 1000 F)"

func _on_renfort():
    var m = get_tree().get_root().get_node_or_null("Main")
    if m.eco.argent >= 800:
        m.eco.argent -= 800; m.audio.p_ok.play(); var aj := 0
        for k in range(2):
            var a = KinematicBody2D.new(); a.collision_layer = 4; a.collision_mask = 2
            a.position = m.joueur.position + Vector2(85 + k * 45, 55)
            a.add_child(m.pop.creer_humain_style(Color(0.30, 0.17, 0.10), Color(0.18, 0.68, 0.36), false))
            var col = CollisionShape2D.new(); var sh = CircleShape2D.new(); sh.radius = 15.0; col.shape = sh; a.add_child(col)
            a.set_meta("recrute", true); a.set_meta("cd", 0.0); a.set_meta("dir", Vector2(1, 0))
            m.pop.add_child(a); m.pop.allies.append(a); aj += 1
        lbl_info.text = "✅ " + str(aj) + " cousin(s) recruté(s) ! Solde : " + str(m.eco.argent) + " F"
    else: lbl_info.text = "❌ Solde insuffisant (" + str(m.eco.argent) + " F / 800 F)"

func _on_mission():
    var m = get_tree().get_root().get_node_or_null("Main")
    m.monde.mission_num += 1; m.monde.generer_nouvelle_mission(m.joueur.position)
    m.pnj.creer_pnj_mission(m.monde.mission_cible, m.monde.mission_pnj_nom); m.audio.p_ok.play()
    lbl_info.text = "📡 Nouvelle mission : " + m.monde.mission_titre

func _on_fermer(): visible = false

func _nb_lock(m) -> int:
    var n := 0
    if m.get("geo") != null:
        for cm in m.geo.communes:
            if cm["inf"] >= 85.0: n += 1
    return n

func _on_livrer_4x4():
    var m = get_tree().get_root().get_node_or_null("Main")
    if _nb_lock(m) < 3: lbl_info.text = "🔒 Verrouille 3 communes à 85%+ pour débloquer le 4x4 Blindé !"; return
    if m.eco.argent < 1200: lbl_info.text = "❌ 1200 F requis !"; return
    m.eco.argent -= 1200; m.veh.ajouter_veh("4x4 Blindé Clan", 6, 860.0, Color(0.18, 0.42, 0.28), 50, 26, m.joueur.position + Vector2(110, 0))
    lbl_info.text = "🚙 4x4 Blindé livré juste devant toi !"

func _on_livrer_helico():
    var m = get_tree().get_root().get_node_or_null("Main")
    if _nb_lock(m) < 8: lbl_info.text = "🔒 Verrouille 8 communes à 85%+ pour débloquer l'Hélicoptère !"; return
    if m.eco.argent < 2500: lbl_info.text = "❌ 2500 F requis !"; return
    m.eco.argent -= 2500; m.veh.ajouter_veh("Hélicoptère du Clan", 5, 3200.0, Color(0.22, 0.26, 0.34), 48, 18, m.joueur.position + Vector2(130, 0))
    lbl_info.text = "🚁 Hélicoptère du Clan posé juste devant toi !"
