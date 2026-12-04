extends Node2D

var arbres_locaux := Array()
var secteurs_faits := Dictionary()
var flotte_vivante := Array()
var _cd_maj := 0.0
var _cd_traf := 0.0
var _init_flotte := false

func initialiser(_routes_src : Array):
    OS.low_processor_usage_mode = true
    Engine.target_fps = 24
    var f = File.new()
    if f.open("res://triangulation/nc_reseau_arbres.bin", File.READ) != OK: return
    var nr : int = f.get_32(); var nb : int = f.get_32(); var nrv : int = f.get_32(); var na : int = f.get_32()
    f.seek(16 + nr * 20 + nb * 16 + nrv * 20)
    for ia in range(na):
        if f.get_position() + 12 > f.get_len(): break
        var ap := Vector2(f.get_float(), f.get_float()); var ar : float = f.get_float()
        if ia % 32 == 0 and arbres_locaux.size() < 25000:
            arbres_locaux.append({"pos": ap, "r": clamp(ar, 11.0, 20.0), "pv": 3})
    f.close()

func _spawn_flotte(m, pj : Vector2):
    _init_flotte = true
    var pts_r : Array = m.carte.points_routes
    for i in range(14):
        var p_r := pj + Vector2(cos(float(i) * 0.45), sin(float(i) * 0.45)) * (320.0 + float(i % 4) * 280.0)
        if pts_r.size() > 10: p_r = pts_r[(i * 73) % pts_r.size()]
        var nom := "Pick-up 4x4" if i % 3 != 1 else "Moto Cross"
        var vit := 760.0 if i % 3 != 1 else 940.0
        m.veh.ajouter_veh(nom, 6 if i % 3 != 1 else 2, vit, Color(0.92, 0.94, 0.96), 46, 24, p_r)
        var vn = m.veh.vehicules.back()
        flotte_vivante.append({"node": vn, "type": "route", "idx": (i * 73) % int(max(pts_r.size(), 1)), "dir": Vector2(1, 0)})
    var cotes : Array = m.carte.points_cotes
    if cotes.size() > 10:
        for b in range(8):
            var pc : Vector2 = cotes[(b * 37) % cotes.size()] + Vector2(240.0, 180.0)
            m.veh.ajouter_veh("Bateau Hors-Bord", 6, 840.0, Color(0.95, 0.96, 1.0), 52, 20, pc)
            flotte_vivante.append({"node": m.veh.vehicules.back(), "type": "mer", "base": pc, "ph": float(b)})
    var helis := Array()
    helis.append(pj + Vector2(260, -180)); helis.append(Vector2(450, -320)); helis.append(Vector2(-2404500.0, -2049100.0))
    for h in range(helis.size()):
        m.veh.ajouter_veh("Hélicoptère", 5, 2800.0, Color(0.24, 0.28, 0.34), 48, 18, helis[h])

func _peupler_secteur(m, pj : Vector2):
    var gx := int(floor(pj.x / 2000.0)); var gy := int(floor(pj.y / 2000.0))
    var ajout := false
    for dx in range(-1, 2):
        for dy in range(-1, 2):
            var cle := str(gx + dx) + "_" + str(gy + dy)
            if not secteurs_faits.has(cle):
                secteurs_faits[cle] = true; ajout = true
                var c := Vector2(float(gx + dx) * 2000.0 + 1000.0, float(gy + dy) * 2000.0 + 1000.0)
                var sur_terre := false
                if m != null and m.get("carte") != null:
                    for pr in m.carte.points_routes:
                        if c.distance_squared_to(pr) < 11000.0 * 11000.0: sur_terre = true; break
                    if not sur_terre:
                        for pc in m.carte.points_cotes:
                            if c.distance_squared_to(pc) < 9500.0 * 9500.0: sur_terre = true; break
                if sur_terre and arbres_locaux.size() < 6000:
                    for a in range(10):
                        var h1 := fmod(abs(sin(float(gx + dx) * 12.9898 + float(gy + dy) * 78.233 + float(a) * 43.12)) * 43758.5453, 1.0)
                        var h2 := fmod(abs(cos(float(gx + dx) * 39.346 + float(gy + dy) * 11.135 + float(a) * 19.73)) * 24634.6345, 1.0)
                        arbres_locaux.append({"pos": c + Vector2((h1 - 0.5) * 1850.0, (h2 - 0.5) * 1850.0), "r": 14.0 + float(a % 7), "pv": 3})
                if m != null:
                    var caisse := ColorRect.new()
                    caisse.rect_size = Vector2(28, 22); caisse.color = Color(0.88, 0.62, 0.18)
                    caisse.rect_position = c + Vector2(rand_range(-450, 450), rand_range(-450, 450))
                    caisse.set_meta("ouvert", false); m.add_child(caisse); m.caisses.append(caisse)
    if ajout: update()

