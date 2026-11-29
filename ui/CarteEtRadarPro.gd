extends Control

var tris_carte := Array()
var est_grande_carte := true

func charger_silhouette():
    tris_carte.clear()
    var f = File.new()
    if f.open("res://nc_carte_rapide.json", File.READ) == OK:
        var j = JSON.parse(f.get_as_text()); f.close()
        if j.error == OK and typeof(j.result) == TYPE_DICTIONARY:
            for t in j.result.get("tris_map", Array()):
                var a := Array(t)
                if a.size() >= 6:
                    var p0 := Vector2(float(a[0]), float(a[1]))
                    var p1 := Vector2(float(a[2]), float(a[3]))
                    var p2 := Vector2(float(a[4]), float(a[5]))
                    if abs((p1 - p0).cross(p2 - p0)) > 0.4:
                        var item := Array(); item.append(p0); item.append(p1); item.append(p2)
                        tris_carte.append(item)

func _j2c(p : Vector2) -> Vector2:
    var lon : float = 166.4410 + p.x / (1650000.0 * cos(deg2rad(-22.3015)))
    var lat : float = -22.3015 - p.y / 1650000.0
    return Vector2(40.0 + (lon - 163.5) * 130.0, 25.0 + (lat + 19.6) * (-122.0))

func _c2j(m : Vector2) -> Vector2:
    var lon : float = 163.5 + (m.x - 40.0) / 130.0
    var lat : float = -19.6 + (m.y - 25.0) / (-122.0)
    return Vector2((lon - 166.4410) * 1650000.0 * cos(deg2rad(-22.3015)), -(lat + 22.3015) * 1650000.0)

func _gui_input(event):
    if est_grande_carte and event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
        var main = get_tree().get_root().get_node_or_null("Main")
        if main != null and main.get("joueur") != null:
            main.joueur.position = _c2j(event.position)
            get_parent().visible = false
            main.hud.flash_msg("🚁 Déploiement par clic sur la Grande Carte NC !")

func _draw():
    var main = get_tree().get_root().get_node_or_null("Main")
    var tri := PoolVector2Array(); tri.resize(3)
    var c_ile := PoolColorArray(); c_ile.append(Color(0.24, 0.68, 0.34)); c_ile.append(Color(0.24, 0.68, 0.34)); c_ile.append(Color(0.24, 0.68, 0.34))
    if est_grande_carte:
        for t in tris_carte:
            var a := Array(t)
            tri.set(0, a[0]); tri.set(1, a[1]); tri.set(2, a[2])
            draw_primitive(tri, c_ile, PoolVector2Array())
        if main != null and main.get("geo") != null:
            for cm in main.geo.communes:
                var pc := _j2c(cm["pos"])
                var col_c := Color(0.18, 0.90, 0.42) if cm["inf"] >= 85.0 else (Color(0.95, 0.82, 0.18) if cm["inf"] >= 50.0 else Color(0.85, 0.88, 0.92, 0.8))
                draw_circle(pc, 4.0, col_c)
        if main != null and main.get("joueur") != null:
            var pj := _j2c(main.joueur.position)
            draw_circle(pj, 6.5, Color(1.0, 0.15, 0.15)); draw_circle(pj, 3.0, Color.white)
            if main.get("monde") != null:
                draw_circle(_j2c(main.monde.mission_cible), 5.5, Color(1.0, 0.88, 0.12))
                var sc = main.monde.get("sec_cible")
                if sc != null and sc != Vector2.ZERO:
                    draw_circle(_j2c(sc), 5.0, Color(0.20, 0.78, 1.0))
    elif main != null and main.get("joueur") != null:
        var pj_c := _j2c(main.joueur.position)
        var ctr := Vector2(82.5, 82.5); var sc := 3.2
        for t in tris_carte:
            var a := Array(t)
            var p0 : Vector2 = ctr + (a[0] - pj_c) * sc
            if p0.x > -80.0 and p0.x < 245.0 and p0.y > -80.0 and p0.y < 245.0:
                tri.set(0, p0); tri.set(1, ctr + (a[1] - pj_c) * sc); tri.set(2, ctr + (a[2] - pj_c) * sc)
                draw_primitive(tri, c_ile, PoolVector2Array())
        draw_circle(ctr, 4.0, Color(1.0, 0.2, 0.2)); draw_circle(ctr, 2.0, Color.white)
