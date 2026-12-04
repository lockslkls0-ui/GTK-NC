extends Node2D

var _t_vague := 30.0
var _t_draw := 0.0
var _cd_helico := 0.0
var autos_convoi := Dictionary()

func _zone_danger(p : Vector2) -> int:
    var m = get_parent()
    var camp : int = m.geo.camp_joueur if (m != null and m.get("geo") != null) else 0
    # Saint-Louis : Sanctuaire inviolable (0 attaque) pour Coutume (0), Danger Extrême (3) pour Institutions (1) !
    if p.distance_to(Vector2(155000.0, -95000.0)) < 85000.0:
        return 0 if camp == 0 else 3
    # Îles Loyauté, Île des Pins, Bélep : 0 attaque
    if p.x > 750000.0 or p.y > 380000.0: return 0
    if p.x > 210000.0 and p.y > 40000.0: return 0
    # Agglomération Sud (Nouméa, Dumbéa, Païta, Mont-Dore hors Saint-Louis) : zone active
    if p.x > -450000.0 and p.x < 230000.0 and p.y > -360000.0 and p.y < 140000.0: return 2
    # Côte Est & Tribus (Houaïlou, Canala, Poindimié, Touho, Hienghène) : 0 attaque
    if p.x > -1850000.0 and p.y > -2900000.0 and p.x > (p.y * 0.65 - 350000.0): return 0
    # Nord Côte Ouest (Bourail, Koné, Koumac) : très calme (1 éclaireur rare)
    return 1

func _process(delta):
    var m = get_parent()
    if m == null or m.get("joueur") == null or m.get("pop") == null: return
    var j = m.joueur; var pj : Vector2 = j.position
    var zd : int = _zone_danger(pj)
    _t_vague += delta
    var delai : float = 35.0 if zd == 3 else (95.0 if zd == 2 else 150.0)
    if zd > 0 and _t_vague >= delai:
        _t_vague = 0.0
        var nb_en : int = 5 if zd == 3 else (2 if zd == 2 else 1)
        for _i in range(nb_en): m.pop.spawn_ennemi(pj, m.vague)
        m.hud.msg_label.text = "⚠️ Patrouille hostile (" + str(nb_en) + ") repérée dans le secteur !"
    var pl_lib : int = int(j.vehicule_ref.get_meta("places")) - 1 if (j.en_vehicule and j.vehicule_ref != null and j.vehicule_ref.has_meta("places")) else 0
    var idx_c := 0; var idx_benne := 0
    var est_pickup : bool = (j.en_vehicule and j.vehicule_ref != null and j.vehicule_ref.has_meta("nom") and ("4x4" in str(j.vehicule_ref.get_meta("nom")) or "Pick-up" in str(j.vehicule_ref.get_meta("nom")) or "Bateau" in str(j.vehicule_ref.get_meta("nom"))))
    var offsets_benne := [Vector2(-15, -8), Vector2(-15, 8), Vector2(-28, -8), Vector2(-28, 8)]
    for a in m.pop.allies:
        if not is_instance_valid(a) or not a.get_meta("recrute"): continue
        if a.has_meta("cible_feu"): a.remove_meta("cible_feu")
        var id_a : int = a.get_instance_id()
        if j.en_vehicule and j.vehicule_ref != null:
            if est_pickup and idx_benne < 4:
                a.visible = true; a.z_index = 12
                var rot_v : float = j.vehicule_ref.rotation
                a.position = pj + offsets_benne[idx_benne].rotated(rot_v)
                a.rotation = rot_v; idx_benne += 1
            elif pl_lib > 0:
                pl_lib -= 1; a.visible = false; a.position = pj
            else:
                a.visible = true
                if not autos_convoi.has(id_a) or not is_instance_valid(autos_convoi[id_a]):
                    var vd = null
                    for vx in m.veh.vehicules:
                        if is_instance_valid(vx) and vx != j.vehicule_ref and vx.position.distance_to(pj) < 1500.0:
                            vd = vx; break
                    if vd == null:
                        m.veh.ajouter_veh("4x4 Convoi Clan", 4, 740.0, Color(0.20, 0.55, 0.35), 44, 22, a.position)
                        vd = m.veh.vehicules.back()
                    autos_convoi[id_a] = vd
                var vc = autos_convoi[id_a]; idx_c += 1
                var cib : Vector2 = pj - Vector2(cos(j.vehicule_ref.rotation), sin(j.vehicule_ref.rotation)) * (135.0 * float(idx_c))
                if vc.position.distance_to(cib) > 75.0:
                    var dc : Vector2 = (cib - vc.position).normalized()
                    vc.rotation = lerp_angle(vc.rotation, dc.angle(), 6.0 * delta); vc.position += dc * 480.0 * delta
                a.position = vc.position
        else:
            a.visible = true
            if autos_convoi.has(id_a): autos_convoi.erase(id_a)
            var cible_chasse = null
            for en_c in m.pop.ennemis:
                if is_instance_valid(en_c) and en_c.position.distance_to(pj) < 680.0:
                    cible_chasse = en_c; break
            if cible_chasse != null:
                if a.position.distance_to(cible_chasse.position) > 180.0:
                    a.look_at(cible_chasse.position); a.move_and_slide((cible_chasse.position - a.position).normalized() * 390.0)
            else:
                var ang_f : float = float(id_a % 12) * 0.52
                var pos_form : Vector2 = pj + Vector2(cos(ang_f), sin(ang_f)) * (115.0 + float(id_a % 3) * 28.0)
                if a.position.distance_to(pos_form) > 35.0:
                    a.look_at(pos_form); a.move_and_slide((pos_form - a.position).normalized() * 350.0)
    _combat_recrues_et_ennemis(m, j, delta)
    _t_draw += delta
    if _t_draw >= 0.14:
        _t_draw = 0.0
        if m.pop.ennemis.size() > 0: m.pop.update()
        update()

