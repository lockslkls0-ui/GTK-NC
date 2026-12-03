extends Node2D

const PORT := 8910
var pairs := Dictionary()
var mon_pseudo := "Survivant NC"
var _t_sync := 0.0

func _ready():
    z_index = 12
    get_tree().connect("network_peer_connected", self, "_on_peer_ok")
    get_tree().connect("network_peer_disconnected", self, "_on_peer_off"); _ready_lan()

func heberger(pseudo : String) -> String:
    mon_pseudo = pseudo if pseudo != "" else "Chef de Clan"
    var peer := NetworkedMultiplayerENet.new()
    if peer.create_server(PORT, 16) != OK:
        return "❌ Port " + str(PORT) + " déjà occupé !"
    get_tree().network_peer = peer
    var ips := Array()
    for ip in IP.get_local_addresses():
        if "." in str(ip) and not str(ip).begins_with("127."): ips.append(str(ip))
    return "🌐 Serveur EN LIGNE & LAN actif (Port " + str(PORT) + ") | IP LAN : " + (", ".join(PoolStringArray(ips)) if ips.size() > 0 else "localhost")

func rejoindre(ip_cible : String, pseudo : String) -> String:
    mon_pseudo = pseudo if pseudo != "" else "Cousin NC"
    var peer := NetworkedMultiplayerENet.new()
    if peer.create_client(ip_cible.strip_edges(), PORT) != OK:
        return "❌ Impossible de joindre " + ip_cible
    get_tree().network_peer = peer
    return "🔗 Connexion en cours vers " + ip_cible + ":" + str(PORT) + "..."

func _on_peer_ok(id : int):
    var d := Dictionary(); d["pos"] = Vector2.ZERO; d["rot"] = 0.0; d["nom"] = "Joueur #" + str(id); d["veh"] = false
    pairs[id] = d
    var m = get_parent()
    if m != null and m.get("hud") != null: m.hud.msg_label.text = "🤝 Un joueur a rejoint la partie en ligne (#" + str(id) + ") !"

func _on_peer_off(id : int):
    if pairs.has(id): pairs.erase(id)
    update()

remote func _maj_distant(pos : Vector2, rot : float, nom : String, en_veh : bool):
    var id := get_tree().get_rpc_sender_id()
    if not pairs.has(id): pairs[id] = Dictionary()
    pairs[id]["pos"] = pos; pairs[id]["rot"] = rot; pairs[id]["nom"] = nom; pairs[id]["veh"] = en_veh

func _process(delta):
    if get_tree().network_peer == null or pairs.empty(): return
    _t_sync += delta
    if _t_sync < 0.10: return
    _t_sync = 0.0
    var m = get_parent()
    if m != null and m.get("joueur") != null:
        var vn := str(m.joueur.vehicule_ref.get_meta("nom")) if (m.joueur.en_vehicule and m.joueur.vehicule_ref != null) else ""
        rpc_unreliable("_maj_distant", m.joueur.position, m.joueur.corps_visuel.rotation, mon_pseudo + (" (" + vn + ")" if vn != "" else ""), m.joueur.en_vehicule)
    update()

func _draw():
    var pol := Control.new().get_font("font")
    for id in pairs:
        var p : Vector2 = pairs[id]["pos"]
        draw_circle(p, 18.0, Color(0.18, 0.78, 0.96, 0.85))
        draw_circle(p, 10.0, Color(0.30, 0.17, 0.10))
        if pol != null: draw_string(pol, p + Vector2(-38, -26), str(pairs[id]["nom"]), Color(0.4, 0.95, 1.0))

var udp_scan := PacketPeerUDP.new()
var _t_bcast := 0.0

func _ready_lan():
    udp_scan.listen(8911)

func _physics_process(delta):
    if get_tree().network_peer != null and get_tree().is_network_server():
        _t_bcast += delta
        if _t_bcast >= 1.5:
            _t_bcast = 0.0
            udp_scan.set_broadcast_enabled(true)
            udp_scan.set_dest_address("255.255.255.255", 8911)
            udp_scan.put_packet(("GTKNC_HOST:" + mon_pseudo).to_utf8())
    elif udp_scan.is_listening() and udp_scan.get_available_packet_count() > 0:
        var msg := udp_scan.get_packet().get_string_from_utf8()
        if msg.begins_with("GTKNC_HOST:"):
            var ip_h := udp_scan.get_packet_ip()
            var m = get_parent()
            if m != null and m.get("hud") != null and m.hud.get("tel_panel") != null:
                if m.hud.tel_panel.champ_ip.text == "":
                    m.hud.tel_panel.champ_ip.text = ip_h
                    m.hud.tel_panel.lbl_info.text = "📡 Partie LAN détectée (" + msg.substr(11) + " -> " + ip_h + ") ! Clique Rejoindre"

remote func sync_construction(tp : int, pos : Vector2, vert : bool):
	var m = get_parent()
	if m != null and m.get("constr") != null:
		m.constr.constructions.append({"type": tp, "pos": pos, "vert": vert, "ouvert": false, "pv": 1500.0, "pv_max": 1500.0, "bat": null, "col": null, "cd": 0.0, "ang": 0.0})
		m.constr.update()
