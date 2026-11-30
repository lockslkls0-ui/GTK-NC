extends CanvasLayer

var main_ref = null
var panel : ColorRect
var panel_opts : ColorRect
var lbl_vol : Label
var lbl_fps : Label
var btn_ecran : Button
var btn_brume : Button
var vol_db := 0.0
var fps_idx := 0
var fps_vals := Array()

func _ready():
	layer = 35
	pause_mode = 2
	fps_vals.append(24); fps_vals.append(30); fps_vals.append(60)

	panel = ColorRect.new()
	panel.color = Color(0.03, 0.06, 0.10, 0.94)
	panel.rect_size = Vector2(1280, 720)
	panel.visible = false
	add_child(panel)

	var box := ColorRect.new()
	box.color = Color(0.06, 0.10, 0.16, 0.98)
	box.rect_position = Vector2(360, 95)
	box.rect_size = Vector2(560, 520)
	panel.add_child(box)

	var titre := Label.new()
	titre.text = "⏸️ PAUSE — GTK-NC (CAILLOU SURVIVAL)"
	titre.rect_position = Vector2(460, 118)
	titre.add_color_override("font_color", Color(1.0, 0.88, 0.25))
	panel.add_child(titre)

	_btn(panel, "▶️ Reprendre la partie [Échap]", Vector2(400, 165), "_on_reprendre")
	_btn(panel, "💾 Sauvegarder / Charger une partie", Vector2(400, 225), "_on_sauvegarde")
	_btn(panel, "⚙️ Options & Paramètres (Son, Écran, FPS)", Vector2(400, 285), "_on_options")
	_btn(panel, "📖 Commandes & Raccourcis clavier", Vector2(400, 345), "_on_commandes")
	_btn(panel, "🏠 Retour à l'Écran d'Accueil", Vector2(400, 405), "_on_accueil")
	_btn(panel, "🚪 Quitter le jeu", Vector2(400, 495), "_on_quitter")

	_creer_panneau_options()

func _creer_panneau_options():
	panel_opts = ColorRect.new()
	panel_opts.color = Color(0.05, 0.09, 0.15, 0.99)
	panel_opts.rect_position = Vector2(340, 110)
	panel_opts.rect_size = Vector2(600, 480)
	panel_opts.visible = false
	panel.add_child(panel_opts)

	var t := Label.new()
	t.text = "⚙️ PARAMÈTRES DU JEU — GTK-NC"
	t.rect_position = Vector2(180, 20)
	t.add_color_override("font_color", Color(0.35, 0.88, 1.0))
	panel_opts.add_child(t)

	lbl_vol = Label.new()
	lbl_vol.text = "🔊 Volume Audio Général : 100%"
	lbl_vol.rect_position = Vector2(45, 75)
	panel_opts.add_child(lbl_vol)

	var b_vm := Button.new(); b_vm.text = "🔉 -"; b_vm.rect_position = Vector2(360, 68); b_vm.rect_size = Vector2(80, 36); b_vm.focus_mode = 0
	b_vm.connect("pressed", self, "_changer_vol", Array([-6.0])); panel_opts.add_child(b_vm)
	var b_vp := Button.new(); b_vp.text = "🔊 +"; b_vp.rect_position = Vector2(455, 68); b_vp.rect_size = Vector2(80, 36); b_vp.focus_mode = 0
	b_vp.connect("pressed", self, "_changer_vol", Array([6.0])); panel_opts.add_child(b_vp)

	btn_ecran = Button.new()
	btn_ecran.text = "🖥️ Affichage : Fenêtré (Basculer Plein Écran)"
	btn_ecran.rect_position = Vector2(45, 130); btn_ecran.rect_size = Vector2(490, 44); btn_ecran.focus_mode = 0
	btn_ecran.connect("pressed", self, "_toggle_fullscreen"); panel_opts.add_child(btn_ecran)

	lbl_fps = Label.new()
	lbl_fps.text = "⚡ Limite FPS (Économie CPU) : 24 FPS"
	lbl_fps.rect_position = Vector2(45, 202); panel_opts.add_child(lbl_fps)
	var b_fps := Button.new(); b_fps.text = "🔄 Changer FPS (24 / 30 / 60)"; b_fps.rect_position = Vector2(340, 194); b_fps.rect_size = Vector2(195, 38); b_fps.focus_mode = 0
	b_fps.connect("pressed", self, "_cycle_fps"); panel_opts.add_child(b_fps)

	btn_brume = Button.new()
	btn_brume.text = "🌫️ Brouillard de Découverte : ACTIVÉ"
	btn_brume.rect_position = Vector2(45, 255); btn_brume.rect_size = Vector2(490, 44); btn_brume.focus_mode = 0
	btn_brume.connect("pressed", self, "_toggle_brume"); panel_opts.add_child(btn_brume)

	var b_ret := Button.new()
	b_ret.text = "⬅️ Retour au Menu Pause"
	b_ret.rect_position = Vector2(45, 405); b_ret.rect_size = Vector2(490, 46); b_ret.focus_mode = 0
	b_ret.connect("pressed", self, "_fermer_options"); panel_opts.add_child(b_ret)

