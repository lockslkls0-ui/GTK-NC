extends Node2D

var trafic_autos := Array()
var mission_titre := ""
var mission_type := "tribu"
var mission_cible := Vector2.ZERO
var mission_lieu_nom := "Tribu de Néâria (Houaïlou)"
var mission_pnj_nom := "Coutumier Téin"
var mission_action_faite := false
var mission_bois_depart := 0
var mission_chrono := 0.0
var mission_num := 1
var points_radar := Array()
var _cd_radar := 0.0
var reseau_routes := Array()
var lieux_reels_carte := Array()
var pois_reels := Array()
var balise_sol : Polygon2D
var fleche_boussole : Polygon2D
var eclaireur_pnj : Node2D
var eclaireur_actif := false
var sec_cible := Vector2.ZERO

func gps_vers_jeu(lat : float, lon : float) -> Vector2:
    var lat0 := -22.3015; var lon0 := 166.4410; var echelle := 1650000.0
    return Vector2((lon - lon0) * echelle * cos(deg2rad(lat0)), -(lat - lat0) * echelle)

func _quartier_proche(pos : Vector2) -> String:
    var best := ""; var d_min := 180000.0
    for l in lieux_reels_carte:
        if typeof(l) == TYPE_DICTIONARY and l.has("pos") and l.has("nom"):
            var d : float = pos.distance_to(l["pos"])
            if d < d_min:
                d_min = d; best = str(l["nom"])
    return best

func initialiser_trafic(pts_routes : Array, lieux_carte : Array = Array(), liste_pois : Array = Array()):
    lieux_reels_carte = lieux_carte
    reseau_routes = pts_routes
    pois_reels = liste_pois
    var pos_depart := gps_vers_jeu(-21.2652, 165.6159)
    var p_main = get_parent()
    if p_main != null and p_main.get("joueur") != null: p_main.joueur.position = pos_depart

    balise_sol = Polygon2D.new()
    var pts_b := PoolVector2Array(); pts_b.append(Vector2(-70,-70)); pts_b.append(Vector2(70,-70)); pts_b.append(Vector2(70,70)); pts_b.append(Vector2(-70,70))
    balise_sol.polygon = pts_b; balise_sol.color = Color(1.0, 0.85, 0.12, 0.52); balise_sol.z_index = 38; add_child(balise_sol)

    fleche_boussole = Polygon2D.new()
    var pts_f := PoolVector2Array(); pts_f.append(Vector2(56,-14)); pts_f.append(Vector2(92,0)); pts_f.append(Vector2(56,14))
    fleche_boussole.polygon = pts_f; fleche_boussole.color = Color(1.0, 0.88, 0.15); fleche_boussole.z_index = 40; add_child(fleche_boussole)

    eclaireur_pnj = Polygon2D.new(); eclaireur_pnj.z_index = 9; eclaireur_pnj.visible = false
    var corp_ecl = Polygon2D.new()
    var pts_e := PoolVector2Array(); pts_e.append(Vector2(-44,-20)); pts_e.append(Vector2(44,-20)); pts_e.append(Vector2(44,20)); pts_e.append(Vector2(-44,20))
    corp_ecl.polygon = pts_e; corp_ecl.color = Color(0.18, 0.78, 0.36); eclaireur_pnj.add_child(corp_ecl); add_child(eclaireur_pnj)

    generer_nouvelle_mission(pos_depart)

func _choisir_poi_proche(ref_pos : Vector2, cat_voulue : String) -> Dictionary:
    var p_main = get_parent()
    if pois_reels.empty() and p_main != null and p_main.get("carte") != null:
        pois_reels = p_main.carte.tous_pois
    var candidats := Array()
    for po in pois_reels:
        var apo := Array(po)
        if apo.size() < 3: continue
        var pp : Vector2 = apo.pop_front(); var cat : String = apo.pop_front().to_lower(); var nom_p : String = apo.pop_front()
        var ok_cat := (cat == cat_voulue) or (cat_voulue == "magasin" and ("mag" in cat or "shop" in cat or "super" in cat or "alim" in cat or "boul" in cat)) or (cat_voulue == "station" and ("stat" in cat or "fuel" in cat)) or (cat_voulue == "hopital" and ("hop" in cat or "disp" in cat or "pharma" in cat)) or (cat_voulue == "police" and ("pol" in cat or "gend" in cat))
        if ok_cat and nom_p != "":
            var d := pp.distance_to(ref_pos)
            if d > 80.0 and d < 450000.0:
                var q := _quartier_proche(pp)
                var nom_complet := nom_p + (" (" + q + ")" if q != "" else "")
                var entry := Dictionary(); entry["pos"] = pp; entry["nom"] = nom_complet; entry["d"] = d
                candidats.append(entry)
    var best := Dictionary(); var d_min := 1e18
    for c in candidats:
        if c["d"] < d_min:
            d_min = c["d"]; best = c
    return best

