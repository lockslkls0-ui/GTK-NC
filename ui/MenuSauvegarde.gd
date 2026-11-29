extends ColorRect

var main_ref = null
var lbl_etat : Label
var liste_box : VBoxContainer
var slots := Array(["autosave.json", "slot_1.json", "slot_2.json", "slot_3.json"])
var noms_slots := Array(["⚡ Sauvegarde Automatique", "🌴 Emplacement 1 (Tribu)", "🏙️ Emplacement 2 (Nouméa)", "⛵ Emplacement 3 (Libre)"])

func _ready():
    color = Color(0.05, 0.08, 0.13, 0.97); rect_position = Vector2(270, 110); rect_size = Vector2(740, 460); visible = false
    var t := Label.new(); t.text = "💾 SAUVEGARDES PRO GTK-NC (3 Emplacements + Auto-Save)"; t.rect_position = Vector2(24, 16); add_child(t)
    lbl_etat = Label.new(); lbl_etat.rect_position = Vector2(24, 46); add_child(lbl_etat)
    var b_clean := Button.new(); b_clean.text = "🧹 Nettoyer anciens doublons"; b_clean.rect_position = Vector2(24, 76); b_clean.rect_size = Vector2(320, 36); b_clean.focus_mode = 0
    b_clean.connect("pressed", self, "_nettoyer_anciens"); add_child(b_clean)
    var b_close := Button.new(); b_close.text = "❌ Fermer [F5/F9]"; b_close.rect_position = Vector2(380, 76); b_close.rect_size = Vector2(336, 36); b_close.focus_mode = 0
    b_close.connect("pressed", self, "_on_close"); add_child(b_close)
    liste_box = VBoxContainer.new(); liste_box.rect_position = Vector2(24, 128); liste_box.rect_size = Vector2(692, 310); add_child(liste_box)

func lister_sauvegardes() -> Array:
    var res := Array(); var dir = Directory.new()
    if not dir.dir_exists("user://sauvegardes"): dir.make_dir_recursive("user://sauvegardes")
    for s in slots:
        if dir.file_exists("user://sauvegardes/" + s): res.append(s)
    return res

func lire_infos(nom_f : String) -> Dictionary:
    var f = File.new()
    if f.open("user://sauvegardes/" + nom_f, File.READ) != OK: return {}
    var d = parse_json(f.get_as_text()); f.close()
    return d if typeof(d) == TYPE_DICTIONARY else {}

func _nettoyer_anciens():
    var dir = Directory.new(); var nb := 0
    if dir.open("user://sauvegardes") == OK:
        dir.list_dir_begin(true, true)
        var fn = dir.get_next()
        while fn != "":
            if fn.begins_with("save_") and fn.ends_with(".json"):
                dir.remove(fn); nb += 1
            fn = dir.get_next()
        dir.list_dir_end()
    lbl_etat.text = "🧹 " + str(nb) + " ancien(s) doublon(s) supprimé(s) !"
    rafraichir()

func rafraichir():
    for c in liste_box.get_children(): c.queue_free()
    for i in range(slots.size()):
        var nom_f : String = slots[i]; var titre_s : String = noms_slots[i]
        var row := HBoxContainer.new(); row.rect_min_size = Vector2(690, 56); liste_box.add_child(row)
        var d := lire_infos(nom_f)
        var info := titre_s + " — Vide" if d.empty() else titre_s + " | " + str(d.get("date_txt", "")) + " | Niv." + str(int(d.get("niveau", 1))) + " | " + str(int(d.get("pv", 100))) + " PV | " + str(int(d.get("bois", 0))) + " Bois"
        var b_load := Button.new(); b_load.text = "📂 " + info; b_load.size_flags_horizontal = 3; b_load.focus_mode = 0
        var a1 := Array(); a1.append(nom_f); b_load.connect("pressed", self, "_charger_fichier", a1); row.add_child(b_load)
        if i > 0:
            var b_sv := Button.new(); b_sv.text = "💾 Sauver"; b_sv.rect_min_size = Vector2(95, 48); b_sv.focus_mode = 0
            var a2 := Array(); a2.append(nom_f); b_sv.connect("pressed", self, "_sauver_slot", a2); row.add_child(b_sv)
        if not d.empty():
            var b_del := Button.new(); b_del.text = "🗑️"; b_del.rect_min_size = Vector2(46, 48); b_del.focus_mode = 0
            var a3 := Array(); a3.append(nom_f); b_del.connect("pressed", self, "_supprimer_slot", a3); row.add_child(b_del)

func _on_save():
    _sauver_slot("autosave.json")

func _supprimer_slot(nom_f : String):
    var dir = Directory.new()
    if dir.file_exists("user://sauvegardes/" + nom_f): dir.remove("user://sauvegardes/" + nom_f)
    lbl_etat.text = "🗑️ Emplacement effacé."; rafraichir()

