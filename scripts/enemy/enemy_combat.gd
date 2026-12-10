extends Node2D
class_name EnemyCombat

var multiplierLabel : Resource = preload("res://scenes/minigames/multiplier.tscn")

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var lifeBar : ProgressBar = $hpBar
@onready var lifeBarLabel : Label

@export var resource: EnemyResource
@export var currentHP : float

var states: Dictionary = {}
var active_state: StateWorld

func _ready() -> void:	
	animated_sprite.scale = Vector2(resource.scale, resource.scale)
	states["idle"] = StateCombatIdle.new()
	states["attack"] = StateCombatAttacking.new()
	states["hurt"] = StateCombatHurt.new()

	for state in states.values():
		state.characterNode = $"."
		state.characterResource = GlobalCombat.encounter
		
	active_state = states["idle"]
	await active_state.enter()
	
	var enemyTexture = animated_sprite.sprite_frames.get_frame_texture(
		$AnimatedSprite2D.animation, 
		$AnimatedSprite2D.frame
	)
	
	lifeBarLabel = lifeBar.get_node("hpLabel")
	var enemySize = enemyTexture.get_size() * resource.scale
	var lifeBarHeight = enemySize[0] / 2
	lifeBar.global_position = Vector2(426, lifeBarHeight)
	currentHP = resource.max_health
	if resource:
		lifeBarLabel.text = (str(currentHP) + "/" + str(resource.max_health))
	
func switch_state(state_name: String) -> void:
	active_state = states[state_name]
	active_state.enter()

func _physics_process(delta: float) -> void:
	active_state.physics_update(delta)
	
func reduceHP(damage : float) -> bool:
	var killedIt = false
	currentHP -= damage
	
	if(currentHP <= 0):
		currentHP = 0
		killedIt = true
		
	var lifeBarProgress = (currentHP / resource.max_health) * 100
	 	
	lifeBar.value = lifeBarProgress
	lifeBarLabel.text = (str(currentHP) + "/" + str(resource.max_health))
	
	return killedIt
	
func showLabel(damage: float) -> void:
	var newMultiplierLabel = multiplierLabel.instantiate() as Label
	newMultiplierLabel.text = (str(damage))
	newMultiplierLabel.global_position = global_position + Vector2(625, 248)
	self.get_parent().call_deferred("add_child", newMultiplierLabel)
