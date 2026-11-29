extends CanvasLayer

var stick_actif := false
var stick_centre := Vector2(145, 550)
var dir_tactile := Vector2.ZERO
var vis_curseur : ColorRect

func _ready():
    layer = 25
    if OS.get_name() != "Android" and OS.get_name() != "iOS":
        visible = false; set_process(false); return
    visible = true
    var fond = ColorRect.new(); fond.color = Color(1, 1, 1, 0.18); fond.rect_position = Vector2(75, 480); fond.rect_size = Vector2(140, 140); fond.mouse_filter = 2; add_child(fond)
    vis_curseur = ColorRect.new(); vis_curseur.color = Color(0.2, 0.9, 0.4, 0.85); vis_curseur.rect_position = Vector2(125, 530); vis_curseur.rect_size = Vector2(40, 40); vis_curseur.mouse_filter = 2; add_child(vis_curseur)
    _btn("🔥 TIR", Vector2(1110, 490), Vector2(125, 125), Color(0.9, 0.25, 0.2, 0.85), KEY_SPACE)
    _btn("✋ E", Vector2(980, 520), Vector2(105, 95), Color(0.2, 0.6, 0.9, 0.85), KEY_E)
    _btn("🚗 F", Vector2(980, 405), Vector2(105, 95), Color(0.9, 0.6, 0.15, 0.85), KEY_F)
    _btn("🤝 G", Vector2(1110, 375), Vector2(125, 95), Color(0.2, 0.75, 0.35, 0.85), KEY_G)
    _btn("💬 Y", Vector2(855, 520), Vector2(105, 95), Color(0.85, 0.72, 0.15, 0.85), KEY_Y)
    _btn("🔫 TAB", Vector2(855, 405), Vector2(105, 95), Color(0.5, 0.52, 0.6, 0.85), KEY_TAB)

func _btn(txt : String, pos : Vector2, sz : Vector2, col : Color, code : int):
    var b = Button.new(); b.text = txt; b.rect_position = pos; b.rect_size = sz; b.modulate = col; b.focus_mode = 0
    var args = Array(); args.append(code)
    b.connect("button_down", self, "_tap", args)
    add_child(b)

func _tap(code : int):
    var ev = InputEventKey.new(); ev.pressed = true; ev.scancode = code
    Input.parse_input_event(ev)

func _input(event):
    if event is InputEventScreenTouch or event is InputEventMouseButton:
        if event.pressed and event.position.x < 420.0 and event.position.y > 320.0:
            stick_actif = true; stick_centre = event.position
        elif not event.pressed:
            stick_actif = false; dir_tactile = Vector2.ZERO; vis_curseur.rect_position = Vector2(125, 530)
    elif (event is InputEventScreenDrag or event is InputEventMouseMotion) and stick_actif:
        var dv = (event.position - stick_centre).clamped(65.0)
        dir_tactile = dv / 65.0
        vis_curseur.rect_position = Vector2(125, 530) + dv

func _process(_delta):
    var m = get_tree().get_root().get_node_or_null("Main")
    if m != null and m.get("joueur") != null and dir_tactile.length() > 0.12:
        m.joueur.move_and_slide(dir_tactile * 360.0)
        m.joueur.rotation = dir_tactile.angle()
