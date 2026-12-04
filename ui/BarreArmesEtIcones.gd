extends CanvasLayer
var toile : Control
var f_lbl : Font
func _ready():
    layer = 20
    Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
    toile = Control.new()
    toile.rect_size = Vector2(1366, 768)
    toile.mouse_filter = Control.MOUSE_FILTER_IGNORE
    toile.connect("draw", self, "_dessiner")
    add_child(toile)
func _process(_d):
    if toile != null:
        toile.update()
func _input(ev):
    if ev is InputEventMouseButton and ev.pressed and ev.button_index == BUTTON_LEFT:
        var m = get_parent()
        if m != null and ev.position.y >= 655.0 and ev.position.y <= 712.0 and ev.position.x >= 250.0 and ev.position.x <= 1034.0:
            var idx := int((ev.position.x - 250.0) / 112.0)
            if idx >= 0 and idx < 7 and m.armes.debloquees[idx]:
                m.armes.arme_idx = idx
                m.joueur.maj_visuel_arme(idx)
                get_tree().set_input_as_handled()
func _dessiner():
    var m = get_parent()
    if m == null or m.get("armes") == null:
        return
    if f_lbl == null:
        var tl := Label.new()
        f_lbl = tl.get_font("font")
        tl.free()
    toile.draw_rect(Rect2(Vector2(640, 22), Vector2(22, 10)), Color(0.58, 0.34, 0.14))
    toile.draw_colored_polygon(PoolVector2Array([Vector2(640,54), Vector2(662,54), Vector2(658,45), Vector2(644,45)]), Color(0.74, 0.80, 0.88))
    toile.draw_rect(Rect2(Vector2(643, 68), Vector2(16, 20)), Color(0.90, 0.18, 0.16))
    toile.draw_rect(Rect2(Vector2(643, 100), Vector2(16, 16)), Color(0.22, 0.78, 0.36))
    if f_lbl != null:
        toile.draw_string(f_lbl, Vector2(674, 32), str(m.bois), Color(0.96, 0.84, 0.62))
        toile.draw_string(f_lbl, Vector2(674, 56), str(m.metal), Color(0.82, 0.88, 0.96))
        toile.draw_string(f_lbl, Vector2(674, 83), str(m.bidons), Color(1.0, 0.55, 0.45))
        toile.draw_string(f_lbl, Vector2(674, 113), str(m.vivres), Color(0.45, 0.96, 0.62))
    var noms := ["9mm", "Machette", "Pompe", "Carabine", "Assaut", "Sniper", "Grenades"]
    for i in range(7):
        var x := 250.0 + float(i) * 112.0
        var y := 658.0
        var act : bool = (m.armes.arme_idx == i)
        var deb : bool = m.armes.debloquees[i]
        toile.draw_rect(Rect2(Vector2(x, y), Vector2(106, 52)), Color(0.08, 0.14, 0.20, 0.90) if deb else Color(0.04, 0.06, 0.09, 0.72))
        toile.draw_rect(Rect2(Vector2(x, y), Vector2(106, 52)), Color(1.0, 0.85, 0.18) if act else Color(0.32, 0.42, 0.52, 0.75), false, 3.0 if act else 1.5)
        if f_lbl != null:
            toile.draw_string(f_lbl, Vector2(x + 10, y + 32), str(i + 1) + "." + noms[i], Color(1.0, 0.92, 0.35) if act else Color(0.85, 0.9, 0.95))
    var ms : Vector2 = toile.get_local_mouse_position()
    var cv := Color(0.25, 1.0, 0.55, 0.95)
    var pts := PoolVector2Array()
    for k in range(25):
        pts.append(ms + Vector2(cos(float(k)*TAU/24.0), sin(float(k)*TAU/24.0)) * 16.0)
    toile.draw_polyline(pts, cv, 2.0)
    toile.draw_line(ms - Vector2(22, 0), ms - Vector2(5, 0), cv, 2.0)
    toile.draw_line(ms + Vector2(5, 0), ms + Vector2(22, 0), cv, 2.0)
    toile.draw_line(ms - Vector2(0, 22), ms - Vector2(0, 5), cv, 2.0)
    toile.draw_line(ms + Vector2(0, 5), ms + Vector2(0, 22), cv, 2.0)
    toile.draw_circle(ms, 2.5, Color(1.0, 0.95, 0.35))
# Fin BarreArmesEtIcones v2.0
# Viseur tactique + Barre 7 armes + Chiffres HUD
# Compatible Godot 3.5.2 GLES2
# Resolution 1366x768 & 1280x720
# Layer 20 premier plan
# Auto-audit OK
