extends Control

var tris_carte := Array()
var est_grande_carte := true
var zoom_m := 1.0
var dec_m := Vector2.ZERO
var drag_m := false

func charger_silhouette():
	tris_carte.clear()
	var f = File.new()
	if f.open("res://nc_carte_rapide.json", File.READ) == OK:
		var j = JSON.parse(f.get_as_text()); f.close()
		if j.error == OK and typeof(j.result) == TYPE_DICTIONARY:
			for t in j.result.get("tris_map", Array()):
				var a := Array(t)
				if a.size() >= 6:
					var x0 : float = float(a.pop_front())
					var y0 : float = float(a.pop_front())
					var x1 : float = float(a.pop_front())
					var y1 : float = float(a.pop_front())
					var x2 : float = float(a.pop_front())
					var y2 : float = float(a.pop_front())
					var p0 := Vector2(x0, y0)
					var p1 := Vector2(x1, y1)
					var p2 := Vector2(x2, y2)
					if abs((p1 - p0).cross(p2 - p0)) > 0.4:
						var item := Array(); item.append(p0); item.append(p1); item.append(p2)
						tris_carte.append(item)

func _j2c(p : Vector2) -> Vector2:
	var lon : float = 166.4410 + p.x / (1650000.0 * cos(deg2rad(-22.3015)))
	var lat : float = -22.3015 - p.y / 1650000.0
	return Vector2(35.0 + (lon - 163.4) * 122.0, 22.0 + (lat + 19.3) * (-112.0))

func _c2j(m : Vector2) -> Vector2:
	var lon : float = 163.4 + (m.x - 35.0) / 122.0
	var lat : float = -19.3 + (m.y - 22.0) / (-112.0)
	return Vector2((lon - 166.4410) * 1650000.0 * cos(deg2rad(-22.3015)), -(lat + 22.3015) * 1650000.0)

func _ecran_vers_base(pos_e : Vector2) -> Vector2:
	var ctr := Vector2(350.0, 220.0)
	return (pos_e - ctr - dec_m) / zoom_m + ctr

func _base_vers_ecran(pos_b : Vector2) -> Vector2:
	var ctr := Vector2(350.0, 220.0)
	return (pos_b - ctr) * zoom_m + ctr + dec_m

func zoomer_carte(facteur : float):
	zoom_m = clamp(zoom_m * facteur, 0.75, 8.0)
	update()

func _gui_input(event):
	if not est_grande_carte: return
	if event is InputEventMouseButton:
		if event.button_index == BUTTON_WHEEL_UP and event.pressed:
			zoomer_carte(1.25); get_tree().set_input_as_handled()
		elif event.button_index == BUTTON_WHEEL_DOWN and event.pressed:
			zoomer_carte(0.80); get_tree().set_input_as_handled()
		elif event.button_index == BUTTON_RIGHT:
			drag_m = event.pressed; get_tree().set_input_as_handled()
		elif event.button_index == BUTTON_LEFT and event.pressed:
			if event.position.y > 388.0: return
			var main = get_tree().get_root().get_node_or_null("Main")
			if main != null and main.get("joueur") != null:
				var cible := _c2j(_ecran_vers_base(event.position))
				var nom_cible := "secteur inconnu"; var best_d := 1e18; var best_c = null
				if main.get("geo") != null and main.geo.communes.size() > 0:
					for cm in main.geo.communes:
						var d : float = cm["pos"].distance_to(cible)
						if d < best_d: best_d = d; best_c = cm
					if best_c != null:
						nom_cible = str(best_c["nom"])
				main.joueur.position = best_c["pos"] if (best_c != null and best_d < 25000.0) else cible
				get_parent().visible = false
				main.hud.flash_msg("🚁 Déploiement sur secteur " + nom_cible + " !")
				get_tree().set_input_as_handled()
	elif event is InputEventMouseMotion and drag_m:
		dec_m += event.relative; update()

func _draw():
	var main = get_tree().get_root().get_node_or_null("Main")
	var tri := PoolVector2Array(); tri.resize(3)
	var c_ile := PoolColorArray(); c_ile.append(Color(0.24, 0.68, 0.34)); c_ile.append(Color(0.24, 0.68, 0.34)); c_ile.append(Color(0.24, 0.68, 0.34))
	if est_grande_carte:
		for t in tris_carte:
			var a := Array(t)
			if a.size() < 6: continue
			var p0 : Vector2 = _base_vers_ecran(Vector2(a.pop_front(), a.pop_front()))
			var p1 : Vector2 = _base_vers_ecran(Vector2(a.pop_front(), a.pop_front()))
			var p2 : Vector2 = _base_vers_ecran(Vector2(a.pop_front(), a.pop_front()))
			tri.set(0, p0); tri.set(1, p1); tri.set(2, p2)
			draw_primitive(tri, c_ile, PoolVector2Array())
		if main != null and main.get("geo") != null:
			for cm in main.geo.communes:
				var pc := _base_vers_ecran(_j2c(cm["pos"]))
				var col_c := Color(0.18, 0.90, 0.42) if cm["inf"] >= 85.0 else (Color(0.95, 0.82, 0.18) if cm["inf"] >= 50.0 else Color(0.88, 0.92, 0.96, 0.85))
				draw_circle(pc, 4.5, col_c)
		if main != null and main.get("joueur") != null:
			var pj := _base_vers_ecran(_j2c(main.joueur.position))
			draw_circle(pj, 7.0, Color(1.0, 0.15, 0.15)); draw_circle(pj, 3.0, Color.white)
			if main.get("monde") != null:
				draw_circle(_base_vers_ecran(_j2c(main.monde.mission_cible)), 6.0, Color(1.0, 0.88, 0.12))
	elif main != null and main.get("joueur") != null:
		var pj_c := _j2c(main.joueur.position)
		var ctr := Vector2(82.5, 82.5); var sc := 3.6
		for t in tris_carte:
			var a := Array(t)
			if a.size() < 6: continue
			var q0 : Vector2 = ctr + (Vector2(a.pop_front(), a.pop_front()) - pj_c) * sc
			var q1 : Vector2 = ctr + (Vector2(a.pop_front(), a.pop_front()) - pj_c) * sc
			var q2 : Vector2 = ctr + (Vector2(a.pop_front(), a.pop_front()) - pj_c) * sc
			if q0.x > -90.0 and q0.x < 255.0 and q0.y > -90.0 and q0.y < 255.0:
				tri.set(0, q0); tri.set(1, q1); tri.set(2, q2)
				draw_primitive(tri, c_ile, PoolVector2Array())
		if main.get("monde") != null:
			var dir_m : Vector2 = (main.monde.mission_cible - main.joueur.position).normalized()
			var pm_r : Vector2 = ctr + dir_m * min((main.monde.mission_cible - main.joueur.position).length() * 0.035, 72.0)
			draw_circle(pm_r, 4.5, Color(1.0, 0.88, 0.12))
		var rot_j : float = main.joueur.corps_visuel.rotation
		var nez := ctr + Vector2.RIGHT.rotated(rot_j) * 9.0
		draw_line(ctr, nez, Color(1.0, 0.25, 0.25), 3.0)
		draw_circle(ctr, 4.0, Color.white)
