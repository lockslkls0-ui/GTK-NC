extends Node

static func dessiner_drapeau_kanaky(n : Node2D, pos : Vector2, w : float = 52.0, h : float = 31.0):
	var tex : ImageTexture = n.get_meta("tex_kanaky") if n.has_meta("tex_kanaky") else null
	if tex == null:
		var img := Image.new()
		if img.load("res://assets/drapeau_kanaky.png") == OK:
			tex = ImageTexture.new()
			tex.create_from_image(img)
			n.set_meta("tex_kanaky", tex)
	if tex != null:
		n.draw_texture_rect(tex, Rect2(pos, Vector2(w, h)), false)

static func dessiner_drapeau_tricolore(n : Node2D, pos : Vector2, w : float = 42.0, h : float = 24.0):
	var bw : float = w / 3.0
	n.draw_rect(Rect2(pos, Vector2(bw, h)), Color(0.08, 0.22, 0.68))
	n.draw_rect(Rect2(pos + Vector2(bw, 0), Vector2(bw, h)), Color(0.97, 0.97, 0.98))
	n.draw_rect(Rect2(pos + Vector2(bw * 2.0, 0), Vector2(bw, h)), Color(0.86, 0.14, 0.18))
