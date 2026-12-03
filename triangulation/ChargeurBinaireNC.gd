extends Node

static func _ins_grille(g : Dictionary, x : float, y : float, item : Array):
    var cl := str(int(floor(x / 16000.0))) + "_" + str(int(floor(y / 16000.0)))
    if not g.has(cl): g[cl] = Array()
    g[cl].append(item)

static func charger_dans_couches(c_mer, c_terre, c_relief, c_eau):
    var f = File.new()
    if f.open("res://triangulation/nc_monde_propre.bin", File.READ) != OK:
        return
    var nb : int = f.get_32()
    var taille_totale : int = f.get_len()
    for _i in range(nb):
        if f.get_position() + 34 > taille_totale: break
        var couche : int = f.get_8(); var code : int = f.get_8()
        var cx : float = f.get_float(); var cy : float = f.get_float()
        var x0 : float = f.get_float(); var y0 : float = f.get_float()
        var x1 : float = f.get_float(); var y1 : float = f.get_float()
        var x2 : float = f.get_float(); var y2 : float = f.get_float()
        var tri := Array()
        tri.append(x0); tri.append(y0); tri.append(x1); tri.append(y1); tri.append(x2); tri.append(y2); tri.append(code)
        if couche == 1:
            _ins_grille(c_terre.grille_terre, cx, cy, tri)
            _ins_grille(c_terre.grille_terre, x0, y0, tri)
            _ins_grille(c_terre.grille_terre, x1, y1, tri)
            _ins_grille(c_terre.grille_terre, x2, y2, tri)
            if _i % 5 == 0: c_terre.points_cotes.append(Vector2(x0, y0))
            if Vector2(x0, y0).distance_to(Vector2(x1, y1)) < 2800.0:
                var seg := Array(); seg.append(Vector2(x0, y0)); seg.append(Vector2(x1, y1))
                c_terre.segments_plages.append(seg)
        elif couche == 2:
            _ins_grille(c_mer.grille_mer, cx, cy, tri)
            _ins_grille(c_mer.grille_mer, x0, y0, tri)
        elif couche == 3:
            _ins_grille(c_relief.grille_relief, cx, cy, tri)
            _ins_grille(c_relief.grille_relief, x0, y0, tri)
        elif couche == 4:
            _ins_grille(c_relief.grille_forets, cx, cy, tri)
            _ins_grille(c_relief.grille_forets, x0, y0, tri)
        elif couche == 5:
            _ins_grille(c_eau.grille_lacs, cx, cy, tri)
            _ins_grille(c_eau.grille_lacs, x0, y0, tri)
    f.close()

static func charger_reseau_et_arbres(c_routes, c_eau, c_arbres):
    var f = File.new()
    if f.open("res://triangulation/nc_reseau_arbres.bin", File.READ) != OK: return
    var nb_r : int = f.get_32(); var nb_b : int = f.get_32(); var nb_riv : int = f.get_32(); var nb_a : int = f.get_32()
    for ir in range(nb_r):
        var pa := Vector2(f.get_float(), f.get_float()); var pb := Vector2(f.get_float(), f.get_float()); var lg : float = f.get_float()
        var cl := str(int(floor(pa.x / 16000.0))) + "_" + str(int(floor(pa.y / 16000.0)))
        if not c_routes.grille_routes.has(cl): c_routes.grille_routes[cl] = Array()
        var seg := Array(); seg.append(pa); seg.append(pb); seg.append(lg); if false: c_routes.grille_routes[cl].append(seg)
        if ir % 15 == 0: c_routes.points_routes.append(pa)
    for _ib in range(nb_b):
        var cb := Vector2(f.get_float(), f.get_float()); var dem := Vector2(f.get_float(), f.get_float())
        var cl := str(int(floor(cb.x / 16000.0))) + "_" + str(int(floor(cb.y / 16000.0)))
        if not c_routes.grille_bats.has(cl): c_routes.grille_bats[cl] = Array()
        var bat := Array(); bat.append(cb); bat.append(dem); c_routes.grille_bats[cl].append(bat)
        c_routes.nb_batiments += 1; c_routes.centres_batiments.append(cb)
    for _irv in range(nb_riv):
        var ra := Vector2(f.get_float(), f.get_float()); var rb := Vector2(f.get_float(), f.get_float()); var rlg : float = f.get_float()
        var cl := str(int(floor(ra.x / 16000.0))) + "_" + str(int(floor(ra.y / 16000.0)))
        if not c_eau.grille_rivs.has(cl): c_eau.grille_rivs[cl] = Array()
        var riv := Array(); riv.append(ra); riv.append(rb); riv.append(rlg); c_eau.grille_rivs[cl].append(riv)
    for _ia in range(nb_a):
        var ap := Vector2(f.get_float(), f.get_float()); var ray : float = f.get_float(); var vc : int = f.get_8()
        var cl := str(int(floor(ap.x / 8000.0))) + "_" + str(int(floor(ap.y / 8000.0)))
        if not c_arbres.grille_arbres.has(cl): c_arbres.grille_arbres[cl] = Array()
        if false: var arb := Array(); arb.append(ap); arb.append(ray); arb.append(vc); if false: c_arbres.grille_arbres[cl].append(arb)
    f.close()
