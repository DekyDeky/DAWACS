extends Node2D
class_name heart

@onready var panel: Panel = get_parent()
@onready var collision : CollisionShape2D = $heart_area/heart_collision
@onready var collision_size: float
@onready var vp_size : Vector2 = get_viewport().get_visible_rect().size
@export var speed: float = 300.0
@export var time_to_shoot : float = 0.5

@onready var bulletObj : PackedScene = preload("res://scenes/minigames/dodge/bullet.tscn")

@export var panel_limit : Array[float]
@export var can_shoot: bool = true
@export var can_walk_y : bool = false

func _ready() -> void:
	collision_size = collision.shape.get_rect().size.x
	panel_limit = [0 + collision_size, panel.size[0] - collision_size]
	$AnimatedSprite2D.play("default")
	

func _process(delta: float) -> void:
	var direction := Input.get_axis("ui_left", "ui_right")
	
	# Move apenas no eixo horizontal (X)
	position.x += direction * speed * delta
	position.x = clamp(position.x, panel_limit[0]+collision_size / 2, panel_limit[1])
	#print(position)
	#print(get_global_transform_with_canvas().origin)
	
func _input(event):
	if event.is_action_pressed("ui_shoot") and can_shoot:
		can_shoot = false
		print("Apertando")
		var selfPosition = get_global_transform_with_canvas().origin
		var newBullet = bulletObj.instantiate()
		newBullet.limit = (vp_size[1] - panel.size[1]) / 2
		newBullet.global_position = Vector2(selfPosition[0] - 96, selfPosition[1] - 75)
		newBullet.panel = panel 
		add_sibling(newBullet)
		
		await get_tree().create_timer(time_to_shoot).timeout
		can_shoot = true
	


		
	
	
