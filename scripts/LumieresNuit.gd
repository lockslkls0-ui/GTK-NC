extends Node2D
var intensite := 0.0
var rayon := 140.0
var couleur := Color(1.0, 0.85, 0.45, 0.28)
var actifs := []
func _ready():
	z_index = 15
	visible = false
func ajouter_source(pos : Vector2):
	actifs.append(pos)
	update()
func vider_sources():
	actifs.clear()
	update()
func maj_nuit(facteur : float):
	intensite = clamp(facteur, 0.0, 1.0)
	visible = intensite > 0.05
	if visible:
		update()
func _draw():
	if intensite <= 0.05:
		return
	var c := Color(couleur.r, couleur.g, couleur.b, couleur.a * intensite)
	draw_circle(Vector2.ZERO, rayon, c)
	for p in actifs:
		draw_circle(p, rayon * 0.8, c)
