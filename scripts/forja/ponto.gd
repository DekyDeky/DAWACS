extends Sprite2D

func _ready() -> void:
	texture = preload("res://sprites/forja/bigorna.png")
	offset = Vector2(0, -texture.get_height() / 2.0 + 5.0)

func rotulo() -> String:
	return "Abrir a forja de ligas"
