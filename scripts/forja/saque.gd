extends Sprite2D

const C = preload("res://scripts/forja/catalogo.gd")
var metal: String
var quantidade: int
var sala: String
var origem: String
var recolhida := false

func _ready() -> void:
	texture = C.icone_pepita(metal)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scale = Vector2(1.5, 1.5)
	z_index = 3
	add_to_group("forja_ponto")

func rotulo() -> String:
	return "Recolher %d × %s" % [quantidade, C.METAL[metal].nome]

func recolher() -> bool:
	if recolhida or not Oficina.mochila.adicionar(metal, quantidade):
		return false
	recolhida = true
	GlobalWorld.pepitas_no_chao[sala].erase(origem)
	remove_from_group("forja_ponto")
	queue_free()
	return true