func _couper_arbre(m, j) -> bool:
    for idx in range(arbres_locaux.size() - 1, -1, -1):
        if arbres_locaux[idx]["pos"].distance_to(j.position) < 90.0:
            arbres_locaux[idx]["pv"] -= 1; m.bois += 3
            if m.get("hud") != null: m.hud.flash_msg("🪓 +3 Bois coupé ! (Total : " + str(m.bois) + ")")
            if arbres_locaux[idx]["pv"] <= 0: arbres_locaux.remove(idx)
            update(); return true
    return false

func _ready():
    z_index = 4

func _input(event):
    var m = get_tree().get_root().get_node_or_null("Main")
    var j = m.joueur if (m != null and m.get("joueur") != null) else null
    if j == null or j.en_vehicule: return
    if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
        if _couper_arbre(m, j):
            m.gagner_xp(12.0, "Récolte de bois")
            if m.has_node("AmbianceSonoreNC"): m.get_node("AmbianceSonoreNC").jouer_hache()
            elif m.get("audio") != null: m.audio.p_ok.play()
            get_tree().set_input_as_handled()
    elif event is InputEventKey and event.pressed and not event.echo and event.scancode == KEY_C:
        if _couper_arbre(m, j):
            m.gagner_xp(12.0, "Récolte de bois")
            if m.has_node("AmbianceSonoreNC"): m.get_node("AmbianceSonoreNC").jouer_hache()
            elif m.get("audio") != null: m.audio.p_ok.play()
            get_tree().set_input_as_handled()

func _process(delta):
    var m = get_tree().get_root().get_node_or_null("Main")
    var j = m.joueur if (m != null and m.get("joueur") != null) else null
    if j == null: return
    if not _init_flotte: _spawn_flotte(m, j.position)
    _cd_traf += delta
    if _cd_traf >= 0.05:
        var dt := _cd_traf; _cd_traf = 0.0
        var pts_r : Array = m.carte.points_routes
        for it in flotte_vivante:
            var vn = it["node"]
            if not is_instance_valid(vn) or j.vehicule_ref == vn: continue
            if it["type"] == "route" and pts_r.size() > 10:
                if vn.position.distance_to(j.position) > 3600.0:
                    var ri := randi() % pts_r.size()
                    if pts_r[ri].distance_to(j.position) < 2600.0:
                        vn.position = pts_r[ri]; it["idx"] = (ri + 1) % pts_r.size()
                    continue
                var cib : Vector2 = pts_r[it["idx"]]
                if vn.position.distance_to(cib) < 40.0 or vn.position.distance_to(cib) > 1200.0:
                    it["idx"] = (it["idx"] + 1) % pts_r.size()
                else:
                    var d_r : Vector2 = (cib - vn.position).normalized()
                    vn.rotation = lerp_angle(vn.rotation, d_r.angle(), 6.0 * dt)
                    vn.position += d_r * 165.0 * dt
            elif it["type"] == "mer":
                it["ph"] += dt * 0.45
                var cible_m : Vector2 = it["base"] + Vector2(cos(it["ph"]) * 420.0, sin(it["ph"] * 0.7) * 260.0)
                var d_m : Vector2 = (cible_m - vn.position).normalized()
                vn.rotation = lerp_angle(vn.rotation, d_m.angle(), 4.0 * dt)
                vn.position += d_m * 110.0 * dt
    _cd_maj += delta
    if _cd_maj >= 0.55:
        _cd_maj = 0.0
        _peupler_secteur(m, j.position)

func _draw():
    var m = get_tree().get_root().get_node_or_null("Main")
    var j = m.joueur if (m != null and m.get("joueur") != null) else null
    if j == null: return
    var pj : Vector2 = j.position
    var r_vue : float = 2800.0 * max(j.cam.zoom.x, 1.0)
    var r2_max : float = r_vue * r_vue
    for ar in arbres_locaux:
        if ar["pos"].distance_squared_to(pj) < r2_max:
            draw_circle(ar["pos"] + Vector2(3, 4), ar["r"], Color(0.05, 0.12, 0.05, 0.45))
            draw_circle(ar["pos"], ar["r"], Color(0.14, 0.48, 0.18))
            draw_circle(ar["pos"] - Vector2(3, 3), ar["r"] * 0.55, Color(0.24, 0.64, 0.26))
