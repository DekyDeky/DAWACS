extends CanvasLayer

const C = preload("res://scripts/forja/catalogo.gd")
const Inventario = preload("res://scripts/forja/inventario.gd")
@onready var COLETA: AudioStream = load("res://sfx/forja/coleta.wav")
@onready var FORJAR: AudioStream = load("res://sfx/forja/forjar.wav")
@onready var EQUIPAR: AudioStream = load("res://sfx/forja/equipar.mp3")
@onready var QUEBRA: AudioStream = load("res://sfx/target/destroyed.mp3")

@onready var theme : Theme = load("res://ui_theme.tres")

const Checkpoint = preload("res://scripts/forja/checkpoint.gd")
const Efeitos = preload("res://scripts/forja/efeitos.gd")
var retomada := {}
var mensagem := ""
var na_bigorna := false
var mochila := Inventario.new()
var equipada := 0
var hud := Label.new()
var audio := AudioStreamPlayer.new()
var janela := Window.new()
var lista := VBoxContainer.new()
var mistura := C.vazia()
var aviso := ""
var segundos := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	add_child(audio)
	add_child(hud)
	hud.position = Vector2(12, 6)
	hud.add_theme_constant_override("outline_size", 5)
	janela.visible = false
	janela.title = "Oficina"
	janela.size = Vector2i(700, 550)
	janela.transient = true
	janela.exclusive = true
	janela.theme = theme
	add_child(janela)
	janela.close_requested.connect(fechar)
	janela.window_input.connect(func(event: InputEvent):
		if event.is_action_pressed("ui_cancel"):
			fechar())
	janela.add_child(lista)
	lista.position = Vector2(16, 12)
	lista.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func ficha() -> Dictionary:
	return mochila.obter_espada(equipada)

func ritmo() -> float:
	return 1.0 + float(ficha().get("velocidade", 0)) / 100.0

func tocar(som: AudioStream) -> void:
	audio.stream = som
	audio.play()

func gastar() -> String:
	var antes := ficha()
	if antes.is_empty():
		return ""
	if mochila.aplicar_desgaste(equipada) == Inventario.Desgaste.QUEBRADA:
		equipada = 0
		tocar(QUEBRA)
		return " %s quebrou!" % antes.nome
	return " Resistência: %d/%d." % [antes.durabilidade - 1, antes.resistencia]

func perto() -> Node2D:
	var jogador := get_tree().get_first_node_in_group("player") as Node2D
	var mais_proximo: Node2D
	var distancia := 62.0
	if jogador:
		for ponto in get_tree().get_nodes_in_group("forja_ponto"):
			var d := jogador.global_position.distance_to(ponto.global_position)
			if d <= distancia:
				distancia = d
				mais_proximo = ponto
	return mais_proximo

func _process(delta: float) -> void:
	hud.visible = get_tree().get_first_node_in_group("world") != null
	if not hud.visible:
		return
	var arma := ficha()
	var status := "Sem espada"
	if not arma.is_empty():
		status = "%s  |  Ataque +%.2f×  ·  Vel. +%d  ·  Resist. %d/%d" % [arma.nome, arma.dano / 100.0, arma.velocidade, arma.durabilidade, arma.resistencia]
	if not get_tree().paused:
		var ponto := perto()
		status += "   [I] Mochila"
		if ponto:
			status += "   [E] " + ponto.rotulo()
	segundos = maxf(0, segundos - delta)
	hud.text = status + ("\n" + aviso if segundos > 0 else "")

func _unhandled_key_input(event: InputEvent) -> void:
	if not get_tree().get_first_node_in_group("world") or get_tree().paused or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_I:
		abrir(false)
	elif event.keycode == KEY_E:
		var ponto := perto()
		if ponto:
			interagir(ponto)

func interagir(ponto: Node2D) -> void:
	if ponto.has_method("recolher"):
		if ponto.recolher():
			tocar(COLETA)
			aviso = "+%d %s" % [ponto.quantidade, ponto.metal]
		else:
			aviso = "Mochila cheia"
		segundos = 2.0
	else:
		abrir(true)

func abrir(forjar: bool) -> void:
	na_bigorna = forjar
	mensagem = ""
	mistura = C.vazia()
	get_tree().paused = true
	desenhar(forjar)
	janela.popup_centered()

func fechar() -> void:
	janela.hide()
	get_tree().paused = false

func botao(rotulo: String, acao: Callable, pai: Control, icone: Texture2D = null) -> Button:
	var b := Button.new()
	b.text = rotulo
	b.icon = icone
	b.add_theme_constant_override("icon_max_width", 32)
	pai.add_child(b)
	b.pressed.connect(acao)
	return b

func linha(valor: String) -> void:
	var label := Label.new()
	label.text = valor
	lista.add_child(label)

