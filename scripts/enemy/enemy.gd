extends CharacterBody2D
class_name enemy

@onready var player_node: CharacterBody2D = get_tree().get_first_node_in_group("player")
@onready var animated_sprite: AnimatedSprite2D = %sprite
@onready var visao: Node2D = %visao
@onready var visual_vision : Polygon2D = $enter_area/Polygon2D
@onready var attack_range : CollisionShape2D = $Area2D/CollisionShape2D

@onready var sfx_attacked: AudioStreamPlayer2D = $SFX/enemy_attacked
@onready var sfx_sees: AudioStreamPlayer2D = $SFX/enemy_sees
@onready var sfx_hit: AudioStreamPlayer2D = $SFX/enemy_hit

@onready var timer : Timer = $Timer

@export var ID : String
@export var resource: EnemyResource

@export var path : Path2D
@export var can_patrol : bool
@export var flip_h : bool


var nextPosition : Vector2

var states: Dictionary = {}
var active_state: StateWorld

func _ready() -> void:	
	attack_range.scale = resource.attack_range_scale
	visao.scale = resource.attack_range_scale
	visual_vision.polygon = visao.polygon
	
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
		visual_vision.rotation_degrees = 180.0
	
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
	if body == player_node:
		active_state.switch("attacking")

func _on_enter_area_body_entered(body: Node2D) -> void:
	timer.stop()
	if body == player_node and active_state != states["chasing"] and active_state != states["attacking"]:
		sfx_sees.play()
		active_state.switch("chasing")
		await sfx_sees.finished

func _on_exit_area_body_exited(body: Node2D) -> void:
	if body == player_node:
		timer.start()
			
func _on_sprite_animation_finished() -> void:
	if animated_sprite.sprite_frames == resource.textureAttack:
		if $Area2D.get_overlapping_bodies().has(player_node):
			enterCombat(false)
			await get_tree().create_timer(2.0).timeout
		else:
			active_state.switch("chasing")

var protegido_ate := 0

func apos_fuga() -> void:
	protegido_ate = Time.get_ticks_msec() + 1500
	switch_state("idle")
	await get_tree().create_timer(1.5, false).timeout
	switch_state("chasing")

func enterCombat(playerHaveAdvantage : bool):
	if GlobalCombat.enemy_world != null or Time.get_ticks_msec() < protegido_ate:
		return
	GlobalCombat.playerHaveAdvantage = playerHaveAdvantage
	GlobalCombat.encounter = resource
	GlobalCombat.enemy_world = self
	
	if(playerHaveAdvantage):
		sfx_attacked.play()
		active_state.switch("hurt")
		await sfx_attacked.finished
	else:
		sfx_hit.play()
		
	var world = get_tree().get_first_node_in_group("world")
	world.enterCombat(playerHaveAdvantage)


func _on_timer_timeout() -> void:
	if (can_patrol):
		active_state.switch("idle")
		await get_tree().create_timer(1.0).timeout
		active_state.switch("patrol")
	else: 
		active_state.switch("idle")
