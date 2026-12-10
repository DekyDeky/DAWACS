extends RefCounted

const Inventario = preload("res://scripts/forja/inventario.gd")
const CAMINHO := "user://bigorna.save"
const CAMPOS := ["player_current_hp", "player_max_hp", "player_current_defense", "player_level", "player_exp", "player_next_level", "player_damage_range"]

static func salvar(oficina: Node) -> bool:
	var jogador := oficina.get_tree().get_first_node_in_group("player") as Node2D
	if not jogador:
		return false
	var atributos := {}
	for campo in CAMPOS:
		atributos[campo] = GlobalPlayer.get(campo)
	var dados := {"versao": 1, "mochila": oficina.mochila.serializar(), "equipada": oficina.equipada,
		"jogador": atributos, "posicao": jogador.position, "mortos": GlobalWorld.enemies_killed,
		"saques": GlobalWorld.pepitas_no_chao, "sorte": GlobalWorld.sorte.state}
	var arquivo := FileAccess.open(CAMINHO + ".tmp", FileAccess.WRITE)
	if arquivo == null:
		return false
	arquivo.store_var(dados)
	arquivo.flush()
	var ok := arquivo.get_error() == OK
	arquivo.close()
	return ok and DirAccess.rename_absolute(CAMINHO + ".tmp", CAMINHO) == OK

static func ler() -> Dictionary:
	var arquivo := FileAccess.open(CAMINHO, FileAccess.READ)
	if arquivo == null:
		return {}
	var dados: Variant = arquivo.get_var(false)
	if not dados is Dictionary or dados.get("versao") != 1:
		return {}
	for campo in ["mochila", "jogador", "mortos", "saques"]:
		if not dados.get(campo) is Dictionary:
			return {}
	if not dados.get("posicao") is Vector2 or not dados.get("equipada") is int or not dados.get("sorte") is int:
		return {}
	var inv := Inventario.new()
	if not inv.restaurar(dados.mochila) or (dados.equipada != 0 and inv.indice_da_espada(dados.equipada) < 0):
		return {}
	for campo in CAMPOS:
		var v: Variant = dados.jogador.get(campo)
		if campo == "player_damage_range":
			if not v is Array or v.size() != 2 or not v[0] is float or not v[1] is float:
				return {}
		elif not (v is float or v is int):
			return {}
	return dados
