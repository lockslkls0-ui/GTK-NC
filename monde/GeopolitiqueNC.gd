extends Node2D

var communes := Array()
var _t_tribut := 0.0
var _t_raid := 65.0
var victoire_affichee := false
var panneau : ColorRect
var box_liste : VBoxContainer
var lbl_resume : Label

func _ready():
    var f = File.new()
    if f.open("res://nc_toponymes.json", File.READ) == OK:
        var j = JSON.parse(f.get_as_text()); f.close()
        if j.error == OK and typeof(j.result) == TYPE_DICTIONARY:
            var lat0 := -22.3015; var lon0 := 166.4410; var ech := 1650000.0
            for t in j.result.get("toponymes", Array()):
                if str(t.get("cat", "")) == "commune":
                    var pt := Vector2((float(t["lon"]) - lon0) * ech * cos(deg2rad(lat0)), -(float(t["lat"]) - lat0) * ech)
                    var nom_c := str(t["nom"])
                    var inf := 55.0 if ("Houa" in nom_c) else 0.0
                    var c := Dictionary(); c["nom"] = nom_c; c["pos"] = pt; c["inf"] = inf
                    communes.append(c)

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
            if nb_l >= communes.size() and communes.size() > 0 and not victoire_affichee:
                victoire_affichee = true
                m.hud.flash_msg("👑 VICTOIRE ABSOLUE ! LES 33 COMMUNES SONT VERROUILLÉES À 85%+ ! TU ES SOUVERAIN DU CAILLOU !", 10.0)
            else:
                m.hud.flash_msg("🔒 COMMUNE VERROUILLÉE À " + str(int(c["inf"])) + "% : " + c["nom"].to_upper() + " | Rang : " + rang_clan(nb_l), 5.0)
        elif raison != "":
            m.hud.flash_msg("🏴 " + c["nom"] + " : " + str(int(c["inf"])) + "% (" + raison + ")")

func _process(delta):
    var m = get_parent()
    if m == null or m.get("joueur") == null: return
    _t_tribut += delta
    if _t_tribut >= 45.0:
        _t_tribut = 0.0
        var nb_ralliees := 0; var nb_lock := 0
        for c in communes:
            if c["inf"] >= 50.0: nb_ralliees += 1
            if c["inf"] >= 85.0: nb_lock += 1
        if nb_ralliees > 0:
            var gain_f := nb_ralliees * 350 + nb_lock * 250
            var gain_b := nb_ralliees * 8
            m.eco.argent += gain_f; m.bois += gain_b
            m.hud.flash_msg("💰 Tribut (" + rang_clan(nb_lock) + ") : +" + str(gain_f) + " F & +" + str(gain_b) + " Bois !")
    _t_raid -= delta
    if _t_raid <= 0.0:
        _t_raid = 120.0
        for c in communes:
            if c["inf"] >= 25.0 and c["inf"] < 85.0:
                c["inf"] = max(0.0, c["inf"] - 15.0)
                m.hud.flash_msg("⚔️ Contre-attaque ennemie sur " + c["nom"] + " (" + str(int(c["inf"])) + "% — Monte à 85% pour verrouiller !)", 5.0)
                break

func _input(event):
    if event is InputEventKey and event.pressed and not event.echo and event.scancode == KEY_N:
        basculer_panneau()

func basculer_panneau():
    var m = get_parent()
    if m == null or m.get("hud") == null: return
    if panneau == null:
        panneau = ColorRect.new(); panneau.color = Color(0.04, 0.08, 0.13, 0.97); panneau.rect_position = Vector2(250, 90); panneau.rect_size = Vector2(780, 510); panneau.visible = false
        var t := Label.new(); t.text = "🏴 DOMINATION GÉOPOLITIQUE & RÉSEAU DU CLAN (Objectif : 33/33 Communes à 85%+)"; t.rect_position = Vector2(24, 16); panneau.add_child(t)
        lbl_resume = Label.new(); lbl_resume.rect_position = Vector2(24, 44); panneau.add_child(lbl_resume)
        var b_cl := Button.new(); b_cl.text = "❌ Fermer [N]"; b_cl.rect_position = Vector2(600, 14); b_cl.rect_size = Vector2(156, 36); b_cl.focus_mode = 0
        b_cl.connect("pressed", self, "basculer_panneau"); panneau.add_child(b_cl)
        var sc := ScrollContainer.new(); sc.rect_position = Vector2(24, 84); sc.rect_size = Vector2(732, 406); panneau.add_child(sc)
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
        var row := HBoxContainer.new(); row.rect_min_size = Vector2(710, 36); box_liste.add_child(row)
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
