extends Node2D

var pnj_actuel : Node2D = null
var lbl_pnj : Label = null
var civils_mission := Array()
var dialogue_actif := false

func creer_pnj_mission(pos : Vector2, nom_pnj : String = "Coutumier Téin"):
    if pnj_actuel != null: pnj_actuel.queue_free()
    pnj_actuel = Node2D.new(); pnj_actuel.position = pos + Vector2(55, 0); pnj_actuel.z_index = 15
    var bras := Polygon2D.new(); bras.polygon = PoolVector2Array([Vector2(-6,-17), Vector2(10,-17), Vector2(10,17), Vector2(-6,17)]); bras.color = Color(0.30, 0.17, 0.10); pnj_actuel.add_child(bras)
    var veste := Polygon2D.new(); veste.polygon = PoolVector2Array([Vector2(-8,-13), Vector2(8,-13), Vector2(10,13), Vector2(-10,13)]); veste.color = Color(0.95, 0.78, 0.18); pnj_actuel.add_child(veste)
    var tete := Polygon2D.new(); tete.polygon = PoolVector2Array([Vector2(-6,-7), Vector2(8,-7), Vector2(8,7), Vector2(-6,7)]); tete.position = Vector2(4,0); tete.color = Color(0.30, 0.17, 0.10); pnj_actuel.add_child(tete)
    lbl_pnj = Label.new(); lbl_pnj.text = "🗣️ " + nom_pnj + " [Y]"; lbl_pnj.rect_position = Vector2(-55, -38)
    lbl_pnj.add_color_override("font_color", Color(1.0, 0.92, 0.25)); pnj_actuel.add_child(lbl_pnj)
    add_child(pnj_actuel)

func spawner_civils_a_secourir(pos : Vector2, nb : int):
    for c in civils_mission: c.queue_free()
    civils_mission.clear()
    for i in range(nb):
        var civ := KinematicBody2D.new(); civ.position = pos + Vector2(rand_range(-80, 80), rand_range(-80, 80)); civ.z_index = 9
        var v := Polygon2D.new(); v.polygon = PoolVector2Array([Vector2(-8,-12), Vector2(8,-12), Vector2(9,12), Vector2(-9,12)]); v.color = Color(0.22, 0.72, 0.92); civ.add_child(v)
        civ.set_meta("sauve", false); add_child(civ); civils_mission.append(civ)
