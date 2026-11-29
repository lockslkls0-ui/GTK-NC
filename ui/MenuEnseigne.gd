extends ColorRect

var main_ref = null
var cat_act := ""
var nom_act := ""
var lbl_titre : Label
var lbl_info : Label
var box_btns : VBoxContainer

func _ready():
    color = Color(0.05, 0.09, 0.14, 0.97); rect_position = Vector2(310, 140); rect_size = Vector2(660, 400); visible = false
    lbl_titre = Label.new(); lbl_titre.rect_position = Vector2(24, 18); add_child(lbl_titre)
    lbl_info = Label.new(); lbl_info.rect_position = Vector2(24, 48); add_child(lbl_info)
    box_btns = VBoxContainer.new(); box_btns.rect_position = Vector2(24, 92); box_btns.rect_size = Vector2(612, 240); add_child(box_btns)
    var b_ferm := Button.new(); b_ferm.text = "❌ Fermer [Échap]"; b_ferm.rect_position = Vector2(24, 344); b_ferm.rect_size = Vector2(612, 40); b_ferm.focus_mode = 0
    b_ferm.connect("pressed", self, "_fermer"); add_child(b_ferm)

func ouvrir(m, cat : String, nom : String):
    main_ref = m; cat_act = cat; nom_act = nom; visible = true
    for c in box_btns.get_children(): c.queue_free()
    lbl_info.text = "Solde : " + str(m.eco.argent) + " F CFP | Bois : " + str(m.bois) + " | Métal : " + str(m.metal)
    if cat == "station":
        lbl_titre.text = "⛽ STATION-SERVICE & GARAGE : " + nom.to_upper()
        _add_btn("⛽ Plein d'essence 100% + 1 Bidon (400 F)", "_act_st_plein")
        _add_btn("🔧 Réparation carrosserie 100% (500 F)", "_act_st_rep")
        _add_btn("⚡ Kit Turbo Brousse +25% vitesse véhicule (1500 F)", "_act_st_turbo")
    elif cat == "hopital":
        lbl_titre.text = "🏥 DISPENSAIRE / HÔPITAL : " + nom.to_upper()
        _add_btn("❤️ Soins complets 100% Santé & Énergie (300 F)", "_act_ho_soin")
        _add_btn("🎒 Trousse médicale +3 Vivres (600 F)", "_act_ho_kit")
    elif cat == "police":
        lbl_titre.text = "🚓 GENDARMERIE / POLICE : " + nom.to_upper()
        _add_btn("🛡️ Gilet Pare-Balles Tactique Armure 100% (900 F)", "_act_po_gilet")
        _add_btn("🔫 Caisse de Munitions +60 Balles (500 F)", "_act_po_mun")
    else:
        lbl_titre.text = "🏪 MAGASIN & COMPTOIR D'ÉCHANGE : " + nom.to_upper()
        _add_btn("🪵 Vendre 30 Bois -> +600 F CFP", "_act_mg_vendre_bois")
        _add_btn("🔩 Vendre 15 Métal -> +750 F CFP", "_act_mg_vendre_metal")
        _add_btn("🥫 Acheter Pack Survie : +4 Vivres +1 Bidon (450 F)", "_act_mg_pack")

func _add_btn(txt : String, fn : String):
    var b := Button.new(); b.text = txt; b.rect_min_size = Vector2(610, 56); b.focus_mode = 0
    b.connect("pressed", self, fn); box_btns.add_child(b)

func _fermer(): visible = false

func _maj_msg(txt : String):
    if main_ref != null:
        main_ref.hud.msg_label.text = txt
        if main_ref.get("audio") != null: main_ref.audio.p_ok.play()
        ouvrir(main_ref, cat_act, nom_act)

