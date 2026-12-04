extends Node2D

static func _couleur_sol_nc(cx : float, cy : float, cd : int) -> Color:
	var lat0 := -22.3015; var lon0 := 166.4410; var ech := 1650000.0
	var lat := lat0 - cy / ech; var lon := lon0 + cx / (ech * cos(deg2rad(lat0)))
	var massifs := [Vector3(-22.24,166.92,0.16), Vector3(-22.15,166.65,0.13), Vector3(-21.00,164.75,0.09), Vector3(-20.47,164.22,0.08), Vector3(-21.62,166.18,0.11), Vector3(-21.38,165.82,0.10), Vector3(-21.25,165.62,0.09), Vector3(-20.85,165.25,0.09)]
	for m in massifs:
		var d := Vector2(lat - m.x, lon - m.y).length()
		if d < m.z: return Color(0.24, 0.42, 0.20).linear_interpolate(Color(0.68, 0.24, 0.13), clamp(1.0 - d / m.z, 0.25, 1.0) * 0.92)
	var dv := Vector2((lat + 20.9385) * 1.1, lon - 164.6565).length()
	if dv < 0.032: return Color(0.76, 0.68, 0.44) if dv < 0.008 else Color(0.09, 0.34, 0.16)
	if (lon - 164.0) > (lat + 22.3) * (-1.45): return Color(0.13, 0.36, 0.17) if cd <= 1 else Color(0.10, 0.28, 0.14)
	return Color(0.26, 0.46, 0.21) if cd <= 1 else Color(0.34, 0.44, 0.22)

static func construire_mesh(parent : Node2D):
	var mat_c := CanvasItemMaterial.new()
	if ResourceLoader.exists("res://triangulation/carte_bas.mesh"):
		var m1c := MeshInstance2D.new(); m1c.mesh = load("res://triangulation/carte_bas.mesh"); m1c.material = mat_c; m1c.z_index = -1; parent.add_child(m1c)
		var m2c := MeshInstance2D.new(); m2c.mesh = load("res://triangulation/carte_haut.mesh"); m2c.material = mat_c; m2c.z_index = 1; parent.add_child(m2c)
		return
	var f = File.new()
	if f.open("res://triangulation/nc_monde_propre.bin", File.READ) != OK: return
	var st_bas := SurfaceTool.new(); st_bas.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_haut := SurfaceTool.new(); st_haut.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nb : int = f.get_32(); var n_b := 0; var n_h := 0
	for _i in range(nb):
		if f.get_position() + 34 > f.get_len(): break
		var c : int = f.get_8(); var cd : int = f.get_8(); var cx : float = f.get_float(); var cy : float = f.get_float()
		var p0 := Vector3(f.get_float(), f.get_float(), 0.0); var p1 := Vector3(f.get_float(), f.get_float(), 0.0); var p2 := Vector3(f.get_float(), f.get_float(), 0.0)
		if (p1 - p0).cross(p2 - p0).length_squared() < 1.0: continue
		if p0.distance_to(p1) > 250000.0 or p1.distance_to(p2) > 250000.0 or p2.distance_to(p0) > 250000.0:
			continue
		if c == 1:
			var ct := _couleur_sol_nc(cx, cy, cd)
			st_bas.add_color(ct); st_bas.add_vertex(p0); st_bas.add_color(ct); st_bas.add_vertex(p1); st_bas.add_color(ct); st_bas.add_vertex(p2); n_b += 1
		elif c == 2:
			var col := Color(0.24,0.86,0.86,0.86) if cd==1 else (Color(0.16,0.72,0.82,0.78) if cd==2 else (Color(0.94,0.86,0.58,0.94) if cd==3 else (Color(0.10,0.48,0.68,0.76) if cd==4 else (Color(0.06,0.28,0.48,0.84) if cd==5 else Color(0.88,0.76,0.50,0.88)))))
			st_bas.add_color(col); st_bas.add_vertex(p0); st_bas.add_color(col); st_bas.add_vertex(p1); st_bas.add_color(col); st_bas.add_vertex(p2); n_b += 1
		elif c == 3 or c == 4 or c == 5:
			var col2 := _couleur_sol_nc(cx, cy, 2).darkened(0.15) if c==3 else (Color(0.11,0.31,0.13,0.84) if c==4 else (Color(0.24,0.82,0.96,0.98) if cd==3 else Color(0.10,0.46,0.80,0.95)))
			st_haut.add_color(col2); st_haut.add_vertex(p0); st_haut.add_color(col2); st_haut.add_vertex(p1); st_haut.add_color(col2); st_haut.add_vertex(p2); n_h += 1
	f.close(); var mat := CanvasItemMaterial.new()
	if n_b > 0:
		var mb_res := st_bas.commit(); ResourceSaver.save("res://triangulation/carte_bas.mesh", mb_res)
		var m1 := MeshInstance2D.new(); m1.mesh = mb_res; m1.material = mat; m1.z_index = -1; parent.add_child(m1)
	if n_h > 0:
		var mh_res := st_haut.commit(); ResourceSaver.save("res://triangulation/carte_haut.mesh", mh_res)
		var m2 := MeshInstance2D.new(); m2.mesh = mh_res; m2.material = mat; m2.z_index = 1; parent.add_child(m2)
