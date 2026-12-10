extends Node

@onready var world : Node2D = $World

@onready var encounter : EnemyResource

@onready var TextContainer : Panel = $UI/TextContainer
@onready var TextBox : Label = $UI/TextContainer/Label

@onready var panel : Panel = $UI/Panel
@onready var playerStats : Control = $UI/Panel/Player_Stats

@onready var playerCurrentHP : float = GlobalPlayer.player_current_hp
@onready var playerCurrentDefense : float = GlobalPlayer.player_current_defense

@onready var EnemyScene : PackedScene = preload("res://objects/combat/enemy_combat.tscn")

@onready var MinigameLayer : CanvasLayer = $MinigameLayer
@onready var attackMinigame : Resource = preload("res://scenes/minigames/attack_minigame.tscn")
@onready var DodgeMinigame : Resource = preload("res://scenes/minigames/dodge_minigame.tscn")
@onready var RunMinigame : Resource = preload("res://scenes/minigames/escape_minigame.tscn")

@onready var center : Vector2 = get_viewport().get_visible_rect().size / 2
@onready var enemyDamage : Array[float]

@onready var HP_Text_Value : Label = $UI/Panel/Player_Stats/HP/HP_Value
@onready var HP_Bar_Value : ProgressBar = $UI/Panel/Player_Stats/HP/ProgressBar

@onready var Level_Text_Value : Label = $UI/Panel/Player_Stats/Level/Level_Value

@onready var DMGMult_Text_Value : Label = $UI/Panel/Player_Stats/Damage/Dmg_value

@onready var combat_theme : AudioStreamPlayer2D = $SFX/combat_theme
@onready var enemy_hit : AudioStreamPlayer2D = $SFX/enemy_hit
@onready var enemy_attack : AudioStreamPlayer2D = $SFX/enemy_attack

var efeitos := preload("res://scripts/forja/efeitos.gd").new()
var enemy : EnemyCombat

var triedToEscape : bool = false

var rng = RandomNumberGenerator.new()

var finishCombat : bool = false

signal close_text_box
signal finished

func _ready() -> void:
	combat_theme.play()
	TextContainer.hide()
	encounter = GlobalCombat.encounter
	enemyDamage = encounter.damage
	
	var newEnemy = EnemyScene.instantiate() as EnemyCombat
	newEnemy.resource = encounter
	world.add_child(newEnemy)
	enemy = newEnemy
	
	if(GlobalCombat.playerHaveAdvantage):
		await textbox("you found a " + encounter.name + ".")
		GlobalCombat.attackMultiplier = 0.5
	else:
		await textbox(encounter.name + " have found you.")
		var initialDamage = snapped(rng.randf_range(enemyDamage[0], enemyDamage[1]), 0.01)
		enemy.showLabel(initialDamage)
		player_take_damage(initialDamage)
	
	#lifeBar.get_node("hpLabel").text = (str(teste.max_health) + "/" + str(teste.max_health))
	
	HP_Text_Value.text = (str(playerCurrentHP) + "/" + str(GlobalPlayer.player_max_hp))
	HP_Bar_Value.max_value = GlobalPlayer.player_max_hp
	HP_Bar_Value.value = GlobalPlayer.player_current_hp
	
	Level_Text_Value.text = str(GlobalPlayer.player_level)
	
	DMGMult_Text_Value.text = "x" + str(GlobalCombat.attackMultiplier)

func _process(delta: float) -> void:
	if(finishCombat):
		endCombat()

func _on_btn_attack_pressed() -> void:
	$UI.hide()
	var mult_inicial := GlobalCombat.attackMultiplier
	var newMinimage = attackMinigame.instantiate() as AttackMinigame
	MinigameLayer.add_child(newMinimage)
	await newMinimage.minigameEnded
	$UI.show()
	
	var rngDamage = rng.randf_range(GlobalPlayer.player_damage_range[0], GlobalPlayer.player_damage_range[1])
	var bonus := float(Oficina.ficha().get("dano", 0)) / 100.0
	var damage = round(rngDamage * (GlobalCombat.attackMultiplier + bonus))
	var aplicados := PackedStringArray()
	if GlobalCombat.attackMultiplier > mult_inicial and damage > 0:
		aplicados = efeitos.aplicar(Oficina.ficha().get("liga", {}), rng)
	var desgaste := Oficina.gastar()
	var killedIt = enemy.reduceHP(damage)
	enemy.showLabel(damage)
	
	enemy.switch_state("hurt")
	enemy_hit.play()
	await textbox(encounter.name + " took " + str(damage) + " points of damage." + desgaste + (" · " + ", ".join(aplicados) if not aplicados.is_empty() else ""))
	
	GlobalCombat.attackMultiplier = 0.0
	DMGMult_Text_Value.text = "x" + str(GlobalCombat.attackMultiplier)
	
	if ( killedIt ):
		await vencer()
		return
		
	enemy_turn()

func _on_btn_guard_pressed() -> void:
	$UI.hide()
	var newMinigame = DodgeMinigame.instantiate() as DefenseMinigame
	newMinigame.projectile_texture = encounter.textureProjectileCombat
	MinigameLayer.add_child(newMinigame)
	await newMinigame.minigameEnded
	$UI.show()
	await textbox("For this turn, your defense increased by " + str(snapped((playerCurrentDefense * GlobalCombat.defenseIncrease) / playerCurrentDefense, 0.01)) + "%")
	await textbox("Your attack multiplier is x" + str(GlobalCombat.attackMultiplier))
	DMGMult_Text_Value.text = "x" + str(GlobalCombat.attackMultiplier)
	enemy_turn()

