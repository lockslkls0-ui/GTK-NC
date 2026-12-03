extends KinematicBody2D
func charger_tex(chemin : String) -> Texture:
    return load(chemin) as Texture

var corps_visuel : Node2D
var lampe : Polygon2D
var arme_vis : Polygon2D

func maj_visuel_arme(idx : int):
    if arme_vis == null: return
    var p := PoolVector2Array()
    if idx == 1:
        p.append(Vector2(6, -2)); p.append(Vector2(29, -4)); p.append(Vector2(33, 0)); p.append(Vector2(27, 3)); p.append(Vector2(6, 2))
        arme_vis.color = Color(0.86, 0.92, 0.98)
    elif idx == 0:
        p.append(Vector2(6, -2)); p.append(Vector2(18, -2)); p.append(Vector2(18, 2)); p.append(Vector2(6, 2))
        arme_vis.color = Color(0.16, 0.18, 0.22)
    elif idx == 2:
        p.append(Vector2(4, -3.5)); p.append(Vector2(28, -3.5)); p.append(Vector2(28, 3.5)); p.append(Vector2(4, 3.5))
        arme_vis.color = Color(0.28, 0.30, 0.34)
    elif idx == 3:
        p.append(Vector2(4, -2.2)); p.append(Vector2(31, -2.2)); p.append(Vector2(31, 2.2)); p.append(Vector2(4, 2.2))
        arme_vis.color = Color(0.36, 0.42, 0.34)
    elif idx == 4:
        p.append(Vector2(4, -3.0)); p.append(Vector2(30, -2.5)); p.append(Vector2(30, 2.5)); p.append(Vector2(4, 3.0))
        arme_vis.color = Color(0.14, 0.16, 0.18)
    elif idx == 5:
        p.append(Vector2(4, -2.0)); p.append(Vector2(38, -1.8)); p.append(Vector2(38, 1.8)); p.append(Vector2(4, 2.0))
        arme_vis.color = Color(0.20, 0.78, 0.96)
    else:
        p.append(Vector2(4, -4.5)); p.append(Vector2(28, -4.5)); p.append(Vector2(28, 4.5)); p.append(Vector2(4, 4.5))
        arme_vis.color = Color(0.24, 0.38, 0.22)
    arme_vis.polygon = p; arme_vis.visible = true

var cam : Camera2D
var speed := 450.0
var _cd_sol := 0.0
var _mult_sol := 1.0
var pv := 100.0
var pv_max := 100.0
var energie := 100.0
var energie_max := 100.0
var en_vehicule := false
var dir_mobile := Vector2.ZERO
var vehicule_ref : Node2D = null
var remorque_bateau : Node2D = null
var pilote_auto := false

func _ready():
    lampe = Polygon2D.new(); lampe.polygon = PoolVector2Array([Vector2(0,-2), Vector2(4,-2), Vector2(4,2), Vector2(0,2)]); lampe.color = Color(1,1,1,0); lampe.visible = false
    lampe.visible = false
    add_child(lampe)
    corps_visuel = Node2D.new()
    var veste = Polygon2D.new(); veste.polygon = PoolVector2Array([Vector2(-7,-11), Vector2(7,-11), Vector2(8,11), Vector2(-8,11)])
    corps_visuel.add_child(veste)
    var tete = Polygon2D.new(); tete.polygon = PoolVector2Array([Vector2(-6,-7), Vector2(7,-7), Vector2(7,7), Vector2(-6,7)])
    corps_visuel.add_child(tete)
    var bras := Polygon2D.new(); bras.polygon = PoolVector2Array([Vector2(-6, -17), Vector2(10, -17), Vector2(10, 17), Vector2(-6, 17)]); bras.color = Color(0.28, 0.16, 0.09); corps_visuel.add_child(bras)
    veste.polygon = PoolVector2Array([Vector2(-7, -11), Vector2(7, -11), Vector2(8, 11), Vector2(-8, 11)])
    veste.color = Color(0.16, 0.58, 0.34)
    tete.polygon = PoolVector2Array([Vector2(-6, -7), Vector2(7, -7), Vector2(7, 7), Vector2(-6, 7)])
    tete.position = Vector2(3, 0); tete.color = Color(0.30, 0.17, 0.10)
    arme_vis = Polygon2D.new(); arme_vis.position = Vector2(2, 9); corps_visuel.add_child(arme_vis); maj_visuel_arme(0)
    add_child(corps_visuel)
    var col = CollisionShape2D.new()
    var sh = CircleShape2D.new()
    sh.radius = 16.0
    col.shape = sh
    add_child(col)
    collision_layer = 1; collision_mask = 3
    cam = Camera2D.new()
    cam.current = true
    cam.zoom = Vector2(0.85, 0.85)
    add_child(cam)