func _combat_recrues_et_ennemis(m, j, delta):
    var pj : Vector2 = j.position
    if j.en_vehicule and j.vehicule_ref != null:
        var nvh : String = str(j.vehicule_ref.get_meta("nom")) if j.vehicule_ref.has_meta("nom") else ""
        if "Hélicoptère" in nvh or "Helico" in nvh:
            _cd_helico -= delta
            if _cd_helico <= 0.0:
                for en_h in m.pop.ennemis:
                    if is_instance_valid(en_h) and en_h.position.distance_to(pj) < 950.0:
                        _cd_helico = 0.22
                        var dh : Vector2 = (en_h.position - pj).normalized()
                        m.armes.creer_balle(pj + dh * 42.0, dh, 1.8, 95, Color(1.0, 0.85, 0.20), m, m.projectiles)
                        m.projectiles.back().set_meta("ami", true)
                        break
    for a in m.pop.allies:
        if is_instance_valid(a) and a.get_meta("recrute") and a.visible:
            var cd_r : float = float(a.get_meta("cd")) - delta
            a.set_meta("cd", cd_r)
            if cd_r <= 0.0:
                for en in m.pop.ennemis:
                    if is_instance_valid(en) and en.position.distance_to(a.position) < (650.0 if j.en_vehicule else 540.0):
                        a.set_meta("cd", 0.45 if j.en_vehicule else 0.55); a.look_at(en.position)
                        var dir_a : Vector2 = (en.position - a.position).normalized()
                        m.armes.creer_balle(a.position + dir_a * 28.0, dir_a, 1.5, 60, Color(0.25, 1.0, 0.45), m, m.projectiles)
                        m.projectiles.back().set_meta("ami", true)
                        break
    for i in range(m.pop.ennemis.size() - 1, -1, -1):
        var en = m.pop.ennemis[i]
        if not is_instance_valid(en): m.pop.ennemis.remove(i); continue
        if en.position.distance_to(pj) > 1900.0: en.queue_free(); m.pop.ennemis.remove(i); continue
        if float(en.get_meta("hp")) <= 0.0:
            en.queue_free(); m.pop.ennemis.remove(i); m.gagner_xp(25.0, "Attaquant neutralisé"); continue
        var d : float = en.position.distance_to(pj)
        var dir : Vector2 = (pj - en.position).normalized()
        en.look_at(pj)
        if d > 44.0: en.move_and_slide(dir * 195.0)
        var cd : float = float(en.get_meta("cd")) - delta
        if d <= 48.0 and cd <= 0.0:
            en.set_meta("cd", 1.15); _degats_equilibres(m, j, 8.0)
        elif d < 480.0 and cd <= 0.0 and en.get_meta("arme"):
            en.set_meta("cd", 1.75)
            m.armes.creer_balle(en.position + dir * 22.0, dir, 1.3, 8, Color(1.0, 0.2, 0.2), m, m.projectiles)
            m.projectiles.back().set_meta("ennemi", true)
        else: en.set_meta("cd", cd)

func _degats_equilibres(m, j, deg : float):
    if j.en_vehicule and j.vehicule_ref != null:
        var pv_v : float = float(j.vehicule_ref.get_meta("pv_veh")) if j.vehicule_ref.has_meta("pv_veh") else 100.0
        j.vehicule_ref.set_meta("pv_veh", max(0.0, pv_v - deg))
    else:
        if m.armure > 0.0:
            var abs_a : float = min(m.armure, deg * 0.75)
            m.armure -= abs_a; deg -= abs_a
        j.pv = max(0.0, j.pv - deg)

func _draw():
    var m = get_parent()
    if m == null or m.get("pop") == null: return
    for a in m.pop.allies:
        if is_instance_valid(a) and a.visible and a.get_meta("recrute"):
            if not a.has_meta("hp"): a.set_meta("hp", 120.0)
            var hp : float = float(a.get_meta("hp"))
            var r : float = clamp(hp / 120.0, 0.0, 1.0)
            var p : Vector2 = a.position + Vector2(-18, -28)
            draw_rect(Rect2(p, Vector2(36, 5)), Color(0.1, 0.1, 0.1, 0.85))
            draw_rect(Rect2(p, Vector2(36.0 * r, 5)), Color(0.22, 0.90, 0.36))
