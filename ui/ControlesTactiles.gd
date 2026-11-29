extends CanvasLayer

var stick_actif := false
var stick_centre := Vector2(130, 560)
var dir_tactile := Vector2.ZERO
var vis_fond : ColorRect
var vis_curseur : ColorRect

func _ready():
    layer = 25
    if OS.get_name() != "Android" and OS.get_name() != "iOS":
        visible = false; set_process(false); return
    visible = true
    vis_fond = ColorRect.new(); vis_fond.color = Color(1, 1, 1, 0.14); vis_fond.rect_position = Vector2(60, 490); vis_fond.rect_size = Vector2(140, 140); vis_fond.mouse_filter = 2; add_child(vis_fond)
    vis_curseur = ColorRect.new(); vis_curseur.color = Color(0.25, 0.92, 0.45, 0.75); vis_curseur.rect_position = Vector2(110, 540); vis_curseur.rect_size = Vector2(40, 40); vis_curseur.mouse_filter = 2; add_child(vis_curseur)
    _btn("🔫 TIRER", Vector2(1135, 555), Vector2(125, 125), Color(0.92, 0.22, 0.22, 0.78), KEY_SPACE)
    _btn("✋ Action", Vector2(1015, 585), Vector2(105, 85), Color(0.18, 0.58, 0.92, 0.75), KEY_E)
    _btn("🚙 Véhicule", Vector2(1015, 485), Vector2(105, 85), Color(0.95, 0.62, 0.14, 0.75), KEY_F)
    _btn("🤝 Recruter", Vector2(1145, 455), Vector2(115, 85), Color(0.18, 0.78, 0.36, 0.75), KEY_G)
    _btn("🗣️ Parler", Vector2(1145, 355), Vector2(115, 85), Color(0.88, 0.74, 0.16, 0.75), KEY_Y)
    _btn("🔀 Arme", Vector2(1025, 385), Vector2(105, 85), Color(0.45, 0.48, 0.56, 0.75), KEY_TAB)
    _btn("🔄 Recharger", Vector2(905, 585), Vector2(98, 85), Color(0.32, 0.62, 0.52, 0.75), KEY_R)
    _btn("🔥 Feu [B]", Vector2(905, 485), Vector2(98, 85), Color(0.92, 0.45, 0.12, 0.75), KEY_B)
    _btn("💣 Bombe", Vector2(905, 385), Vector2(98, 85), Color(0.75, 0.22, 0.22, 0.75), KEY_X)
    _btn("🏴 Réseau", Vector2(1145, 255), Vector2(115, 78), Color(0.92, 0.76, 0.18, 0.75), KEY_N)
    _btn("📱 Radio", Vector2(1025, 285), Vector2(105, 78), Color(0.16, 0.75, 0.94, 0.75), KEY_P)
    _btn("💾 Sauver", Vector2(905, 285), Vector2(98, 78), Color(0.28, 0.52, 0.78, 0.75), KEY_F5)

func _btn(txt : String, pos : Vector2, sz : Vector2, col : Color, code : int):
    var b = Button.new(); b.text = txt; b.rect_position = pos; b.rect_size = sz; b.modulate = col; b.focus_mode = 0
    var args = Array(); args.append(code)
    b.connect("button_down", self, "_tap", args)
    add_child(b)

func _tap(code : int):
    var m = get_tree().get_root().get_node_or_null("Main")
    if code == KEY_SPACE and m != null and m.get("joueur") != null and m.get("pop") != null:
        var best_en = null; var d_min := 650.0
        for en in m.pop.ennemis:
            if is_instance_valid(en):
                var d : float = en.position.distance_to(m.joueur.position)
                if d < d_min: d_min = d; best_en = en
        if best_en != null:
            m.joueur.corps_visuel.look_at(best_en.position)
    var ev = InputEventKey.new(); ev.pressed = true; ev.scancode = code
    Input.parse_input_event(ev)

func _input(event):
    if event is InputEventScreenTouch or event is InputEventMouseButton:
        if event.pressed and event.position.x < 460.0 and event.position.y > 280.0:
            stick_actif = true; stick_centre = event.position
            vis_fond.rect_position = stick_centre - Vector2(70, 70)
            vis_curseur.rect_position = stick_centre - Vector2(20, 20)
        elif not event.pressed and stick_actif:
            stick_actif = false; dir_tactile = Vector2.ZERO
            vis_fond.rect_position = Vector2(60, 490); vis_curseur.rect_position = Vector2(110, 540)
    elif (event is InputEventScreenDrag or event is InputEventMouseMotion) and stick_actif:
        var dv = (event.position - stick_centre).clamped(65.0)
        dir_tactile = dv / 65.0
        vis_curseur.rect_position = stick_centre - Vector2(20, 20) + dv

func _process(_delta):
    var m = get_tree().get_root().get_node_or_null("Main")
    if m != null and m.get("joueur") != null:
        m.joueur.dir_mobile = dir_tactile
