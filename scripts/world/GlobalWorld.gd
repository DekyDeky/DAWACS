extends Node

const Saque = preload("res://scripts/forja/saque.gd")
const CHANCE_SAQUE := 0.60
const PESOS := { "cobre": 65, "prata": 25, "ouro": 8, "platina": 2 }

var enemies_killed := {}
var pepitas_no_chao := {}
var sorte := RandomNumberGenerator.new()

func sortear_saque() -> Dictionary:
	if sorte.randf() >= CHANCE_SAQUE:
		return {}
	var metal: String = PESOS.keys()[sorte.rand_weighted(PackedFloat32Array(PESOS.values()))]
	return {"metal": metal, "quantidade": sorte.randi_range(1, 3)}

func id_inimigo(inimigo: Node, sala: Node) -> String:
	return inimigo.ID if not inimigo.ID.is_empty() else String(sala.get_path_to(inimigo))

func registrar_vitoria(inimigo: Node2D) -> void:
	var sala := inimigo.get_parent().get_parent()
	var chave := String(sala.scene_file_path)
	var nome_sala := String(sala.name)
	if not enemies_killed.has(nome_sala):
		enemies_killed[nome_sala] = []
	var origem := id_inimigo(inimigo, sala)
	if origem in enemies_killed[nome_sala]:
		return
	enemies_killed[nome_sala].append(origem)
	var lote := sortear_saque()
	if lote.is_empty():
		return
	lote.posicao = sala.to_local(inimigo.global_position)
	if not pepitas_no_chao.has(chave):
		pepitas_no_chao[chave] = {}
	pepitas_no_chao[chave][origem] = lote
	colocar(sala, origem, lote)
	Oficina.aviso = "O inimigo deixou %d × %s!" % [lote.quantidade, lote.metal]
	Oficina.segundos = 3.0

func restaurar_saques(sala: Node) -> void:
	var lotes: Dictionary = pepitas_no_chao.get(sala.scene_file_path, {})
	for origem in lotes:
		colocar(sala, origem, lotes[origem])

func colocar(sala: Node, origem: String, lote: Dictionary) -> void:
	var saque := Saque.new()
	saque.sala = sala.scene_file_path
	saque.origem = origem
	saque.metal = lote.metal
	saque.quantidade = lote.quantidade
	saque.position = lote.posicao
	sala.add_child(saque)
