extends Node

var p_moteur : AudioStreamPlayer
var p_vagues : AudioStreamPlayer
var p_oiseaux : AudioStreamPlayer
var p_hache : AudioStreamPlayer
var p_machette : AudioStreamPlayer
var streams := Dictionary()
var type_actuel := ""
var _t_amb := 4.0

func _wav(nom : String, boucle : bool = false) -> AudioStreamSample:
    var f = File.new()
    if f.open("res://sons/" + nom + ".wav", File.READ) != OK: return null
    var bytes = f.get_buffer(f.get_len()); f.close()
    var s := AudioStreamSample.new()
    s.format = AudioStreamSample.FORMAT_16_BITS; s.mix_rate = 22050
    if bytes.size() > 44: s.data = bytes.subarray(44, bytes.size() - 1)
    if boucle:
        s.loop_mode = AudioStreamSample.LOOP_FORWARD
        s.loop_begin = 0
        s.loop_end = int(s.data.size() / 2)
    return s

func _ready():
    for n in Array(["machette", "hache", "oiseaux"]): streams[n] = _wav(n, false)
    for nb in Array(["moteur_auto", "moteur_moto", "moteur_bateau", "moteur_helico", "vagues"]): streams[nb] = _wav(nb, true)
    p_moteur = AudioStreamPlayer.new(); p_moteur.volume_db = -8.0; add_child(p_moteur)
    p_vagues = AudioStreamPlayer.new(); p_vagues.stream = streams["vagues"]; p_vagues.volume_db = -18.0; add_child(p_vagues)
    p_oiseaux = AudioStreamPlayer.new(); p_oiseaux.stream = streams["oiseaux"]; p_oiseaux.volume_db = -20.0; add_child(p_oiseaux)
    p_hache = AudioStreamPlayer.new(); p_hache.stream = streams["hache"]; p_hache.volume_db = -3.0; add_child(p_hache)
    p_machette = AudioStreamPlayer.new(); p_machette.stream = streams["machette"]; p_machette.volume_db = -3.0; add_child(p_machette)

func jouer_hache():
    if p_hache != null and p_hache.stream != null: p_hache.play()

func jouer_machette():
    if p_machette != null and p_machette.stream != null: p_machette.play()

func _process(delta):
    var m = get_parent()
    if m == null or m.get("joueur") == null: return
    var j = m.joueur
    if j.en_vehicule and j.vehicule_ref != null:
        var nom_v : String = str(j.vehicule_ref.get_meta("nom")) if j.vehicule_ref.has_meta("nom") else ""
        var cle := "moteur_auto"
        if "Hélicoptère" in nom_v or "Helico" in nom_v: cle = "moteur_helico"
        elif "Bateau" in nom_v or "Vedette" in nom_v: cle = "moteur_bateau"
        elif "Moto" in nom_v: cle = "moteur_moto"
        if type_actuel != cle:
            type_actuel = cle; p_moteur.stream = streams[cle]; p_moteur.play()
        elif not p_moteur.playing: p_moteur.play()
        var gaz : bool = Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_DOWN) or j.dir_mobile.length() > 0.15
        p_moteur.pitch_scale = lerp(p_moteur.pitch_scale, 1.48 if gaz else 0.85, 5.0 * delta)
    elif type_actuel != "":
        type_actuel = ""; p_moteur.stop()
    _t_amb -= delta
    if _t_amb <= 0.0:
        _t_amb = 13.0
        var pres_mer := false
        if m.get("carte") != null:
            for pc in m.carte.points_cotes:
                if pc.distance_squared_to(j.position) < 9000000.0:
                    pres_mer = true; break
        if pres_mer and p_vagues.stream != null:
            if not p_vagues.playing: p_vagues.play()
        elif p_vagues.playing: p_vagues.stop()
        if not m.est_nuit and not pres_mer and p_oiseaux.stream != null and not p_oiseaux.playing:
            p_oiseaux.play()
