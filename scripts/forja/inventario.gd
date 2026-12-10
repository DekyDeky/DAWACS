extends RefCounted

signal alterado
signal espada_quebrada(uid: int)

enum Desgaste { INVALIDO, DESGASTADA, QUEBRADA }
const C = preload("res://scripts/forja/catalogo.gd")
const CAPACIDADE := 5
const MAX_UID := 2147483646

var metais := C.vazia()
var slots: Array = []
var descobertas: Array = []
var proximo_uid := 1
var debugMetais = true

func _init() -> void:
	limpar()
	if debugMetais:
		for metal in C.METAIS:
			metais[metal] = 10

func limpar() -> void:
	metais = C.vazia()
	slots = []
	for i in CAPACIDADE:
		slots.append({})
	descobertas = []
	proximo_uid = 1
	alterado.emit()

func total(id: String) -> int:
	if C.METAL.has(id):
		return metais[id]
	var n := 0
	for item in slots:
		if item.get("id", "") == id:
			n += int(item.get("q", 1))
	return n

func ocupados() -> int:
	var n := 0
	for item in slots:
		if not item.is_empty():
			n += 1
	return n

func adicionar(metal: String, quantidade: int) -> bool:
	if not C.METAL.has(metal) or quantidade <= 0:
		return false
	metais[metal] += quantidade
	alterado.emit()
	return true

func _plano(entrada: Dictionary) -> Dictionary:
	var liga := C.normalizar(entrada)
	if liga.is_empty() or C.quantidade(liga) > C.CARGA:
		return {"erro": "Mistura inválida. O total deve ser de 10 pepitas."}
	var faltam := C.CARGA - C.quantidade(liga)
	if faltam > 0:
		return {"erro": "Escolha mais 1 pepita." if faltam == 1 else "Escolha mais %d pepitas." % faltam}
	for metal in C.METAIS:
		var deficit := int(liga[metal]) - total(metal)
		if deficit > 0:
			var falta := "Falta 1 pepita de %s na mochila." % metal if deficit == 1 else "Faltam %d pepitas de %s na mochila." % [deficit, metal]
			return {"erro": falta}
	if proximo_uid > MAX_UID:
		return {"erro": "Os identificadores desta jornada acabaram."}
	var proposta := slots.duplicate(true)
	var livre := proposta.find({})
	if livre < 0:
		return {"erro": "Libere um espaço na mochila para a espada."}
	var atributos := C.atributos(liga)
	proposta[livre] = {"id": "espada", "uid": proximo_uid, "liga": liga, "atributos": atributos,
		"durabilidade": int(atributos["resistencia"])}
	return {"slots": proposta, "liga": liga}

func impedimento(liga: Dictionary) -> String:
	return str(_plano(liga).get("erro", ""))

func fabricar(liga: Dictionary) -> int:
	var plano := _plano(liga)
	if plano.has("erro"):
		return 0
	var uid := proximo_uid
	for metal in C.METAIS:
		metais[metal] -= plano.liga[metal]
	slots = plano["slots"]
	proximo_uid += 1
	if not descobertas.has(plano["liga"]):
		descobertas.append(plano["liga"].duplicate())
	alterado.emit()
	return uid

func indice_da_espada(uid: int) -> int:
	if uid > 0:
		for i in slots.size():
			if slots[i].get("uid", 0) == uid:
				return i
	return -1

func obter_espada(uid: int) -> Dictionary:
	var indice := indice_da_espada(uid)
	if indice < 0:
		return {}
	var item: Dictionary = slots[indice]
	var liga: Dictionary = item["liga"]
	var ficha: Dictionary = item["atributos"].duplicate()
	ficha.merge({"uid": uid, "nome": C.nome_liga(liga), "liga": liga.duplicate(),
		"durabilidade": int(item["durabilidade"])})
	return ficha