func _act_st_plein():
    if main_ref.eco.argent < 400: _maj_msg("❌ Pas assez de F CFP (400 F requis)"); return
    main_ref.eco.argent -= 400; main_ref.bidons += 1
    if main_ref.joueur.en_vehicule and main_ref.joueur.vehicule_ref != null: main_ref.joueur.vehicule_ref.set_meta("essence", 100.0)
    _maj_msg("⛽ Plein fait + 1 Bidon ajouté !")

func _act_st_rep():
    if main_ref.eco.argent < 500: _maj_msg("❌ Pas assez de F CFP (500 F requis)"); return
    main_ref.eco.argent -= 500
    if main_ref.joueur.en_vehicule and main_ref.joueur.vehicule_ref != null: main_ref.joueur.vehicule_ref.set_meta("pv_veh", 100.0)
    _maj_msg("🔧 Carrosserie réparée à 100 % !")

func _act_st_turbo():
    if main_ref.eco.argent < 1500: _maj_msg("❌ Pas assez de F CFP (1500 F requis)"); return
    main_ref.eco.argent -= 1500
    if main_ref.joueur.en_vehicule and main_ref.joueur.vehicule_ref != null:
        var vm : float = float(main_ref.joueur.vehicule_ref.get_meta("vit_max")) * 1.25
        main_ref.joueur.vehicule_ref.set_meta("vit_max", vm); main_ref.joueur.vehicule_ref.set_meta("vit", vm)
    _maj_msg("⚡ Kit Turbo Brousse installé (+25 % vitesse) !")

func _act_ho_soin():
    if main_ref.eco.argent < 300: _maj_msg("❌ Pas assez de F CFP (300 F requis)"); return
    main_ref.eco.argent -= 300; main_ref.joueur.pv = main_ref.joueur.pv_max; main_ref.joueur.energie = main_ref.joueur.energie_max
    _maj_msg("🏥 Soins complets effectués (Santé & Énergie 100 %) !")

func _act_ho_kit():
    if main_ref.eco.argent < 600: _maj_msg("❌ Pas assez de F CFP (600 F requis)"); return
    main_ref.eco.argent -= 600; main_ref.vivres += 3; main_ref.gagner_xp(25.0, "Soins")
    _maj_msg("🎒 +3 Vivres & trousse médicale achetés !")

func _act_po_gilet():
    if main_ref.eco.argent < 900: _maj_msg("❌ Pas assez de F CFP (900 F requis)"); return
    main_ref.eco.argent -= 900; main_ref.armure = 100.0; main_ref.tenue_nom = "Gilet Tactique"
    _maj_msg("🛡️ Gilet Pare-Balles équipé (Armure 100 %) !")

func _act_po_mun():
    if main_ref.eco.argent < 500: _maj_msg("❌ Pas assez de F CFP (500 F requis)"); return
    main_ref.eco.argent -= 500; main_ref.armes.reserve += 60
    _maj_msg("🔫 +60 Balles ajoutées à ta réserve !")

func _act_mg_vendre_bois():
    if main_ref.bois < 30: _maj_msg("❌ Il faut 30 Bois minimum !"); return
    main_ref.bois -= 30; main_ref.eco.argent += 600; main_ref.gagner_xp(20.0, "Commerce")
    _maj_msg("🪵 30 Bois vendus -> +600 F CFP !")

func _act_mg_vendre_metal():
    if main_ref.metal < 15: _maj_msg("❌ Il faut 15 Métal minimum !"); return
    main_ref.metal -= 15; main_ref.eco.argent += 750; main_ref.gagner_xp(25.0, "Commerce")
    _maj_msg("🔩 15 Métal vendus -> +750 F CFP !")

func _act_mg_pack():
    if main_ref.eco.argent < 450: _maj_msg("❌ Pas assez de F CFP (450 F requis)"); return
    main_ref.eco.argent -= 450; main_ref.vivres += 4; main_ref.bidons += 1
    _maj_msg("🥫 Pack Survie acheté (+4 Vivres, +1 Bidon) !")
