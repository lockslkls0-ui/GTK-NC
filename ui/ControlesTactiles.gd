extends CanvasLayer

var stick_actif := false
var stick_centre := Vector2(130, 560)
var dir_tactile := Vector2.ZERO
var vis_fond : ColorRect
var vis_curseur : ColorRect
var boutons := Array()
var mode_edition := false
var btn_drag = null
var echelle_btns := 1.0
var btn_edit : Button
var btn_plus : Button
var btn_moins : Button
var panel_build : HBoxContainer

func _ready():
    layer = 25
    if OS.get_name() != "Android" and OS.get_name() != "iOS":
        visible = false; set_process(false); return
    visible = true
    vis_fond = ColorRect.new(); vis_fond.color = Color(1, 1, 1, 0.14); vis_fond.rect_size = Vector2(140, 140); vis_fond.mouse_filter = 2; add_child(vis_fond)
    vis_curseur = ColorRect.new(); vis_curseur.color = Color(0.25, 0.92, 0.45, 0.75); vis_curseur.rect_size = Vector2(40, 40); vis_curseur.mouse_filter = 2; add_child(vis_curseur)
    _creer_btn("tir", "🔫 TIRER", Vector2(125, 125), Color(0.92, 0.22, 0.22, 0.78), KEY_SPACE)
    _creer_btn("act", "✋ Action", Vector2(105, 85), Color(0.18, 0.58, 0.92, 0.75), KEY_E)
    _creer_btn("veh", "🚙 Véhicule", Vector2(105, 85), Color(0.95, 0.62, 0.14, 0.75), KEY_F)
    _creer_btn("rec", "🤝 Recruter", Vector2(115, 85), Color(0.18, 0.78, 0.36, 0.75), KEY_G)
    _creer_btn("pnj", "🗣️ Parler", Vector2(115, 85), Color(0.88, 0.74, 0.16, 0.75), KEY_Y)
    _creer_btn("arm", "🔀 Arme", Vector2(105, 85), Color(0.45, 0.48, 0.56, 0.75), KEY_TAB)
    _creer_btn("rel", "🔄 Recharger", Vector2(98, 85), Color(0.32, 0.62, 0.52, 0.75), KEY_R)
    _creer_btn("feu", "🔥 Feu", Vector2(98, 85), Color(0.92, 0.45, 0.12, 0.75), KEY_B)
    _creer_btn("bom", "💣 Bombe", Vector2(98, 85), Color(0.75, 0.22, 0.22, 0.75), KEY_X)
    _creer_btn("geo", "🏴 Réseau", Vector2(115, 78), Color(0.92, 0.76, 0.18, 0.75), KEY_N)
    _creer_btn("mis", "📒 Missions", Vector2(115, 78), Color(0.98, 0.85, 0.22, 0.82), KEY_J)
    _creer_btn("rad", "📱 Radio", Vector2(105, 78), Color(0.16, 0.75, 0.94, 0.75), KEY_P)
    _creer_btn("sav", "💾 Sauver", Vector2(98, 78), Color(0.28, 0.52, 0.78, 0.75), KEY_F5)
    _creer_btn("bld", "🔨 Bâtir", Vector2(98, 78), Color(0.72, 0.48, 0.22, 0.82), -1)
    panel_build = HBoxContainer.new(); panel_build.rect_position = Vector2(220, 148); panel_build.visible = false; add_child(panel_build)
    _btn_b("🪵 Mur (10B)", KEY_1)
    _btn_b("🛖 Cabane (25B)", KEY_2)
    _btn_b("🗼 Tourelle (40B)", KEY_3)
    _btn_b("🔄 Pivoter", KEY_R)
    _btn_b("✅ POSER ICI", -2)
    btn_edit = Button.new(); btn_edit.text = "⚙️ Boutons"; btn_edit.rect_size = Vector2(115, 38); btn_edit.focus_mode = 0
    btn_edit.connect("pressed", self, "_toggle_edit"); add_child(btn_edit)
    btn_plus = Button.new(); btn_plus.text = "➕ Taille"; btn_plus.rect_size = Vector2(95, 38); btn_plus.visible = false; btn_plus.focus_mode = 0
    btn_plus.connect("pressed", self, "_changer_taille", Array([0.15])); add_child(btn_plus)
    btn_moins = Button.new(); btn_moins.text = "➖ Taille"; btn_moins.rect_size = Vector2(95, 38); btn_moins.visible = false; btn_moins.focus_mode = 0
    btn_moins.connect("pressed", self, "_changer_taille", Array([-0.15])); add_child(btn_moins)
    get_viewport().connect("size_changed", self, "_aligner_ecran")
    _aligner_ecran()
    _charger_config()

