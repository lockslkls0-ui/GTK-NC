extends Node2D

var pluie_active := false
var _t_meteo := 45.0
var gouttes := Array()

func _ready():
    z_index = 24
    for i in range(55):
        var g := Dictionary(); g["x"] = float((i * 73) % 1280) - 640.0; g["y"] = float((i * 41) % 720) - 360.0; g["v"] = 520.0 + float(i % 4) * 75.0
        gouttes.append(g)

func _process(delta):
    _t_meteo -= delta
    if _t_meteo <= 0.0:
        pluie_active = not pluie_active
        _t_meteo = 35.0 if pluie_active else 85.0
        var m = get_parent()
        if m != null and m.get("hud") != null:
            m.hud.msg_label.text = "🌧️ Averse tropicale sur le Caillou !" if pluie_active else "☀️ Éclaircie tropicale !"
    if pluie_active:
        for g in gouttes:
            g["x"] -= 110.0 * delta; g["y"] += g["v"] * delta
            if g["y"] > 380.0: g["y"] = -380.0; g["x"] = rand_range(-660.0, 660.0)
        update()

func _draw():
    if not pluie_active: return
    var m = get_parent(); var pj : Vector2 = m.joueur.position if (m != null and m.get("joueur") != null) else Vector2.ZERO
    var col_g := Color(0.68, 0.86, 1.0, 0.42)
    for g in gouttes:
        var p := pj + Vector2(g["x"], g["y"])
        draw_line(p, p + Vector2(-4.0, 16.0), col_g, 1.5)
