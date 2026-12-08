extends Node2D

var multiplierLabel : Resource = preload("res://scenes/minigames/multiplier.tscn")
var acertouCentro : bool = false

@onready var sprite : AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	sprite.play("default")

func _on_target_collision_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("ui_mouse_fire"):
		print("Clicou")
		showLabel(GlobalCombat.attackMultiplier)
		hitTarget()
		sprite.play("breaking")
		await sprite.animation_finished
		queue_free()
		


func _on_center_collision_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("ui_mouse_fire"):
		acertouCentro = true	

func hitTarget() -> void:
	if acertouCentro:
		GlobalCombat.attackMultiplier += 0.2
	else:
		GlobalCombat.attackMultiplier += 0.1
		
	

func showLabel(multipler: float) -> void:
	var newMultiplierLabel = multiplierLabel.instantiate() as Label
	newMultiplierLabel.text = ("x " + str(multipler))
	newMultiplierLabel.global_position = global_position + Vector2(13, -62)
	self.get_parent().call_deferred("add_child", newMultiplierLabel)
	
func _on_timer_timeout() -> void:
	queue_free()