func aplicar_desgaste(uid: int, pontos: int = 1) -> Desgaste:
	var indice := indice_da_espada(uid)
	if indice < 0 or pontos <= 0:
		return Desgaste.INVALIDO
	var item: Dictionary = slots[indice]
	if pontos < int(item["durabilidade"]):
		item["durabilidade"] -= pontos
		alterado.emit()
		return Desgaste.DESGASTADA
	slots[indice] = {}
	alterado.emit()
	espada_quebrada.emit(uid)
	return Desgaste.QUEBRADA

func descartar_um(indice: int) -> bool:
	if indice < 0 or indice >= CAPACIDADE or slots[indice].is_empty():
		return false
	var item: Dictionary = slots[indice]
	if item.get("id") == "espada" or int(item.get("q", 0)) == 1:
		slots[indice] = {}
	else:
		item["q"] -= 1
	alterado.emit()
	return true

func serializar() -> Dictionary:
	return {"metais": metais.duplicate(), "slots": slots.duplicate(true), "descobertas": descobertas.duplicate(true), "proximo_uid": proximo_uid}

func restaurar(dados: Dictionary) -> bool:
	var estoque := C.vazia()
	var salvo: Variant = dados.get("metais", {})
	if not salvo is Dictionary:
		return false
	for metal in salvo:
		if not estoque.has(metal) or not C.inteiro(salvo[metal], 0, 2147483647):
			return false
		estoque[metal] = int(salvo[metal])
	var origem: Variant = dados.get("slots")
	var caderno: Variant = dados.get("descobertas")
	if not origem is Array or origem.size() != CAPACIDADE or not caderno is Array or caderno.size() > C.TOTAL_FORMULAS:
		return false
	if not C.inteiro(dados.get("proximo_uid"), 1, MAX_UID + 1):
		return false
	var novos: Array = []
	var uids := {}
	var formulas: Array = []
	for formula in caderno:
		if not formula is Dictionary:
			return false
		var limpa := C.normalizar(formula)
		if C.quantidade(limpa) != C.CARGA or formulas.has(limpa):
			return false
		formulas.append(limpa)
	for item in origem:
		if not item is Dictionary:
			return false
		if item.is_empty():
			novos.append({})
			continue
		var id: Variant = item.get("id")
		if id is String and C.METAL.has(id):
			if not C.inteiro(item.get("q"), 1, C.PILHA):
				return false
			estoque[id] += int(item.q)
			novos.append({})
		elif id == "espada":
			if not item.get("liga") is Dictionary or not C.inteiro(item.get("uid"), 1, int(dados["proximo_uid"]) - 1):
				return false
			var liga := C.normalizar(item["liga"])
			var uid := int(item["uid"])
			if not formulas.has(liga) or uids.has(uid):
				return false

			var salvos: Variant = item.get("atributos", C.atributos(liga))
			if not salvos is Dictionary:
				return false
			var atributos := {}
			for a in C.ATRIBUTOS:
				if not C.inteiro(salvos.get(a), 1 if a == "resistencia" else 0, 2147483647):
					return false
				atributos[a] = int(salvos[a])
			if not C.inteiro(item.get("durabilidade"), 1, int(atributos["resistencia"])):
				return false
			uids[uid] = true
			novos.append({"id": "espada", "uid": uid, "liga": liga, "atributos": atributos, "durabilidade": int(item["durabilidade"])})
		else:
			return false
	metais = estoque
	slots = novos
	descobertas = formulas
	proximo_uid = int(dados["proximo_uid"])
	alterado.emit()
	return true

func retorno(uid: int) -> Dictionary:
	var a := obter_espada(uid)
	var lote := C.vazia()
	if a.is_empty():
		return lote
	for metal in C.METAIS:
		lote[metal] = floori(a.liga[metal] * 0.5)
	for metal in C.METAIS:
		if C.quantidade(lote) >= 5:
			break
		if int(a.liga[metal]) % 2 == 1:
			lote[metal] += 1
	return lote

func derreter(uid: int) -> bool:
	var indice := indice_da_espada(uid)
	if indice < 0:
		return false
	var lote := retorno(uid)
	slots[indice] = {}
	for metal in C.METAIS:
		metais[metal] += lote[metal]
	alterado.emit()
	return true