func generer_nouvelle_mission(pos_actuelle : Vector2 = Vector2.ZERO):
    var p_m = get_parent()
    var camp_j : int = p_m.geo.camp_joueur if (p_m != null and p_m.get("geo") != null) else 0
    var scenarios := Array()
    if camp_j == 0:
        var s1 := Dictionary(); s1["type"] = "tribu"; s1["pnj"] = "Coutumier Téin"; s1["nom"] = "Chefferie / Tribu locale"; s1["lat"] = -21.2654; s1["lon"] = 165.6106; scenarios.append(s1)
        var s2 := Dictionary(); s2["type"] = "ravitaillement"; s2["cat_poi"] = "magasin"; s2["pnj"] = "Tante Marie"; s2["nom"] = "Magasin / Boulangerie"; s2["lat"] = -21.2810; s2["lon"] = 165.6290; scenarios.append(s2)
        var s3 := Dictionary(); s3["type"] = "secours"; s3["cat_poi"] = "hopital"; s3["pnj"] = "Infirmière Loïc"; s3["nom"] = "Dispensaire"; s3["lat"] = -21.2795; s3["lon"] = 165.6310; scenarios.append(s3)
        var s4 := Dictionary(); s4["type"] = "convoyage"; s4["cat_poi"] = "station"; s4["pnj"] = "Tonton Manu"; s4["nom"] = "Station-Service"; s4["lat"] = -21.0740; s4["lon"] = 165.3980; scenarios.append(s4)
    else:
        var i1 := Dictionary(); i1["type"] = "gendarmerie"; i1["cat_poi"] = "police"; i1["pnj"] = "Brigadier Moreau"; i1["nom"] = "Brigade / Poste de Police"; i1["lat"] = -22.2758; i1["lon"] = 166.4580; scenarios.append(i1)
        var i2 := Dictionary(); i2["type"] = "ravitaillement"; i2["cat_poi"] = "magasin"; i2["pnj"] = "Gérant Dupont"; i2["nom"] = "Supermarché / Boulangerie"; i2["lat"] = -22.2780; i2["lon"] = 166.4550; scenarios.append(i2)
        var i3 := Dictionary(); i3["type"] = "secours"; i3["cat_poi"] = "hopital"; i3["pnj"] = "Médecin-Chef Valérie"; i3["nom"] = "Centre Médical / Hôpital"; i3["lat"] = -22.2720; i3["lon"] = 166.4520; scenarios.append(i3)
        var i4 := Dictionary(); i4["type"] = "convoyage"; i4["cat_poi"] = "station"; i4["pnj"] = "Capitaine Marc"; i4["nom"] = "Dépôt Carburant / Station"; i4["lat"] = -22.2650; i4["lon"] = 166.4480; scenarios.append(i4)
    var sc : Dictionary = scenarios[(mission_num - 1) % scenarios.size()]
    mission_type = sc["type"]; mission_pnj_nom = sc["pnj"]; mission_action_faite = false
    var p_main = get_parent()
    mission_bois_depart = p_main.bois if p_main != null else 0
    eclaireur_actif = (mission_type == "convoyage")
    var lieu_trouve := _choisir_poi_proche(pos_actuelle, sc["cat_poi"]) if (sc.has("cat_poi") and pos_actuelle != Vector2.ZERO) else Dictionary()
    mission_cible = lieu_trouve["pos"] if lieu_trouve.size() > 0 else (pos_actuelle + Vector2(320, -240) if pos_actuelle != Vector2.ZERO else gps_vers_jeu(sc["lat"], sc["lon"]))
    mission_lieu_nom = lieu_trouve["nom"] if lieu_trouve.size() > 0 else sc["nom"]
    if balise_sol != null: balise_sol.position = mission_cible
    if p_main != null and p_main.get("pnj") != null: p_main.pnj.creer_pnj_mission(mission_cible, mission_pnj_nom)
    mission_chrono = 30.0 if mission_type == "defense" else 0.0
    mission_titre = "Mission #" + str(mission_num) + " : " + mission_lieu_nom + " -> " + mission_pnj_nom
    if eclaireur_pnj != null:
        eclaireur_pnj.visible = eclaireur_actif
        if eclaireur_actif: eclaireur_pnj.position = pos_actuelle + Vector2(95, 0)
    if p_main != null and p_main.get("pop") != null and mission_type == "gendarmerie":
        for _k in range(2): p_main.pop.spawn_ennemi(mission_cible + Vector2(rand_range(-160, 160), rand_range(-160, 160)), 1)

