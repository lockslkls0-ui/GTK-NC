extends CanvasLayer

var toile : Control
var f_lbl : Font
var _t := 0.0

func _ready():
	layer = 12
	toile = Control.new()
	toile.rect_size = Vector2(1280, 720)
	toile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toile.connect("draw", self, "_dessiner")
	add_child(toile)
	var tmp := Label.new()
	f_lbl = tmp.get_font("font")
	tmp.free()

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
		var m = get_parent()
		if m == null or m.get("armes") == null or m.get("joueur") == null: return
		var p : Vector2 = event.position
		if p.y >= 656.0 and p.y <= 712.0 and p.x >= 250.0 and p.x <= 1034.0:
			var idx := int((p.x - 250.0) / 112.0)
			if idx >= 0 and idx < 7 and m.armes.debloquees[idx]:
				m.armes.arme_idx = idx
				m.joueur.maj_visuel_arme(idx)
				if m.get("hud") != null: m.hud.flash_msg("🔫 Arme sélectionnée : " + m.armes.noms[idx])
				get_tree().set_input_as_handled()
				toile.update()

func _process(delta):
	_t += delta
	if _t >= 0.15 and toile != null:
		_t = 0.0
		toile.update()

func _dessiner():
	var m = get_parent()
	if m == null or m.get("armes") == null or toile == null: return
	toile.draw_rect(Rect2(Vector2(635, 18), Vector2(22, 10)), Color(0.58, 0.34, 0.14))
	toile.draw_circle(Vector2(657, 23), 5.0, Color(0.78, 0.56, 0.32))
	toile.draw_colored_polygon(PoolVector2Array([Vector2(635,42), Vector2(655,42), Vector2(651,34), Vector2(639,34)]), Color(0.74, 0.80, 0.88))
	toile.draw_rect(Rect2(Vector2(637, 50), Vector2(16, 20)), Color(0.90, 0.18, 0.16))
	toile.draw_rect(Rect2(Vector2(641, 47), Vector2(8, 4)), Color(0.95, 0.82, 0.18))
	toile.draw_rect(Rect2(Vector2(637, 76), Vector2(16, 16)), Color(0.22, 0.78, 0.36))
	toile.draw_circle(Vector2(645, 84), 5.0, Color(0.95, 0.88, 0.25))

	var noms_c := ["9mm", "Machette", "Pompe", "Carabine", "Assaut", "Sniper", "Grenades"]
	for i in range(7):
		var x := 250.0 + float(i) * 112.0
		var y := 658.0
		var actif : bool = (m.armes.arme_idx == i)
		var deb : bool = m.armes.debloquees[i]
		toile.draw_rect(Rect2(Vector2(x, y), Vector2(106, 52)), Color(0.08, 0.14, 0.20, 0.90) if deb else Color(0.04, 0.06, 0.09, 0.72))
		toile.draw_rect(Rect2(Vector2(x, y), Vector2(106, 52)), Color(1.0, 0.85, 0.18) if actif else Color(0.32, 0.42, 0.52, 0.75), false, 3.0 if actif else 1.5)
		var col_w := Color(0.88, 0.92, 0.98) if deb else Color(0.35, 0.38, 0.42)
		if i == 1:
			toile.draw_line(Vector2(x + 28, y + 26), Vector2(x + 78, y + 16), col_w, 4.0)
		elif i == 6:
			toile.draw_rect(Rect2(Vector2(x + 30, y + 16), Vector2(44, 12)), Color(0.28, 0.52, 0.26) if deb else col_w)
			toile.draw_circle(Vector2(x + 76, y + 22), 5.0, Color(1.0, 0.42, 0.12) if deb else col_w)
		else:
			toile.draw_rect(Rect2(Vector2(x + 26, y + 18), Vector2(52 - (i % 2) * 8, 7)), col_w)
			toile.draw_rect(Rect2(Vector2(x + 32, y + 25), Vector2(8, 10)), col_w)
		if f_lbl != null:
			toile.draw_string(f_lbl, Vector2(x + 8, y + 46), str(i + 1) + "." + noms_c[i], Color(1.0, 0.92, 0.35) if actif else (Color(0.9, 0.95, 1.0) if deb else Color(0.45, 0.48, 0.52)))
