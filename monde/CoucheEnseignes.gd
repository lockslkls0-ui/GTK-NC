extends Node2D

var tous_pois := Array()
var police : Font
var _t_ens := 0.0

func charger(f_font : Font):
    z_index = 25
    police = f_font
    tous_pois.clear()
    var f1 = File.new()
    if f1.open("res://pois_nc.json", File.READ) == OK:
        var j1 = JSON.parse(f1.get_as_text()); f1.close()
        if j1.error == OK and typeof(j1.result) == TYPE_DICTIONARY:
            for p in j1.result.get("pois", Array()):
                var item := Array()
                item.append(Vector2(float(p["x"]), float(p["y"]))); item.append(str(p["cat"]).to_lower()); item.append(str(p["nom"]))
                tous_pois.append(item)
    update()

func _process(d):
    _t_ens += d
    if _t_ens >= 0.45:
        _t_ens = 0.0; update()

func _draw():
    var m = get_tree().get_root().get_node_or_null("Main")
    var j = m.joueur if (m != null and m.get("joueur") != null) else null
    var centre : Vector2 = j.position if j != null else Vector2.ZERO
    var z_act : float = j.cam.zoom.x if (j != null and j.cam != null) else 1.0
    var rayon_vue : float = max(35000.0, 2600.0 * z_act)
    var s_ico : float = clamp(z_act * 8.5, 18.0, 76.0)
    for po in tous_pois:
        var a := Array(po)
        if a.size() < 3: continue
        var pp : Vector2 = a.pop_front()
        if pp.distance_to(centre) < rayon_vue * 1.4:
            var cat : String = a.pop_front(); var nom_e : String = a.pop_front()
            if police != null and pp.distance_to(centre) < 520.0:
                draw_string(police, pp + Vector2(-48, -s_ico - 8.0), "[E] " + nom_e, Color(1.0, 0.96, 0.55))
            draw_circle(pp + Vector2(3, 4), s_ico * 1.05, Color(0.03, 0.04, 0.06, 0.55))
            if "hopit" in cat or "pharma" in cat or "med" in cat or "disp" in cat:
                draw_circle(pp, s_ico, Color(0.88, 0.14, 0.16)); draw_circle(pp, s_ico * 0.84, Color(0.98, 0.98, 0.99))
                draw_rect(Rect2(pp - Vector2(s_ico * 0.52, s_ico * 0.18), Vector2(s_ico * 1.04, s_ico * 0.36)), Color(0.88, 0.12, 0.14))
                draw_rect(Rect2(pp - Vector2(s_ico * 0.18, s_ico * 0.52), Vector2(s_ico * 0.36, s_ico * 1.04)), Color(0.88, 0.12, 0.14))
            elif "polic" in cat or "gend" in cat:
                draw_circle(pp, s_ico, Color(0.95, 0.96, 1.0)); draw_circle(pp, s_ico * 0.84, Color(0.10, 0.32, 0.78))
                draw_rect(Rect2(pp - Vector2(s_ico * 0.36, s_ico * 0.36), Vector2(s_ico * 0.72, s_ico * 0.72)), Color(0.98, 0.82, 0.18))
            elif "stat" in cat or "fuel" in cat or "ess" in cat:
                draw_circle(pp, s_ico, Color(0.98, 0.95, 0.90)); draw_circle(pp, s_ico * 0.84, Color(0.94, 0.34, 0.10))
                draw_rect(Rect2(pp - Vector2(s_ico * 0.34, s_ico * 0.46), Vector2(s_ico * 0.62, s_ico * 0.92)), Color(0.98, 0.96, 0.92))
            else:
                draw_circle(pp, s_ico, Color(0.98, 0.96, 0.90)); draw_circle(pp, s_ico * 0.84, Color(0.92, 0.64, 0.12))
                draw_rect(Rect2(pp - Vector2(s_ico * 0.48, s_ico * 0.36), Vector2(s_ico * 0.96, s_ico * 0.28)), Color(0.86, 0.20, 0.18))
