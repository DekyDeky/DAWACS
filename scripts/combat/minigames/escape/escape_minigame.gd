extends Node
class_name EscapeMinigame

@onready var character : Node2D = $Control/Panel/Character
@onready var timer : Timer = $SpawnObjectsTimer
@onready var projectile : PackedScene = preload("res://scenes/minigames/dodge/Projectile.tscn")
@onready var panel : Panel = $Control/Panel
@onready var obstacles_container : Node2D = $Control/Panel/ObstaclesContainer

@export var projectile_texture : SpriteFrames

var y_coords = [168, 268, 368, 468]
var x_coords = [0+160, 960]

var y_weights = PackedFloat32Array([1, 1, 1, 1])
var x_weights = PackedFloat32Array([1, 1])

var howManyProjectiles : int = 0

signal minigameEnded(win: bool)
var minigameEnd : bool = false

func _ready() -> void:
	character.failed.connect(failed)

func _process(delta: float) -> void:
	if(howManyProjectiles >= ceili(20.0 / Oficina.ritmo())):
		minigameEnd = true
		timer.stop()

	if obstacles_container.get_child_count() == 0 and minigameEnd:
		endMinigame(true)
		


func _on_spawn_objects_timer_timeout() -> void:
	var rng = RandomNumberGenerator.new()
	
	var x_generated = rng.rand_weighted(x_weights)
	
	var limit_projectile
	var direction
	var speed = rng.randf_range(50.0, 200.0)
	
	if x_generated == 0:
		limit_projectile = x_coords[1]
		direction = 1
	else:
		limit_projectile = x_coords[0]
		direction = -1
	
	var newProjectile = projectile.instantiate()
	newProjectile.sprite_texture = projectile_texture
	newProjectile.limit = limit_projectile
	newProjectile.axis = "x"
	newProjectile.direction = direction
	newProjectile.panel = panel
	newProjectile.speed = speed
	newProjectile.global_position = Vector2(x_coords[x_generated], y_coords[rng.rand_weighted(y_weights)])
	obstacles_container.add_child(newProjectile)
	
	howManyProjectiles += 1
	
func failed() -> void:
	timer.stop()
	endMinigame(false)
	
var encerrando := false

func endMinigame(win : bool) -> void:
	if encerrando:
		return
	encerrando = true
	await get_tree().create_timer(2.0).timeout
	minigameEnded.emit(win)	
	queue_free()