func _creer_btn(id : String, txt : String, sz : Vector2, col : Color, code : int):
    var b = Button.new(); b.text = txt; b.rect_size = sz; b.modulate = col; b.focus_mode = 0
    var a1 = Array(); a1.append(code); a1.append(b)
    b.connect("button_down", self, "_on_btn_down", a1)
    var a2 = Array(); a2.append(b)
    b.connect("button_up", self, "_on_btn_up", a2)
    add_child(b)
    var info := Dictionary(); info["id"] = id; info["node"] = b; info["base_sz"] = sz
    boutons.append(info)

func _aligner_ecran():
    var sz : Vector2 = get_viewport().get_visible_rect().size
    var w : float = max(sz.x, 800.0); var h : float = max(sz.y, 480.0)
    stick_centre = Vector2(120.0, h - 130.0)
    vis_fond.rect_position = stick_centre - Vector2(70, 70)
    vis_curseur.rect_position = stick_centre - Vector2(20, 20)
    btn_edit.rect_position = Vector2(w - 130.0, 12.0)
    btn_plus.rect_position = Vector2(w - 235.0, 12.0)
    btn_moins.rect_position = Vector2(w - 340.0, 12.0)
    var pos_map := Dictionary()
    pos_map["tir"] = Vector2(w - 140.0, h - 145.0)
    pos_map["act"] = Vector2(w - 260.0, h - 115.0)
    pos_map["veh"] = Vector2(w - 260.0, h - 215.0)
    pos_map["rec"] = Vector2(w - 130.0, h - 245.0)
    pos_map["pnj"] = Vector2(w - 130.0, h - 345.0)
    pos_map["arm"] = Vector2(w - 250.0, h - 315.0)
    pos_map["rel"] = Vector2(w - 370.0, h - 115.0)
    pos_map["feu"] = Vector2(w - 370.0, h - 215.0)
    pos_map["bom"] = Vector2(w - 370.0, h - 315.0)
    pos_map["geo"] = Vector2(w - 130.0, h - 440.0)
    pos_map["mis"] = Vector2(w - 250.0, h - 500.0)
    pos_map["rad"] = Vector2(w - 250.0, h - 410.0)
    pos_map["sav"] = Vector2(w - 370.0, h - 410.0)
    pos_map["bld"] = Vector2(w - 480.0, h - 115.0)
    for it in boutons:
        var b : Button = it["node"]
        b.rect_scale = Vector2(echelle_btns, echelle_btns)
        if pos_map.has(it["id"]): b.rect_position = pos_map[it["id"]]

func _toggle_edit():
    mode_edition = not mode_edition
    btn_plus.visible = mode_edition; btn_moins.visible = mode_edition
    btn_edit.text = "✅ Valider" if mode_edition else "⚙️ Boutons"
    if not mode_edition: _sauver_config()

func _changer_taille(delta_s : float):
    echelle_btns = clamp(echelle_btns + delta_s, 0.65, 1.65)
    for it in boutons: it["node"].rect_scale = Vector2(echelle_btns, echelle_btns)