func _btn(parent_n : Control, txt : String, pos : Vector2, fn : String):
	var b := Button.new()
	b.text = txt; b.rect_position = pos; b.rect_size = Vector2(480, 46); b.focus_mode = 0
	b.connect("pressed", self, fn)
	parent_n.add_child(b)

func basculer():
	if main_ref != null and main_ref.get("menu_accueil") != null and main_ref.menu_accueil.visible:
		return
	panel.visible = not panel.visible
	panel_opts.visible = false
	get_tree().paused = panel.visible

func _on_reprendre():
	panel.visible = false
	panel_opts.visible = false
	get_tree().paused = false

func _on_sauvegarde():
	panel.visible = false
	get_tree().paused = false
	if main_ref != null and main_ref.get("hud") != null and main_ref.hud.get("save_panel") != null:
		main_ref.hud.save_panel.rafraichir()
		main_ref.hud.save_panel.visible = true

func _on_options():
	panel_opts.visible = true

func _fermer_options():
	panel_opts.visible = false

func _on_commandes():
	panel.visible = false
	get_tree().paused = false
	if main_ref != null and main_ref.get("hud") != null:
		main_ref.hud.aide_panel.visible = true

func _on_accueil():
	panel.visible = false
	if main_ref != null and main_ref.get("menu_accueil") != null:
		main_ref.menu_accueil.actualiser()
		main_ref.menu_accueil.visible = true
	get_tree().paused = true

func _on_quitter():
	if main_ref != null and main_ref.get("hud") != null and main_ref.hud.get("save_panel") != null:
		main_ref.hud.save_panel._on_save()
	get_tree().quit()

func _changer_vol(delta_db : float):
	vol_db = clamp(vol_db + delta_db, -30.0, 6.0)
	AudioServer.set_bus_volume_db(0, vol_db)
	AudioServer.set_bus_mute(0, vol_db <= -30.0)
	var pct := int(clamp(((vol_db + 30.0) / 36.0) * 100.0, 0.0, 100.0))
	lbl_vol.text = "🔇 Audio : MUET" if vol_db <= -30.0 else ("🔊 Volume Audio Général : " + str(pct) + "%")

func _toggle_fullscreen():
	OS.window_fullscreen = not OS.window_fullscreen
	btn_ecran.text = "🖥️ Affichage : Plein Écran (Basculer Fenêtré)" if OS.window_fullscreen else "🖥️ Affichage : Fenêtré (Basculer Plein Écran)"

func _cycle_fps():
	fps_idx = (fps_idx + 1) % 3
	var f_val : int = fps_vals[fps_idx]
	Engine.target_fps = f_val
	lbl_fps.text = "⚡ Limite FPS (Économie CPU) : " + str(f_val) + " FPS"

func _toggle_brume():
	if main_ref != null and main_ref.has_node("BrouillardDecouverte"):
		var br = main_ref.get_node("BrouillardDecouverte")
		br.visible = not br.visible
		btn_brume.text = "🌫️ Brouillard de Découverte : ACTIVÉ" if br.visible else "☀️ Brouillard de Découverte : DÉSACTIVÉ"
