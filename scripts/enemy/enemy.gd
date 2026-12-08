extends CharacterBody2D
class_name enemy

@onready var player_node: CharacterBody2D = get_tree().get_first_node_in_group("player")
@onready var animated_sprite: AnimatedSprite2D = %sprite
@onready var visao: Node2D = %visao
@onready var attack: Node2D = $Ataque

@export var resource: EnemyResource

@export var path : Path2D
@export var can_patrol : bool
@export var flip_h : bool

var nextPosition : Vector2

var states: Dictionary = {}
var active_state: StateWorld

func _ready() -> void:	
	states["idle"] = StateIdle.new()
	states["chasing"] = StateChasing.new()
	states["attacking"] = StateAttacking.new()
	states["hurt"] = StateHurt.new()
	states["patrol"] = StatePatrol.new()
	
	for state in states.values():
		state.character = self
		state.characterResource = resource
		
	if(flip_h):
		animated_sprite.flip_h = false
		visao.rotation_degrees = 180.0
		attack.rotation_degrees = 180.0
	
	if(can_patrol):
		active_state = states["patrol"]
	else:
		active_state = states["idle"]
	
	active_state.enter()

	
func switch_state(state_name: String) -> void:
	active_state = states[state_name]

func _physics_process(delta: float) -> void:
	active_state.physics_update(delta)

func _on_area_2d_body_entered(body: Node2D) -> void:
	print("Tomê-le")
	if body == player_node:
		active_state.switch("attacking")

func _on_enter_area_body_entered(body: Node2D) -> void:
	if body == player_node:
		active_state.switch("chasing")

func _on_exit_area_body_exited(body: Node2D) -> void:
	print("Cadê?")
	if body == player_node:
		if (can_patrol):
			active_state.switch("idle")
			await get_tree().create_timer(1.0).timeout
			active_state.switch("patrol")
		else: 
			active_state.switch("idle")
			
func _on_sprite_animation_finished() -> void:
	if animated_sprite.sprite_frames == resource.textureAttack:
		if $Ataque.get_overlapping_bodies().has(player_node):
			enterCombat(false)
			await get_tree().create_timer(2.0).timeout
		active_state.switch("chasing")

func enterCombat(playerHaveAdvantage : bool):
	GlobalCombat.encounter = resource
	GlobalCombat.enemy_world = self
	
	if(playerHaveAdvantage):
		active_state.switch("hurt")
		GlobalCombat.playerHaveAdvantage = true
		
	var world = get_tree().get_first_node_in_group("world")
	world.enterCombat(playerHaveAdvantage)

	#get_tree().change_scene_to_file("res://scenes/combat.tscn")
	
		