func _pt_dans_tri(p : Vector2, a : Vector2, b : Vector2, c : Vector2) -> bool:
    var d1 := (p.x - b.x) * (a.y - b.y) - (a.x - b.x) * (p.y - b.y)
    var d2 := (p.x - c.x) * (b.y - c.y) - (b.x - c.x) * (p.y - c.y)
    var d3 := (p.x - a.x) * (c.y - a.y) - (c.x - a.x) * (p.y - a.y)
    return not ((d1 < 0.0 or d2 < 0.0 or d3 < 0.0) and (d1 > 0.0 or d2 > 0.0 or d3 > 0.0))

func _est_dans_eau(p : Vector2, carte) -> bool:
    for rv in carte.toutes_rivieres:
        var a := Array(rv)
        if a.size() >= 2 and a.pop_front().distance_squared_to(p) < 14400.0: return true
    for t in carte.tous_tris:
        var a := Array(t)
        if a.pop_front().distance_squared_to(p) < 2500000.0:
            var poly : PoolVector2Array = a.pop_front()
            if poly.size() == 3 and _pt_dans_tri(p, poly[0], poly[1], poly[2]): return false
    return true

func _sur_route(p : Vector2, carte) -> bool:
    for r in carte.routes_nationales:
        var a := Array(r)
        if a.size() >= 2 and a.pop_front().distance_squared_to(p) < 12100.0: return true
    for r2 in carte.routes_locales:
        var a2 := Array(r2)
        if a2.size() >= 2 and a2.pop_front().distance_squared_to(p) < 12100.0: return true
    return false

func _physics_process(delta):
    if pv <= 0:
        return
    if not en_vehicule:
        corps_visuel.look_at(get_global_mouse_position())
        lampe.look_at(get_global_mouse_position())
    var dir := Vector2.ZERO
    if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D): dir.x += 1
    if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_Q): dir.x -= 1
    if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S): dir.y += 1
    if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_Z): dir.y -= 1
    if dir_mobile.length() > 0.12:
        dir = dir_mobile
        if not en_vehicule: corps_visuel.rotation = dir.angle()
    if en_vehicule and vehicule_ref != null:
        var v_act = vehicule_ref.get_meta("vit")
        if pilote_auto and dir.length() == 0:
            dir = Vector2(cos(vehicule_ref.rotation), sin(vehicule_ref.rotation))
        if dir.length() > 0 and v_act > 0.0:
            vehicule_ref.rotation = lerp_angle(vehicule_ref.rotation, dir.angle(), 7.0 * delta)
            var carte = get_parent().get("carte")
            var nom_v : String = str(vehicule_ref.get_meta("nom")) if vehicule_ref.has_meta("nom") else ""
            var est_bat := ("Bateau" in nom_v or "Vedette" in nom_v)
            var est_hel := ("Hélicoptère" in nom_v or "Helico" in nom_v)
            if est_hel:
                z_index = 14; collision_mask = 0
            else:
                z_index = 10; collision_mask = 3
            var fwd := Vector2(cos(vehicule_ref.rotation), sin(vehicule_ref.rotation))
            var v_eff : float = v_act
            _cd_sol -= delta
            if _cd_sol <= 0.0 and carte != null:
                _cd_sol = 0.22
                if est_bat: _mult_sol = 1.0 if _est_dans_eau(position + fwd * 28.0, carte) else 0.0
                else: _mult_sol = 0.88
            v_eff = v_act * _mult_sol
            move_and_slide(fwd * v_eff)
            vehicule_ref.position = position
            if remorque_bateau != null and is_instance_valid(remorque_bateau):
                var cible_rem := position - fwd * 86.0
                remorque_bateau.rotation = lerp_angle(remorque_bateau.rotation, (position - remorque_bateau.position).angle(), 6.0 * delta)
                remorque_bateau.position = cible_rem
    elif dir.length() > 0:
        var mult = 1.65 if (Input.is_key_pressed(KEY_SHIFT) and energie > 5.0) else 1.0
        if mult > 1.0: energie = max(0.0, energie - 28.0 * delta)
        else: energie = min(energie_max, energie + 15.0 * delta)
        move_and_slide(dir.normalized() * speed * mult)
