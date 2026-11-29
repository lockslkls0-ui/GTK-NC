extends Node2D

var zones_vues := {}
var _t_br := 0.0
const PAS := 2800.0

func _ready():
    z_index = 18

func _reveler(pos : Vector2):
    var gx := int(floor(pos.x / PAS))
    var gy := int(floor(pos.y / PAS))
    for dx in range(-2, 3):
        for dy in range(-2, 3):
            if dx * dx + dy * dy <= 5:
                zones_vues[str(gx + dx) + "_" + str(gy + dy)] = true

func _process(delta):
    _t_br += delta
    if _t_br < 0.30: return
    _t_br = 0.0
    var m = get_parent()
    if m != null and m.get("joueur") != null:
        _reveler(m.joueur.position)
        update()

func _draw():
    var m = get_parent()
    if m == null or m.get("joueur") == null: return
    var jp : Vector2 = m.joueur.position
    var z_act : float = m.joueur.cam.zoom.x if m.joueur.cam != null else 1.0
    var r_cases : int = int(clamp(ceil((1600.0 * z_act) / PAS) + 1, 4, 24))
    var gx := int(floor(jp.x / PAS))
    var gy := int(floor(jp.y / PAS))
    var col_brume := Color(0.03, 0.08, 0.13, 0.92)
    for dx in range(-r_cases, r_cases + 1):
        for dy in range(-r_cases, r_cases + 1):
            var cx := gx + dx
            var cy := gy + dy
            if not zones_vues.has(str(cx) + "_" + str(cy)):
                draw_rect(Rect2(float(cx) * PAS, float(cy) * PAS, PAS, PAS), col_brume)
    var x0 := float(gx - r_cases) * PAS
    var x1 := float(gx + r_cases + 1) * PAS
    var y0 := float(gy - r_cases) * PAS
    var y1 := float(gy + r_cases + 1) * PAS
    var max_m := 4500000.0
    draw_rect(Rect2(-max_m, -max_m, max_m * 2.0, y0 + max_m), col_brume)
    draw_rect(Rect2(-max_m, y1, max_m * 2.0, max_m - y1), col_brume)
    draw_rect(Rect2(-max_m, y0, x0 + max_m, y1 - y0), col_brume)
    draw_rect(Rect2(x1, y0, max_m - x1, y1 - y0), col_brume)
