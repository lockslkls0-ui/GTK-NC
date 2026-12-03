extends ColorRect

var main_ref = null

func _ready():
    color = Color(0.04, 0.06, 0.10, 0.94); rect_position = Vector2(340, 190); rect_size = Vector2(600, 280); visible = false
    var t := Label.new(); t.text = "🛖 VOYAGE RAPIDE & RÉAPPARITION — CABANES / TRIBU"; t.rect_position = Vector2(45, 25); add_child(t)
    var b1 := Button.new(); b1.text = "🛖 🛖 Aller / Revivre à ma Cabane construite"; b1.rect_position = Vector2(45, 85); b1.rect_size = Vector2(510, 48); b1.focus_mode = Control.FOCUS_NONE
    b1.connect("pressed", self, "_on_cabane"); add_child(b1)
    var b2 := Button.new(); b2.text = "🌴 Revivre à la Tribu de départ (Houaïlou)"; b2.rect_position = Vector2(45, 155); b2.rect_size = Vector2(510, 48); b2.focus_mode = Control.FOCUS_NONE
    b2.connect("pressed", self, "_on_tribu"); add_child(b2)

func _revivre(pos_cible : Vector2, msg : String):
    var m = main_ref if main_ref != null else get_tree().get_root().get_node_or_null("Main")
    if m == null: return
    m.joueur.pv = m.joueur.pv_max; m.joueur.energie = m.joueur.energie_max; m.joueur.position = pos_cible; visible = false; m.hud.msg_label.text = msg

func _on_cabane():
    var m = main_ref if main_ref != null else get_tree().get_root().get_node_or_null("Main")
    if m != null and m.constr.a_un_abri: _revivre(m.constr.dernier_abri, "🛖 Réapparition dans ta Cabane avec 100 PV !")
    else: _revivre(Vector2(1800, -14200), "⚠️ Aucune cabane construite — Réapparition à Houaïlou !")

func _on_tribu():
    var m = main_ref if main_ref != null else get_tree().get_root().get_node_or_null("Main")
    var p_dep := Vector2(-1325000.0, -1710000.0)
    if m != null and m.get("monde") != null: p_dep = m.monde.gps_vers_jeu(-21.2652, 165.6159)
    if m != null and m.get("geo") != null:
        for cm in m.geo.communes:
            if cm["nom"] == m.geo.origine_commune: p_dep = cm["pos"]; break
    _revivre(p_dep, "🌴 Réapparition chez toi (" + (m.geo.origine_commune if (m != null and m.get("geo") != null) else "Houaïlou") + ") avec 100 PV !")
