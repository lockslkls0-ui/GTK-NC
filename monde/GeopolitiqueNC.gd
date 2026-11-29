extends Node2D

var communes := Array()
var _t_tribut := 0.0
var _t_raid := 85.0
var victoire_affichee := false
var panneau : ColorRect
var box_liste : VBoxContainer
var lbl_resume : Label

func _g2j(lat : float, lon : float) -> Vector2:
    var lat0 := -22.3015; var lon0 := 166.4410; var ech := 1650000.0
    return Vector2((lon - lon0) * ech * cos(deg2rad(lat0)), -(lat - lat0) * ech)

func _add_c(nom : String, lat : float, lon : float, inf_dep : float = 0.0):
    var c := Dictionary(); c["nom"] = nom; c["pos"] = _g2j(lat, lon); c["inf"] = inf_dep
    communes.append(c)

func _ready():
    _add_c("Houaïlou", -21.2652, 165.6159, 60.0)
    _add_c("Nouméa", -22.2758, 166.4580, 0.0)
    _add_c("Dumbéa", -22.1500, 166.4500, 0.0)
    _add_c("Païta", -22.1333, 166.3667, 0.0)
    _add_c("Le Mont-Dore", -22.2667, 166.5667, 0.0)
    _add_c("Yaté", -22.1500, 166.9333, 20.0)
    _add_c("Île des Pins", -22.6167, 167.4833, 25.0)
    _add_c("Boulouparis", -21.8667, 166.0500, 10.0)
    _add_c("La Foa", -21.7108, 165.8276, 15.0)
    _add_c("Sarraméa", -21.6417, 165.8444, 30.0)
    _add_c("Farino", -21.6667, 165.7667, 20.0)
    _add_c("Moindou", -21.6833, 165.6833, 15.0)
    _add_c("Bourail", -21.5700, 165.4800, 10.0)
    _add_c("Poya", -21.3500, 165.1500, 15.0)
    _add_c("Pouembout", -21.1167, 164.9000, 10.0)
    _add_c("Koné", -21.0590, 164.8658, 15.0)
    _add_c("Voh", -20.9667, 164.7000, 20.0)
    _add_c("Kaala-Gomen", -20.6667, 164.4000, 20.0)
    _add_c("Koumac", -20.5667, 164.2833, 10.0)
    _add_c("Poum", -20.2333, 164.0167, 25.0)
    _add_c("Bélep", -19.7333, 163.6667, 35.0)
    _add_c("Ouégoa", -20.3500, 164.4333, 25.0)
    _add_c("Pouébo", -20.4000, 164.5667, 30.0)
    _add_c("Hienghène", -20.6833, 164.9333, 35.0)
    _add_c("Touho", -20.7833, 165.2333, 35.0)
    _add_c("Poindimié", -20.9333, 165.3333, 30.0)
    _add_c("Ponérihouen", -21.0740, 165.3980, 40.0)
    _add_c("Kouaoua", -21.3967, 165.8267, 30.0)
    _add_c("Canala", -21.5250, 165.9611, 35.0)
    _add_c("Thio", -21.6167, 166.2167, 20.0)
    _add_c("Lifou", -20.9160, 167.2630, 45.0)
    _add_c("Maré", -21.5167, 167.9833, 40.0)
    _add_c("Ouvéa", -20.6500, 166.5667, 40.0)


var origine_commune := "Houaïlou"
var origine_lieu := "Tribu de Néâria"
var camp_joueur := 0

func appliquer_equilibre_initial(com_depart : String, lieu_depart : String, camp_id : int):
    origine_commune = com_depart; origine_lieu = lieu_depart; camp_joueur = camp_id
    var sud_urbain := Array(["Nouméa", "Dumbéa", "Païta", "Le Mont-Dore", "Boulouparis", "La Foa", "Bourail", "Koumac"])
    for c in communes:
        var nm : String = c["nom"]
        var est_urb : bool = sud_urbain.has(nm)
        if nm == com_depart:
            var chez_soi_maj : bool = (camp_id == 0 and not est_urb) or (camp_id == 1 and est_urb)
            c["inf"] = 88.0 if chez_soi_maj else 55.0
        elif camp_id == 0:
            c["inf"] = 55.0 if not est_urb else 10.0
        else:
            c["inf"] = 55.0 if est_urb else 10.0

func rang_clan(nb_lock : int) -> String:
    if nb_lock >= 33: return "👑 SOUVERAIN DU CAILLOU (33/33 — VICTOIRE TOTALE)"
    elif nb_lock >= 20: return "🔥 CHEF DE PROVINCE (" + str(nb_lock) + "/33)"
    elif nb_lock >= 10: return "🛡️ SEIGNEUR DE BROUSSE (" + str(nb_lock) + "/33)"
    elif nb_lock >= 3: return "🌴 CHEF DE RÉSEAU (" + str(nb_lock) + "/33)"
    return "🌱 ÉCLAIREUR DE TRIBU (" + str(nb_lock) + "/33)"

func commune_proche(pos : Vector2) -> Dictionary:
    var best := Dictionary(); var d_min := 1e18
    for c in communes:
        var d : float = pos.distance_to(c["pos"])
        if d < d_min:
            d_min = d; best = c
    return best

