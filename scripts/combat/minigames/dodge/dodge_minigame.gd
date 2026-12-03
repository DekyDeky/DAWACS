extends Node
class_name DefenseMinigame

@onready var Heart : heart = $Control/Panel/Heart
@onready var timer : Timer = $CreateObjectsTimer
@onready var projectile : PackedScene = preload("res://scenes/minigames/dodge/Projectile.tscn")
@onready var DangersContainer : Node2D = $DangersContainer

@export var panel : Panel
@export var projectile_texture : Texture

signal minigameEnded

var panel_position
var limit_projectile : float
var howManyProjectiles : int

func _ready() -> void:
	#projectile_texture = preload("res://sprites/skeleton/bone.png")
	panel = $Control/Panel
	print(Heart.panel_limit)
	panel_position = panel.position
	limit_projectile = panel_position[1] + panel.size[1]
	Heart.rotation_degrees += 180.0

func _process(delta: float) -> void:
	if(howManyProjectiles >= 10):
		timer.stop()
		if DangersContainer.get_child_count() < 1:
			minigameEnded.emit()
			queue_free()

func _on_create_objects_timer_timeout() -> void:
	print("TOMA")
	var rng = RandomNumberGenerator.new()
	
	var speed = rng.randf_range(50.0, 150.0)
	print(speed)
	
	print(Heart.panel_limit)
	var x = randf_range(Heart.panel_limit[0]+100, Heart.panel_limit[1])
	
	var newProjectile = projectile.instantiate()
	newProjectile.sprite_texture = projectile_texture
	newProjectile.limit = limit_projectile
	newProjectile.panel = panel
	newProjectile.global_position = Vector2(x, panel_position[1]+50)
	newProjectile.speed = speed
	DangersContainer.add_child(newProjectile)
	
	howManyProjectiles += 1