func desenhar(forjar: bool) -> void:
	for filho in lista.get_children():
		lista.remove_child(filho)
		filho.queue_free()
	janela.title = "Bigorna" if forjar else "Mochila"
	linha("Mochila   %d / %d espaços" % [mochila.ocupados(), mochila.CAPACIDADE])
	for metal in C.METAIS if forjar else []:
		var row := HBoxContainer.new()
		lista.add_child(row)
		var icone := TextureRect.new()
		icone.texture = C.icone_pepita(metal)
		row.add_child(icone)
		var label := Label.new()
		label.text = "%s  × %d" % [C.METAL[metal].nome, mochila.total(metal)]
		row.add_child(label)
		if forjar:
			botao("−", ajustar.bind(metal, -1), row).disabled = mistura[metal] == 0
			botao("+", ajustar.bind(metal, 1), row).disabled = C.quantidade(mistura) >= C.CARGA or mistura[metal] >= mochila.total(metal)
	if forjar:
		var a := C.atributos(mistura)
		linha("%d / 10 pepitas   ·   %s" % [C.quantidade(mistura), C.composicao(mistura)])
		linha("Dano %d   ·   Velocidade %d   ·   Resistência %d" % [a.dano, a.velocidade, a.resistencia])
		linha(Efeitos.resumo(mistura))
		var erro := mochila.impedimento(mistura)
		botao("Fabricar" if erro.is_empty() else erro, fabricar, lista).disabled = not erro.is_empty()
		botao("Espadas e fundição", desenhar.bind(false), lista)
		var controles := HBoxContainer.new()
		lista.add_child(controles)
		botao("Salvar partida", gravar, controles)
		botao("Carregar último save", confirmar_carga, controles).disabled = not FileAccess.file_exists(Checkpoint.CAMINHO)
	else:
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(515, 230)
		lista.add_child(scroll)
		var armas := VBoxContainer.new()
		scroll.add_child(armas)
		for indice in mochila.slots.size():
			var item: Dictionary = mochila.slots[indice]
			if item.get("id") == "espada":
				var a := mochila.obter_espada(item.uid)
				var nome := "%s · D%d V%d · %d/%d" % [a.nome, a.dano, a.velocidade, a.durabilidade, a.resistencia]
				var row := HBoxContainer.new()
				armas.add_child(row)
				botao(("Equipada · " if equipada == item.uid else "Equipar · ") + nome, equipar.bind(item.uid), row, C.ESPADA)
				if na_bigorna:
					var retorno := C.composicao(mochila.retorno(item.uid))
					var b := botao("Derreter", confirmar_fusao.bind(item.uid), row)
					b.tooltip_text = retorno
				row.get_child(0).tooltip_text = C.composicao(item.liga) + "\n" + Efeitos.resumo(item.liga)
				botao("Descartar", descartar.bind(indice), row).disabled = equipada == item.uid
	if na_bigorna and not forjar:
		botao("Bigorna", desenhar.bind(true), lista)
	if not mensagem.is_empty():
		linha(mensagem)
	botao("Voltar à masmorra", fechar, lista)

func ajustar(metal: String, delta: int) -> void:
	mistura[metal] += delta
	desenhar(true)

func fabricar() -> void:
	if mochila.fabricar(mistura) > 0:
		mistura = C.vazia()
		tocar(FORJAR)
		desenhar(false)

func equipar(uid: int) -> void:
	if not mochila.obter_espada(uid).is_empty():
		equipada = uid
		tocar(EQUIPAR)
		desenhar(false)

func descartar(indice: int) -> void:
	if mochila.descartar_um(indice):
		desenhar(false)

func confirmar_fusao(uid: int) -> void:
	var pergunta := ConfirmationDialog.new()
	janela.add_child(pergunta)
	pergunta.dialog_text = "Derreter %s e recuperar %s?" % [mochila.obter_espada(uid).nome, C.composicao(mochila.retorno(uid))]
	pergunta.confirmed.connect(func():
		if mochila.derreter(uid):
			if equipada == uid:
				equipada = 0
			tocar(FORJAR)
			desenhar(false))
	pergunta.visibility_changed.connect(func():
		if not pergunta.visible:
			pergunta.queue_free())
	pergunta.popup_centered()

func gravar() -> void:
	mensagem = "Partida salva na bigorna." if Checkpoint.salvar(self) else "Falha ao salvar a partida."
	desenhar(true)

func confirmar_carga() -> void:
	var pergunta := ConfirmationDialog.new()
	janela.add_child(pergunta)
	pergunta.dialog_text = "Voltar à partida salva? O progresso desde o save será perdido."
	pergunta.confirmed.connect(carregar)
	pergunta.visibility_changed.connect(func():
		if not pergunta.visible:
			pergunta.queue_free())
	pergunta.popup_centered()

func carregar() -> void:
	var dados := Checkpoint.ler()
	if dados.is_empty():
		mensagem = "Não foi possível ler o save."
		desenhar(true)
		return
	if get_tree().reload_current_scene() != OK:
		mensagem = "Não foi possível reabrir o mundo."
		desenhar(true)
		return
	retomada = dados
	mochila.restaurar(dados.mochila)
	equipada = dados.equipada
	for campo in Checkpoint.CAMPOS:
		GlobalPlayer.set(campo, dados.jogador[campo])
	GlobalWorld.enemies_killed = dados.mortos
	GlobalWorld.pepitas_no_chao = dados.saques
	GlobalWorld.sorte.state = dados.sorte
	fechar()

func restaurar_mundo(mundo: Node) -> void:
	mundo.get_node("player").position = retomada.posicao
	var sala := mundo.get_node("first_room")
	for inimigo in sala.get_node("Enemies").get_children():
		if GlobalWorld.id_inimigo(inimigo, sala) in GlobalWorld.enemies_killed.get(String(sala.name), []):
			inimigo.queue_free()
	retomada = {}
	aviso = "Partida carregada."
	segundos = 3
