extends Node

@onready var world : Node2D = $World

@onready var encounter : EnemyResource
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

var enemy : EnemyCombat

var triedToEscape : bool = false

var rng = RandomNumberGenerator.new()

var finishCombat : bool = false

signal finished

func _ready() -> void:
	print("PAPOEP")
	encounter = GlobalCombat.encounter
	enemyDamage = encounter.damage
	
	var newEnemy = EnemyScene.instantiate() as EnemyCombat
	newEnemy.resource = encounter
	world.add_child(newEnemy)
	enemy = newEnemy
	
	if(GlobalCombat.playerHaveAdvantage):
		GlobalCombat.attackMultiplier = 0.5
	else:
		var initialDamage = snapped(rng.randf_range(enemyDamage[0], enemyDamage[1]), 0.01)
		enemy.showLabel(initialDamage)
		playerCurrentHP -= initialDamage
	
	#lifeBar.get_node("hpLabel").text = (str(teste.max_health) + "/" + str(teste.max_health))
	
	playerStats.get_node("HP").text = ("HP: " + str(playerCurrentHP) + "/" + str(GlobalPlayer.player_max_hp))
	playerStats.get_node("Defense").text = ("Defense: " + str(playerCurrentDefense))

func _process(delta: float) -> void:
	if(finishCombat):
		endCombat()

func _on_btn_attack_pressed() -> void:
	$UI.hide()
	var newMinimage = attackMinigame.instantiate() as AttackMinigame
	MinigameLayer.add_child(newMinimage)
	await newMinimage.minigameEnded
	$UI.show()
	
	var damage = round(GlobalPlayer.player_damage * GlobalCombat.attackMultiplier)
	var killedIt = enemy.reduceHP(damage)
	enemy.showLabel(damage)
	
	enemy.switch_state("hurt")
	await enemy.animated_sprite.animation_changed
	
	GlobalCombat.attackMultiplier = 0.0
	
	if ( killedIt ):
		GlobalCombat.actual_state = GlobalCombat.state.win
		finishCombat = true
		return
		
	enemy_turn()

func _on_btn_guard_pressed() -> void:
	$UI.hide()
	var newMinigame = DodgeMinigame.instantiate() as DefenseMinigame
	newMinigame.projectile_texture = encounter.textureProjectileCombat
	MinigameLayer.add_child(newMinigame)
	await newMinigame.minigameEnded
	$UI.show()
	enemy_turn()

func _on_btn_run_pressed() -> void:
	$UI.hide()
	var newMinigame = RunMinigame.instantiate() as EscapeMinigame
	newMinigame.projectile_texture = encounter.textureProjectileCombat
	MinigameLayer.add_child(newMinigame)
	var escaped = await newMinigame.minigameEnded
	if (escaped):
		GlobalCombat.actual_state = GlobalCombat.state.escaped
		finishCombat = true
	else:
		triedToEscape = true
	$UI.show()
	enemy_turn()
	
func enemy_turn() -> void:
	defineAllButtons(true)
	var damageRng = rng.randfn(enemy.resource.damage[0], enemy.resource.damage[0])
	var damage = snapped(calc_damage(damageRng), 0.01)
	enemy.switch_state("attack")
	enemy.showLabel(damage)
	player_take_damage(damage)
	defineAllButtons(false)

func player_take_damage(damage) -> void:
	playerCurrentHP -= damage
	if(playerCurrentHP <= 0): 
		playerCurrentHP = 0.0
		GlobalCombat.actual_state = GlobalCombat.state.lose
		finishCombat = true
	playerStats.get_node("HP").text = ("HP: " + str(playerCurrentHP) + "/" + str(GlobalPlayer.player_max_hp))
	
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
	$UI.hide()
	await get_tree().create_timer(2.0).timeout
	finished.emit()
	queue_free()
	pass
	
	
