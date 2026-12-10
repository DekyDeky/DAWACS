extends RefCounted

const CARGA := 10
const PILHA := 20
const METAIS = ["cobre", "prata", "ouro", "platina"]
const ATRIBUTOS = ["velocidade", "dano", "resistencia"]
const METAL = {
	"cobre": {"nome": "Cobre", "simbolo": "Cu", "icone": 0,
		"velocidade": 2, "dano": 3, "resistencia": 10},
	"prata": {"nome": "Prata", "simbolo": "Ag", "icone": 1,
		"velocidade": 5, "dano": 2, "resistencia": 6},
	"ouro": {"nome": "Ouro", "simbolo": "Au", "icone": 2,
		"velocidade": 1, "dano": 6, "resistencia": 8},
	"platina": {"nome": "Platina", "simbolo": "Pt", "icone": 3,
		"velocidade": 0, "dano": 4, "resistencia": 14}
}
const PEPITAS = preload("res://sprites/forja/pepitas.png")
const ESPADA = preload("res://sprites/sword.png")
const TOTAL_FORMULAS := 286

static func vazia() -> Dictionary:
	return {"cobre": 0, "prata": 0, "ouro": 0, "platina": 0}

static func pura(metal: String) -> Dictionary:
	var liga := vazia()
	if METAL.has(metal):
		liga[metal] = CARGA
	return liga

static func inteiro(v: Variant, minimo: int, maximo: int) -> bool:
	if not (v is int or v is float):
		return false
	return is_finite(float(v)) and float(v) == floorf(float(v)) and float(v) >= minimo and float(v) <= maximo

static func normalizar(entrada: Dictionary) -> Dictionary:
	var liga := vazia()
	for metal in entrada:
		if not METAL.has(metal) or not inteiro(entrada[metal], 0, CARGA):
			return {}
		liga[metal] = int(entrada[metal])
	return liga

static func quantidade(liga: Dictionary) -> int:
	return int(liga.get("cobre", 0)) + int(liga.get("prata", 0)) + int(liga.get("ouro", 0)) + int(liga.get("platina", 0))

static func atributos(liga: Dictionary) -> Dictionary:
	var valores := {"velocidade": 0, "dano": 0, "resistencia": 0}
	for metal in METAIS:
		var q := int(liga.get(metal, 0))
		for atributo in ATRIBUTOS:
			valores[atributo] += q * int(METAL[metal][atributo])
	return valores

static func dominante(liga: Dictionary) -> String:
	var escolhido := ""
	var maior := 0
	for metal in METAIS:
		var q := int(liga.get(metal, 0))
		if q > maior:
			maior = q
			escolhido = metal
	return escolhido

static func nome_liga(liga: Dictionary) -> String:
	var base := dominante(liga)
	if base.is_empty():
		return "Espada por definir"
	var outros: Array[String] = []
	for metal in METAIS:
		if metal != base and int(liga.get(metal, 0)) > 0:
			outros.append(metal)
	if outros.is_empty():
		return "Espada de " + base
	if outros.size() == 1:
		return "Liga de %s e %s" % [base, outros[0]]
	return "Liga de %d metais" % (outros.size() + 1)

static func composicao(liga: Dictionary) -> String:
	var partes := PackedStringArray()
	for metal in METAIS:
		var q := int(liga.get(metal, 0))
		if q > 0:
			partes.append("%d %s" % [q, metal])
	return "  +  ".join(partes)

static func _celula(atlas: Texture2D, x: int, y: int) -> AtlasTexture:
	var imagem := AtlasTexture.new()
	imagem.atlas = atlas
	imagem.region = Rect2(x * 32, y * 32, 32, 32)
	return imagem

static func icone_pepita(metal: String) -> AtlasTexture:
	return _celula(PEPITAS, int(METAL[metal]["icone"]), 0)