func _btn_b(txt : String, code : int):
    var b := Button.new(); b.text = txt; b.rect_min_size = Vector2(128, 54); b.focus_mode = 0
    var a := Array(); a.append(code)
    b.connect("pressed", self, "_on_build_tap", a)
    panel_build.add_child(b)

func _on_build_tap(code : int):
    var m = get_tree().get_root().get_node_or_null("Main")
    if m == null or m.get("joueur") == null: return
    if code == -2:
        if m.get("constr") != null: m.constr.poser_devant_joueur_mobile()
    else:
        var ev := InputEventKey.new(); ev.pressed = true; ev.scancode = code
        Input.parse_input_event(ev)

func _on_btn_down(code : int, b : Button):
    if code == -1 and not mode_edition:
        panel_build.visible = not panel_build.visible; return
    if mode_edition:
        btn_drag = b; return
    var m = get_tree().get_root().get_node_or_null("Main")
    if code == KEY_SPACE and m != null and m.get("joueur") != null and m.get("pop") != null:
        var best_en = null; var d_min := 650.0
        for en in m.pop.ennemis:
            if is_instance_valid(en):
                var d : float = en.position.distance_to(m.joueur.position)
                if d < d_min: d_min = d; best_en = en
        if best_en != null: m.joueur.corps_visuel.look_at(best_en.position)
    var ev = InputEventKey.new(); ev.pressed = true; ev.scancode = code
    Input.parse_input_event(ev)

func _on_btn_up(_b : Button):
    btn_drag = null

func _sauver_config():
    var d := Dictionary(); d["scale"] = echelle_btns
    for it in boutons:
        var b : Button = it["node"]
        d[it["id"] + "_x"] = b.rect_position.x; d[it["id"] + "_y"] = b.rect_position.y
    var f = File.new()
    if f.open("user://config_tactile.json", File.WRITE) == OK:
        f.store_string(to_json(d)); f.close()

func _charger_config():
    var f = File.new()
    if f.open("user://config_tactile.json", File.READ) != OK: return
    var d = parse_json(f.get_as_text()); f.close()
    if typeof(d) != TYPE_DICTIONARY: return
    echelle_btns = float(d.get("scale", 1.0))
    for it in boutons:
        var b : Button = it["node"]; var id : String = it["id"]
        b.rect_scale = Vector2(echelle_btns, echelle_btns)
        if d.has(id + "_x") and d.has(id + "_y"):
            b.rect_position = Vector2(float(d[id + "_x"]), float(d[id + "_y"]))

func _input(event):
    if mode_edition:
        if (event is InputEventScreenDrag or event is InputEventMouseMotion) and btn_drag != null:
            btn_drag.rect_position += event.relative
        elif (event is InputEventScreenTouch or event is InputEventMouseButton) and not event.pressed:
            btn_drag = null
        return
    if event is InputEventScreenTouch or event is InputEventMouseButton:
        if event.pressed and event.position.x < 460.0 and event.position.y > 280.0:
            stick_actif = true; stick_centre = event.position
            vis_fond.rect_position = stick_centre - Vector2(70, 70); vis_curseur.rect_position = stick_centre - Vector2(20, 20)
        elif not event.pressed and stick_actif:
            stick_actif = false; dir_tactile = Vector2.ZERO
            var h : float = max(get_viewport().get_visible_rect().size.y, 480.0)
            stick_centre = Vector2(120.0, h - 130.0)
            vis_fond.rect_position = stick_centre - Vector2(70, 70); vis_curseur.rect_position = stick_centre - Vector2(20, 20)
    elif (event is InputEventScreenDrag or event is InputEventMouseMotion) and stick_actif:
        var dv = (event.position - stick_centre).clamped(65.0)
        dir_tactile = dv / 65.0
        vis_curseur.rect_position = stick_centre - Vector2(20, 20) + dv

func _process(_delta):
    var m = get_tree().get_root().get_node_or_null("Main")
    if m != null and m.get("joueur") != null: m.joueur.dir_mobile = dir_tactile