func _sauver_slot(nom_f : String):
    var m = main_ref if main_ref != null else get_tree().get_root().get_node_or_null("Main")
    if m == null: return
    var dir = Directory.new()
    if not dir.dir_exists("user://sauvegardes"): dir.make_dir_recursive("user://sauvegardes")
    var dt := OS.get_datetime()
    var date_lisible := str(dt["day"]).pad_zeros(2) + "/" + str(dt["month"]).pad_zeros(2) + " à " + str(dt["hour"]).pad_zeros(2) + "h" + str(dt["minute"]).pad_zeros(2)
    var cons_save := Array()
    for c_it in m.constr.constructions:
        var it_d := Dictionary(); it_d["type"] = c_it["type"]; it_d["x"] = c_it["pos"].x; it_d["y"] = c_it["pos"].y; it_d["vert"] = c_it.get("vert", false)
        cons_save.append(it_d)
    var d := Dictionary()
    d["date_txt"] = date_lisible; d["x"] = m.joueur.position.x; d["y"] = m.joueur.position.y
    d["pv"] = m.joueur.pv; d["pv_max"] = m.joueur.pv_max; d["energie"] = m.joueur.energie
    d["armure"] = m.armure; d["niveau"] = m.niveau; d["xp"] = m.xp; d["xp_max"] = m.xp_max
    d["vague"] = m.vague;
    if m.get("geo") != null: d["orig_c"] = m.geo.origine_commune; d["orig_l"] = m.geo.origine_lieu; d["camp_j"] = m.geo.camp_joueur; d["argent"] = m.eco.argent; d["bois"] = m.bois; d["metal"] = m.metal
    d["bidons"] = m.bidons; d["vivres"] = m.vivres; d["reserve"] = m.armes.reserve; d["armes_deb"] = m.armes.debloquees
    d["abri_ok"] = m.constr.a_un_abri; d["ax"] = m.constr.dernier_abri.x; d["ay"] = m.constr.dernier_abri.y
    d["constructions"] = cons_save; d["zones_vues"] = (m.get_node("BrouillardDecouverte").zones_vues.keys() if m.has_node("BrouillardDecouverte") else Array())
    var f = File.new()
    if f.open("user://sauvegardes/" + nom_f, File.WRITE) == OK:
        f.store_string(to_json(d)); f.close()
        rafraichir(); m.hud.msg_label.text = "💾 Sauvegardé (" + date_lisible + ") !"

func _charger_fichier(nom_f : String):
    var m = main_ref if main_ref != null else get_tree().get_root().get_node_or_null("Main")
    var d := lire_infos(nom_f)
    if m == null or d.empty(): return
    m.joueur.position = Vector2(float(d.get("x", 0)), float(d.get("y", 0)))
    m.joueur.pv_max = float(d.get("pv_max", 100.0))
    m.joueur.pv = clamp(float(d.get("pv", 100.0)), 25.0, m.joueur.pv_max)
    m.joueur.energie = float(d.get("energie", 100.0))
    m.armure = float(d.get("armure", 35.0)); m.niveau = int(d.get("niveau", 1))
    m.xp = float(d.get("xp", 0.0)); m.xp_max = float(d.get("xp_max", 120.0))
    m.vague = int(d.get("vague", 1));
    if m.get("geo") != null and d.has("camp_j"): m.geo.appliquer_equilibre_initial(str(d.get("orig_c", "Houaïlou")), str(d.get("orig_l", "Tribu")), int(d.get("camp_j", 0))); m.eco.argent = int(d.get("argent", 2500))
    m.bois = int(d.get("bois", 140)); m.metal = int(d.get("metal", 60))
    m.bidons = int(d.get("bidons", 2)); m.vivres = int(d.get("vivres", 5))
    m.armes.reserve = int(d.get("reserve", 180))
    if d.has("armes_deb") and typeof(d["armes_deb"]) == TYPE_ARRAY:
        for ia in range(min(m.armes.debloquees.size(), d["armes_deb"].size())): m.armes.debloquees[ia] = bool(d["armes_deb"][ia])
    m.constr.a_un_abri = bool(d.get("abri_ok", false))
    m.constr.dernier_abri = Vector2(float(d.get("ax", 0)), float(d.get("ay", 0)))
    for c_old in m.constr.constructions:
        if c_old.has("bat") and is_instance_valid(c_old["bat"]): c_old["bat"].queue_free()
    m.constr.constructions.clear()
    if d.has("constructions") and typeof(d["constructions"]) == TYPE_ARRAY:
        for cs in d["constructions"]:
            var tp : int = int(cs.get("type", 1)); var p_c := Vector2(float(cs.get("x", 0)), float(cs.get("y", 0))); var vt : bool = bool(cs.get("vert", false))
            var bat := StaticBody2D.new(); bat.position = p_c; bat.collision_layer = 2; bat.collision_mask = 1
            var col := CollisionShape2D.new(); var sh := RectangleShape2D.new()
            sh.extents = (Vector2(9, 34) if vt else Vector2(34, 9)) if tp == 1 else (Vector2(44, 44) if tp == 2 else Vector2(22, 22))
            col.shape = sh; bat.add_child(col); m.constr.add_child(bat)
            var pvi := 1200.0 if tp == 1 else (2500.0 if tp == 2 else 1800.0)
            var rec := Dictionary(); rec["type"] = tp; rec["pos"] = p_c; rec["vert"] = vt; rec["ouvert"] = false; rec["pv"] = pvi; rec["pv_max"] = pvi; rec["bat"] = bat; rec["col"] = col; rec["cd"] = 0.0; rec["ang"] = 0.0
            m.constr.constructions.append(rec)
        m.constr.update()
    if m.has_node("BrouillardDecouverte") and d.has("zones_vues"):
        var br_n = m.get_node("BrouillardDecouverte"); br_n.zones_vues.clear()
        for zk in d["zones_vues"]: br_n.zones_vues[str(zk)] = true
        br_n.update()
    visible = false
    if m.get("menu_accueil") != null: m.menu_accueil.visible = false
    m.get_tree().paused = false
    m.hud.msg_label.text = "📂 Partie chargée (" + str(d.get("date_txt", nom_f)) + " | Niv." + str(m.niveau) + ") !"

func _on_close(): visible = false