func _verifier_objectif_accompli(_pos_joueur : Vector2) -> String:
    var p_main = get_parent()
    if mission_type == "tribu":
        var recolte : int = (p_main.bois - mission_bois_depart) if p_main != null else 15
        if recolte < 15: return "🪓 Étape 1/2 : Récolte encore " + str(15 - recolte) + " bois [C] puis parle à " + mission_pnj_nom + " [Y]"
    elif mission_type == "ravitaillement" and not mission_action_faite:
        return "🏪 Étape 1/2 : Entre/Interagis avec le magasin " + mission_lieu_nom + " [E], puis parle à " + mission_pnj_nom + " [Y]"
    elif mission_type == "secours" and not mission_action_faite:
        return "🏥 Étape 1/2 : Prépare la trousse au dispensaire " + mission_lieu_nom + " [E]"
    elif mission_type == "convoyage" and eclaireur_pnj != null and eclaireur_pnj.position.distance_to(mission_cible) > 160.0:
        return "🚙 Escorte le 4x4 vert jusqu'à " + mission_lieu_nom
    elif mission_type == "gendarmerie" and p_main != null and p_main.get("pop") != null:
        var proches := 0
        for en in p_main.pop.ennemis:
            if is_instance_valid(en) and en.position.distance_to(mission_cible) < 550.0: proches += 1
        if proches > 0: return "🚓 Neutralise les " + str(proches) + " pilleurs autour de " + mission_lieu_nom
    return ""

func valider_dialogue_pnj(pos_joueur : Vector2, hud : CanvasLayer) -> int:
    if pos_joueur.distance_to(mission_cible) > 240.0:
        hud.flash_msg("🧭 Va d'abord à " + mission_lieu_nom + " (~" + str(int(pos_joueur.distance_to(mission_cible) / 16.5)) + " m) !")
        return 0
    var blocage := _verifier_objectif_accompli(pos_joueur)
    if blocage != "":
        hud.flash_msg(blocage); return 0
    var gain := 110 + (mission_num * 15)
    var ancien := mission_pnj_nom
    mission_num += 1
    generer_nouvelle_mission(pos_joueur)
    hud.flash_msg("🏆 " + ancien + " : « Merci frère ! » -> Cap sur : " + mission_lieu_nom, 5.0)
    return gain

func maj_trafic_et_mission(delta : float, pos_joueur : Vector2, hud : CanvasLayer) -> int:
    if fleche_boussole != null:
        fleche_boussole.position = pos_joueur; fleche_boussole.rotation = (mission_cible - pos_joueur).angle()
    if eclaireur_actif and eclaireur_pnj != null and eclaireur_pnj.position.distance_to(mission_cible) > 110.0:
        var d_j := eclaireur_pnj.position.distance_to(pos_joueur)
        var vit := 310.0 if d_j < 450.0 else (110.0 if d_j < 850.0 else 0.0)
        var dir_e := (mission_cible - eclaireur_pnj.position).normalized()
        eclaireur_pnj.rotation = dir_e.angle(); eclaireur_pnj.position += dir_e * vit * delta
    var dist_m : int = int(pos_joueur.distance_to(mission_cible) / 16.5)
    if hud.get("_t_msg") != null and hud._t_msg <= 0.0:
        if dist_m > 14:
            hud.msg_label.text = "🧭 GPS (#" + str(mission_num) + ") : " + mission_lieu_nom + " (" + str(dist_m) + " m) | PNJ : " + mission_pnj_nom
        else:
            var bl := _verifier_objectif_accompli(pos_joueur)
            hud.msg_label.text = bl if bl != "" else ("✅ Étape 2/2 : Parle à " + mission_pnj_nom + " [Y] devant " + mission_lieu_nom + " !")
    return 0

func maj_radar(hud : CanvasLayer, pos_j : Vector2, allies : Array, vehicules : Array, cotes : Array = Array()):
    _cd_radar += 0.033
    if _cd_radar < 0.45: return
    _cd_radar = 0.0
    for p in points_radar:
        if is_instance_valid(p): p.queue_free()
    points_radar.clear()
    var centre := Vector2(917, 182); var ech := 0.035
    var step_c := int(max(1, int(cotes.size() / 120))); var idx_c := 0
    while idx_c < cotes.size():
        ajouter_blip(hud, centre + (cotes[idx_c] - pos_j) * ech, Color(0.15, 0.78, 0.90, 0.85), 2); idx_c += step_c
    ajouter_blip(hud, centre + (mission_cible - pos_j) * ech, Color(1.0, 0.9, 0.1), 6)
    for a in allies:
        if is_instance_valid(a): ajouter_blip(hud, centre + (a.position - pos_j) * ech, Color(0.2, 1.0, 0.4), 4)
    for v in vehicules:
        if is_instance_valid(v): ajouter_blip(hud, centre + (v.position - pos_j) * ech, Color(0.3, 0.7, 1.0), 4)

func ajouter_blip(hud : CanvasLayer, pos : Vector2, coul : Color, taille : int):
    if pos.x < 838 or pos.x > 996 or pos.y < 103 or pos.y > 261: return
    var b := ColorRect.new(); b.color = coul; b.rect_position = pos; b.rect_size = Vector2(taille, taille)
    hud.add_child(b); points_radar.append(b)