func ajouter_influence(pos : Vector2, delta_inf : float, raison : String = ""):
    var c := commune_proche(pos)
    if c.empty(): return
    var anc : float = c["inf"]
    c["inf"] = clamp(anc + delta_inf, 0.0, 100.0)
    var m = get_parent()
    if m != null and m.get("hud") != null:
        if anc < 85.0 and c["inf"] >= 85.0:
            var nb_l := 0
            for cm in communes:
                if cm["inf"] >= 85.0: nb_l += 1
            m.gagner_xp(150.0, "Commune verrouillée")
            if nb_l >= 33 and not victoire_affichee:
                victoire_affichee = true
                m.hud.flash_msg("👑 VICTOIRE ABSOLUE ! LES 33 COMMUNES SONT VERROUILLÉES À 85%+ !", 10.0)
            else:
                m.hud.flash_msg("🔒 COMMUNE VERROUILLÉE À " + str(int(c["inf"])) + "% : " + c["nom"].to_upper() + " | " + rang_clan(nb_l), 5.0)
        elif raison != "":
            m.hud.flash_msg("🏴 " + c["nom"] + " : " + str(int(c["inf"])) + "% (" + raison + ")")

func _process(delta):
    var m = get_parent()
    if m == null or m.get("joueur") == null: return
    _t_tribut += delta
    if _t_tribut >= 45.0:
        _t_tribut = 0.0
        var nb_r := 0; var nb_l := 0
        for c in communes:
            if c["inf"] >= 50.0: nb_r += 1
            if c["inf"] >= 85.0: nb_l += 1
        if nb_r > 0:
            var gf := nb_r * 350 + nb_l * 250; var gb := nb_r * 8
            m.eco.argent += gf; m.bois += gb
            m.hud.flash_msg("💰 Tribut (" + rang_clan(nb_l) + ") : +" + str(gf) + " F & +" + str(gb) + " Bois !")
    _t_raid -= delta
    if _t_raid <= 0.0:
        _t_raid = 120.0
        for c in communes:
            if c["inf"] >= 25.0 and c["inf"] < 85.0:
                c["inf"] = max(0.0, c["inf"] - 15.0)
                m.hud.flash_msg("⚔️ Contre-attaque ennemie sur " + c["nom"] + " (" + str(int(c["inf"])) + "% — Monte à 85% pour verrouiller !)", 5.0)
                break

func basculer_panneau():
    var m = get_parent()
    if m == null or m.get("hud") == null: return
    if panneau == null:
        panneau = ColorRect.new(); panneau.color = Color(0.04, 0.08, 0.13, 0.97); panneau.rect_position = Vector2(240, 80); panneau.rect_size = Vector2(800, 520); panneau.visible = false
        var t := Label.new(); t.text = "🏴 DOMINATION GÉOPOLITIQUE & RÉSEAU DU CLAN (33 Communes — Verrouillage à 85%+)"; t.rect_position = Vector2(24, 16); panneau.add_child(t)
        lbl_resume = Label.new(); lbl_resume.rect_position = Vector2(24, 44); panneau.add_child(lbl_resume)
        var b_cl := Button.new(); b_cl.text = "❌ Fermer [N]"; b_cl.rect_position = Vector2(620, 14); b_cl.rect_size = Vector2(156, 36); b_cl.focus_mode = 0
        b_cl.connect("pressed", self, "basculer_panneau"); panneau.add_child(b_cl)
        var sc := ScrollContainer.new(); sc.rect_position = Vector2(24, 84); sc.rect_size = Vector2(752, 416); panneau.add_child(sc)
        box_liste = VBoxContainer.new(); box_liste.size_flags_horizontal = 3; sc.add_child(box_liste)
        m.hud.add_child(panneau)
    panneau.visible = not panneau.visible
    if panneau.visible: _rafraichir_panneau()

func _rafraichir_panneau():
    for ch in box_liste.get_children(): ch.queue_free()
    var nb_r := 0; var nb_l := 0
    for c in communes:
        if c["inf"] >= 50.0: nb_r += 1
        if c["inf"] >= 85.0: nb_l += 1
        var row := HBoxContainer.new(); row.rect_min_size = Vector2(730, 36); box_liste.add_child(row)
        var etat := "🔒 ACQUISE (85%+)" if c["inf"] >= 85.0 else ("🟢 RALLIÉE" if c["inf"] >= 50.0 else "⚪ NEUTRE")
        var lb := Label.new(); lb.text = etat + " | " + c["nom"] + " : " + str(int(c["inf"])) + "%"; lb.size_flags_horizontal = 3; row.add_child(lb)
        if c["inf"] >= 50.0:
            var bt := Button.new(); bt.text = "🚁 Voyage Relais"; bt.rect_min_size = Vector2(150, 32); bt.focus_mode = 0
            var args := Array(); args.append(c["pos"]); args.append(c["nom"])
            bt.connect("pressed", self, "_tp_commune", args); row.add_child(bt)
    lbl_resume.text = rang_clan(nb_l) + " | Ralliées : " + str(nb_r) + "/33 | Tribut : +" + str(nb_r * 350 + nb_l * 250) + " F / 45s"

func _tp_commune(pos : Vector2, nom : String):
    var m = get_parent()
    if m != null and m.get("joueur") != null:
        m.joueur.position = pos; panneau.visible = false
        m.hud.flash_msg("🚁 Déploiement via le réseau du Clan : " + nom)
