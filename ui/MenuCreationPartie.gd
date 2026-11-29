extends CanvasLayer

var main_ref = null
var opt_commune : OptionButton
var opt_lieu : OptionButton
var opt_camp : OptionButton
var lbl_resume : Label
var lieux_nc := Array()

func _ready():
    layer = 32
    pause_mode = 2
    visible = false
    var fond := ColorRect.new(); fond.color = Color(0.03, 0.06, 0.10, 0.96); fond.rect_size = Vector2(1280, 720); add_child(fond)
    var box := ColorRect.new(); box.color = Color(0.06, 0.11, 0.17, 0.98); box.rect_position = Vector2(260, 100); box.rect_size = Vector2(760, 500); add_child(box)
    var t := Label.new(); t.text = "🌴 IDENTITÉ & ALIGNEMENT — NOUVELLE PARTIE GTK-NC"; t.rect_position = Vector2(290, 120); t.add_color_override("font_color", Color(1.0, 0.88, 0.25)); add_child(t)
    var l1 := Label.new(); l1.text = "1. Choisis ta Commune d'origine (parmi les 33 communes) :"; l1.rect_position = Vector2(290, 165); add_child(l1)
    opt_commune = OptionButton.new(); opt_commune.rect_position = Vector2(290, 192); opt_commune.rect_size = Vector2(700, 38); opt_commune.focus_mode = 0
    opt_commune.connect("item_selected", self, "_on_commune_change"); add_child(opt_commune)
    var l2 := Label.new(); l2.text = "2. Choisis ta Tribu ou ton Quartier précis de départ :"; l2.rect_position = Vector2(290, 245); add_child(l2)
    opt_lieu = OptionButton.new(); opt_lieu.rect_position = Vector2(290, 272); opt_lieu.rect_size = Vector2(700, 38); opt_lieu.focus_mode = 0; add_child(opt_lieu)
    var l3 := Label.new(); l3.text = "3. Choisis ton Camp & Vision du Caillou :"; l3.rect_position = Vector2(290, 325); add_child(l3)
    opt_camp = OptionButton.new(); opt_camp.rect_position = Vector2(290, 352); opt_camp.rect_size = Vector2(700, 38); opt_camp.focus_mode = 0
    opt_camp.add_item("🌿 Vivre comme ça — Coutume, Autonomie & Réseau des Tribus")
    opt_camp.add_item("🏛️ Revenir à avant — Ordre, Institutions & Continuité")
    opt_camp.connect("item_selected", self, "_maj_resume"); add_child(opt_camp)
    lbl_resume = Label.new(); lbl_resume.rect_position = Vector2(290, 410); lbl_resume.rect_size = Vector2(700, 60); lbl_resume.autowrap = true; add_child(lbl_resume)
    var b_go := Button.new(); b_go.text = "🚀 LANCER L'AVENTURE DEPUIS CHEZ MOI"; b_go.rect_position = Vector2(290, 495); b_go.rect_size = Vector2(700, 52); b_go.focus_mode = 0
    b_go.connect("pressed", self, "_lancer_partie"); add_child(b_go)

func ouvrir(m):
    main_ref = m
    if lieux_nc.empty() and m.get("carte") != null: lieux_nc = m.carte.lieux_nommes
    if opt_commune.get_item_count() == 0 and m.get("geo") != null:
        for c in m.geo.communes: opt_commune.add_item(c["nom"])
    _on_commune_change(0)
    visible = true

func _on_commune_change(idx : int):
    opt_lieu.clear()
    if main_ref == null or main_ref.get("geo") == null: return
    var c : Dictionary = main_ref.geo.communes[idx]
    var pos_c : Vector2 = c["pos"]
    opt_lieu.add_item("📍 Centre / Chefferie de " + c["nom"])
    opt_lieu.set_item_metadata(0, pos_c)
    var k := 1
    for l in lieux_nc:
        if typeof(l) == TYPE_DICTIONARY and l.has("pos") and l["pos"].distance_to(pos_c) < 280000.0:
            opt_lieu.add_item("🌴 " + str(l["nom"]))
            opt_lieu.set_item_metadata(k, l["pos"]); k += 1
            if k >= 25: break
    _maj_resume(opt_camp.selected)

func _maj_resume(camp_id : int):
    if camp_id == 0:
        lbl_resume.text = "Camp Coutume & Autonomie : Tes alliés sont les clans, tribus et communes autonomes (Nord, Est, Îles + refuge sacré de Saint-Louis). Les milices adverses tiennent surtout Nouméa et le Sud."
    else:
        lbl_resume.text = "Camp Ordre & Institutions : Tes alliés sont les quartiers urbains, institutions et forces d'ordre (Grand Nouméa & Côte Ouest). Les factions adverses tiennent la brousse et les milices de quartier (Saint-Louis reste refuge neutre)."

func _lancer_partie():
    if main_ref == null: return
    var idx_c : int = opt_commune.selected
    var c : Dictionary = main_ref.geo.communes[idx_c]
    var pos_dep : Vector2 = opt_lieu.get_item_metadata(opt_lieu.selected)
    var lieu_txt : String = opt_lieu.get_item_text(opt_lieu.selected)
    var camp_id : int = opt_camp.selected
    main_ref.joueur.position = pos_dep
    if main_ref.get("geo") != null:
        main_ref.geo.appliquer_equilibre_initial(c["nom"], lieu_txt, camp_id)
    visible = false
    get_tree().paused = false
    main_ref.hud.flash_msg("🌴 Bienvenue chez toi à " + lieu_txt + " (" + c["nom"] + ") — Commune verrouillée à 85% !", 6.0)