func _on_btn_run_pressed() -> void:
	$UI.hide()
	var newMinigame = RunMinigame.instantiate() as EscapeMinigame
	newMinigame.projectile_texture = encounter.textureProjectileCombat
	MinigameLayer.add_child(newMinigame)
	var escaped = await newMinigame.minigameEnded
	$UI.show()
	if (escaped):
		GlobalCombat.actual_state = GlobalCombat.state.escaped
		await textbox("You escaped!")
		finishCombat = true
	else:
		triedToEscape = true
		await textbox("The " + encounter.name + " won't let you escape.")
		enemy_turn()
	
func vencer() -> void:
	enemy.switch_state("hurt")
	var xp = snapped(rng.randf_range(encounter.xp_range[0], encounter.xp_range[1]), 0.01)
	GlobalPlayer.player_exp += xp
	await textbox("You defeated " + encounter.name + " and gained " + str(xp) + " XP")
	if GlobalPlayer.player_exp >= GlobalPlayer.player_next_level:
		await leveUp()
	GlobalCombat.actual_state = GlobalCombat.state.win
	finishCombat = true

func enemy_turn() -> void:
	defineAllButtons(true)
	var turno := efeitos.rodada()
	var extra := int(turno.get("ouro", 0)) + int(turno.get("cobre", 0))
	if turno.has("prata"):
		playerCurrentHP = minf(GlobalPlayer.player_max_hp, playerCurrentHP + turno.prata)
		GlobalPlayer.player_current_hp = playerCurrentHP
		HP_Bar_Value.value = playerCurrentHP
		HP_Text_Value.text = "%s/%s" % [playerCurrentHP, GlobalPlayer.player_max_hp]
	if not turno.is_empty():
		var mensagens := PackedStringArray()
		for metal in turno:
			mensagens.append("%s: %d" % [efeitos.NOMES[metal], turno[metal]])
		var morto := false
		if extra > 0:
			morto = enemy.reduceHP(extra)
			enemy.showLabel(extra)
		await textbox(" · ".join(mensagens))
		if morto:
			await vencer()
			return
	var damageRng = rng.randf_range(enemy.resource.damage[0], enemy.resource.damage[0])
	var damage = snapped(calc_damage(damageRng), 0.01)
	enemy_attack.play()
	damage = maxf(0, damage - int(turno.get("platina", 0)))
	enemy.switch_state("attack")
	enemy.showLabel(damage)
	player_take_damage(damage)
	await textbox(encounter.name + " attacks you! Dealing " + str(damage) + " points of damage.")
	defineAllButtons(false)

func player_take_damage(damage) -> void:
	playerCurrentHP = maxf(0, playerCurrentHP - damage)
	GlobalPlayer.player_current_hp = playerCurrentHP
	if(playerCurrentHP <= 0): 
		playerCurrentHP = 0.0
		GlobalCombat.actual_state = GlobalCombat.state.lose
		finishCombat = true
	#playerStats.get_node("HP").text = ("HP: " + str(playerCurrentHP) + "/" + str(GlobalPlayer.player_max_hp))
	HP_Text_Value.text = (str(playerCurrentHP) + "/" + str(GlobalPlayer.player_max_hp))
	HP_Bar_Value.value = playerCurrentHP
	
func calc_damage(damage) -> float:
	var variation = rng.randf_range(0.9, 1.1)
	if triedToEscape:
		variation = 1.1
		triedToEscape = false
	var finalDefense = playerCurrentDefense * GlobalCombat.defenseIncrease
	var base_damage = damage - finalDefense
	GlobalCombat.defenseIncrease = 1.0
	return max(1, round(base_damage * variation))
	
func defineAllButtons(disabled : bool) -> void:
	var buttons := $UI/Panel.find_children("*", "BaseButton", true, false)
	for button in buttons:
		button.disabled = disabled

func endCombat() -> void:
	set_process(false)
	$UI.hide()
	await get_tree().create_timer(1.0).timeout
	finished.emit()
	queue_free()
	pass
	
func textbox(text: String) -> void:
	TextBox.text = text
	panel.hide()
	TextContainer.show()
	await close_text_box
	TextContainer.hide()
	panel.show()
	

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		close_text_box.emit()
	
func leveUp() -> void:
	var old_denfese : float = GlobalPlayer.player_current_defense
	var old_damage : Array[float] = GlobalPlayer.player_damage_range
	var old_hp : float = GlobalPlayer.player_max_hp
	
	GlobalPlayer.player_level += 1
	GlobalPlayer.player_next_level = GlobalPlayer.player_base_xp_level * pow(GlobalPlayer.player_level, 1.5)
	
	await textbox("You leveled up!")
	
	GlobalPlayer.player_current_defense = GlobalPlayer.player_current_defense + (GlobalPlayer.player_level - 1)
	await textbox("Your defense increased from " + str(old_denfese) + " to " + str(GlobalPlayer.player_current_defense))

	var damage_min : float = GlobalPlayer.player_damage_range[0] + (GlobalPlayer.player_level - 1)
	var damage_max : float = GlobalPlayer.player_damage_range[1] + (GlobalPlayer.player_level - 1)
	GlobalPlayer.player_damage_range = [damage_min, damage_max]
	await textbox("Your damage range increased from " + str(old_damage[0]) + "-" + str(old_damage[1]) + " to " + str(GlobalPlayer.player_damage_range[0]) + "-" + str(GlobalPlayer.player_damage_range[1]))
	
	GlobalPlayer.player_max_hp += GlobalPlayer.player_max_hp_base + (GlobalPlayer.player_level - 1)
	await textbox("Your HP increased from " + str(old_hp) + " to " + str(GlobalPlayer.player_max_hp))
	
	GlobalPlayer.player_current_hp = GlobalPlayer.player_max_hp
