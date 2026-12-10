extends RefCounted

const NOMES := {"cobre": "Queimadura", "prata": "Regeneração", "ouro": "Impacto", "platina": "Fraqueza"}
var ativos := {}

static func resumo(liga: Dictionary) -> String:
	var partes := PackedStringArray()
	for metal in NOMES:
		var n := int(liga.get(metal, 0))
		if n >= 3:
			partes.append("%s 1/%d · %d" % [NOMES[metal], 3 if n >= 5 else 4, 3 if n >= 8 else 2])
	return "   ".join(partes)

func aplicar(liga: Dictionary, sorte: RandomNumberGenerator) -> PackedStringArray:
	var nomes := PackedStringArray()
	for metal in NOMES:
		var n := int(liga.get(metal, 0))
		if n >= 3 and sorte.randi_range(1, 3 if n >= 5 else 4) == 1:
			ativos[metal] = {"forca": 3 if n >= 8 else 2, "restante": 1 if metal == "ouro" else 2}
			nomes.append(NOMES[metal])
	return nomes

func rodada() -> Dictionary:
	var resultado := {}
	for metal in ativos.keys():
		resultado[metal] = ativos[metal].forca
		ativos[metal].restante -= 1
		if ativos[metal].restante == 0:
			ativos.erase(metal)
	return resultado
