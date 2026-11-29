extends Node2D

var pluie_active := false
var _t_meteo := 55.0
var _cd_cycle := 0.0
var heure_jeu := 7.5
var gouttes := Array()
var oiseaux := Array()
var etoiles := Array()

func _ready():
    z_index = 24
    for i in range(48):
        var g := Dictionary(); g["x"] = float((i * 73) % 1280) - 640.0; g["y"] = float((i * 41) % 720) - 360.0; g["v"] = 520.0 + float(i % 4) * 75.0
        gouttes.append(g)
    for k in range(6):
        var o := Dictionary(); o["x"] = float(k * 260) - 600.0; o["y"] = float((k * 190) % 500) - 250.0; o["vx"] = 48.0 + float(k % 3) * 14.0; o["vy"] = -16.0 + float(k % 2) * 32.0
        oiseaux.append(o)
    for e in range(28):
        var st := Dictionary(); st["x"] = float((e * 137) % 1240) - 620.0; st["y"] = float((e * 89) % 680) - 340.0; st["ph"] = float(e) * 0.7
        etoiles.append(st)

func _couleur_soleil(h : float) -> Color:
    if h >= 5.5 and h < 7.5:
        var t := (h - 5.5) / 2.0
        return Color(0.22, 0.24, 0.36).linear_interpolate(Color(1.0, 0.86, 0.74), t)
    elif h >= 7.5 and h < 16.5:
        return Color(1.0, 1.0, 0.98)
    elif h >= 16.5 and h < 19.0:
        var t2 := (h - 16.5) / 2.5
        if t2 < 0.5:
            return Color(1.0, 1.0, 0.98).linear_interpolate(Color(1.0, 0.72, 0.48), t2 * 2.0)
        return Color(1.0, 0.72, 0.48).linear_interpolate(Color(0.18, 0.22, 0.34), (t2 - 0.5) * 2.0)
    return Color(0.18, 0.22, 0.34)

func _process(delta):
    var m = get_parent()
    if m == null: return
    heure_jeu += delta * 0.08
    if heure_jeu >= 24.0: heure_jeu -= 24.0
    _cd_cycle += delta
    if _cd_cycle >= 0.25:
        _cd_cycle = 0.0
        var col_s := _couleur_soleil(heure_jeu)
        if pluie_active: col_s = col_s.darkened(0.18)
        m.est_nuit = (heure_jeu < 6.0 or heure_jeu >= 18.5)
        if m.get("lumieres") != null and m.lumieres.get("modulate_nuit") != null:
            m.lumieres.modulate_nuit.color = col_s
    _t_meteo -= delta
    if _t_meteo <= 0.0:
        pluie_active = not pluie_active
        _t_meteo = 32.0 if pluie_active else 90.0
        if m.get("hud") != null:
            m.hud.msg_label.text = "🌧️ Averse tropicale sur le Caillou !" if pluie_active else "☀️ Éclaircie tropicale !"
    if pluie_active:
        for g in gouttes:
            g["x"] -= 110.0 * delta; g["y"] += g["v"] * delta
            if g["y"] > 380.0: g["y"] = -380.0; g["x"] = rand_range(-660.0, 660.0)
    for o in oiseaux:
        o["x"] += o["vx"] * delta; o["y"] += o["vy"] * delta
        if o["x"] > 850.0: o["x"] = -850.0
        if o["y"] > 520.0: o["y"] = -520.0
    if pluie_active or _cd_cycle == 0.0: update()

func _draw():
    var m = get_parent()
    if m == null or m.get("joueur") == null: return
    var pj : Vector2 = m.joueur.position
    var ang_sol : float = ((heure_jeu - 6.0) / 12.0) * PI
    var ombre_vec := Vector2(-cos(ang_sol) * 24.0, 12.0)
    if heure_jeu >= 5.5 and heure_jeu <= 19.0:
        var col_omb := Color(0.03, 0.05, 0.04, 0.28)
        draw_circle(pj + ombre_vec, 15.0, col_omb)
        if m.get("pop") != null:
            for al in m.pop.allies:
                if is_instance_valid(al) and al.visible and al.position.distance_squared_to(pj) < 1440000.0:
                    draw_circle(al.position + ombre_vec, 13.0, col_omb)
            for en in m.pop.ennemis:
                if is_instance_valid(en) and en.position.distance_squared_to(pj) < 1440000.0:
                    draw_circle(en.position + ombre_vec, 13.0, col_omb)
    if heure_jeu < 6.0 or heure_jeu >= 18.8:
        var c_st := Color(0.95, 0.98, 1.0, 0.35)
        for st in etoiles:
            var ps := pj + Vector2(st["x"], st["y"])
            draw_circle(ps, 1.6, c_st)
    var bat_aile := sin(heure_jeu * 95.0) * 6.0
    for o in oiseaux:
        var po := pj + Vector2(o["x"], o["y"])
        draw_circle(po + ombre_vec * 2.2, 7.0, Color(0.02, 0.04, 0.03, 0.16))
        draw_line(po + Vector2(-9, bat_aile), po, Color(0.96, 0.96, 0.98, 0.85), 2.0)
        draw_line(po, po + Vector2(9, bat_aile), Color(0.96, 0.96, 0.98, 0.85), 2.0)
    if pluie_active:
        var col_g := Color(0.68, 0.86, 1.0, 0.42)
        for g in gouttes:
            var p := pj + Vector2(g["x"], g["y"])
            draw_line(p, p + Vector2(-4.0, 16.0), col_g, 1.5)
