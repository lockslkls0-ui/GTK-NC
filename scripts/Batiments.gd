extends Node2D

var interieur_actif := false
var sur_toit := false
var pos_rue := Vector2.ZERO
var bat_id_actuel := ""
var fouilles_faites := Dictionary()
var salle : Node2D = null

func monter_echelle(joueur : KinematicBody2D, pres_bat : bool = true) -> String:
    if not sur_toit and not pres_bat: return "❌ Approche d'une échelle contre un bâtiment pour monter sur le toit [L] !"
    sur_toit = not sur_toit
    if sur_toit:
        joueur.z_index = 13; joueur.collision_mask = 1; joueur.scale = Vector2(1.35, 1.35); joueur.cam.zoom = Vector2(1.25, 1.25)
        return "🪜 SUR LE TOIT ! ([L] descendre)"
    joueur.z_index = 10; joueur.collision_mask = 3; joueur.scale = Vector2(1.0, 1.0); joueur.cam.zoom = Vector2(0.85, 0.85)
    return "🪜 Redescendu dans la rue."

func basculer(joueur : KinematicBody2D, pres_bat : bool) -> String:
    if sur_toit: return "❌ Descends d'abord du toit [L]."
    if interieur_actif:
        interieur_actif = false
        if salle != null: salle.queue_free(); salle = null
        joueur.position = pos_rue; joueur.z_index = 10; joueur.collision_mask = 3
        return "🚪 Ressorti devant le bâtiment."
    if not pres_bat:
        return "❌ Aucun bâtiment devant toi ! Approche-toi d'une maison ou d'un commerce."
    interieur_actif = true; pos_rue = joueur.position
    bat_id_actuel = str(int(round(pos_rue.x / 40.0))) + "_" + str(int(round(pos_rue.y / 40.0)))
    salle = Node2D.new(); salle.position = joueur.position; salle.z_index = 14
    var sol := ColorRect.new(); sol.rect_position = Vector2(-110, -90); sol.rect_size = Vector2(220, 180); sol.color = Color(0.36, 0.24, 0.14); salle.add_child(sol)
    var lit := ColorRect.new(); lit.rect_position = Vector2(-90, -70); lit.rect_size = Vector2(55, 32); lit.color = Color(0.20, 0.52, 0.78); salle.add_child(lit)
    var etabli := ColorRect.new(); etabli.rect_position = Vector2(35, -70); etabli.rect_size = Vector2(60, 28); etabli.color = Color(0.55, 0.42, 0.22); salle.add_child(etabli)
    add_child(salle); joueur.z_index = 15; joueur.collision_mask = 1
    return "🏠 INTÉRIEUR — [E] Fouiller/Repos | [V] Sortir"

func fouiller_ou_repos(joueur : KinematicBody2D) -> Dictionary:
    var res := Dictionary(); res["butin"] = false
    joueur.energie = 100.0
    if not fouilles_faites.has(bat_id_actuel):
        fouilles_faites[bat_id_actuel] = true; res["butin"] = true
        joueur.pv = min(joueur.pv_max, joueur.pv + 20.0)
        res["msg"] = "📦 Établi fouillé (1 seule fois par bâtiment) : +8 Bois, +4 Métal, +1 Vivre & Repos !"
    else:
        res["msg"] = "🛏️ Tu te reposes sur le lit (Énergie 100 % — Établi déjà fouillé)."
    return res
