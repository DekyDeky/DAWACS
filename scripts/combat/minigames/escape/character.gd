extends Node2D
class_name character_escape

@onready var collision : CollisionShape2D = $Area2D/CollisionShape2D
@onready var sprite : AnimatedSprite2D = $AnimatedSprite2D

var collision_half_size : float

signal failed

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite.play("default")
	collision_half_size = collision.shape.get_rect().size.y / 2
	position = Vector2(480, 68 + 50)

	
func _input(event):
	if event.is_action_pressed("ui_down") and position.y <= 318:
		position.y += 100
		
	if event.is_action_pressed("ui_up") and position.y >= 218:
		position.y -= 100
		pass


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("projectile"):
		failed.emit()
		get_tree().call_group("projectile", "queue_free")
		print("FUDEU DE VEZ")
