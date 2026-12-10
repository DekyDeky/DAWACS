extends Node2D

var multiplierLabel : Resource = preload("res://scenes/minigames/multiplier.tscn")
var acertouCentro : bool = false

@onready var sprite : AnimatedSprite2D = $AnimatedSprite2D
@onready var sfx_center : AudioStreamPlayer2D = $SFX/target_center
@onready var sfx_hit : AudioStreamPlayer2D = $SFX/target_hit
@onready var timer : Timer = $Timer

var destroyed : bool = false

func _ready() -> void:
	sprite.play("default")
	sprite.speed_scale = 1.0 / Oficina.ritmo()
	timer.start(timer.wait_time * Oficina.ritmo())

func _on_target_collision_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("ui_mouse_fire") and not destroyed:
		destroyed = true
		timer.stop()
		showLabel(GlobalCombat.attackMultiplier)
		sprite.play("breaking")
		await hitTarget()
		queue_free()
		


func _on_center_collision_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("ui_mouse_fire"):
		acertouCentro = true	

func hitTarget() -> void:
	if acertouCentro:
		GlobalCombat.attackMultiplier += 0.2
		sfx_center.play()
		await sfx_center.finished
	else:
		GlobalCombat.attackMultiplier += 0.1
		sfx_hit.play()
		await sfx_hit.finished
		
	

func showLabel(multipler: float) -> void:
	var newMultiplierLabel = multiplierLabel.instantiate() as Label
	newMultiplierLabel.text = ("x " + str(multipler))
	newMultiplierLabel.global_position = global_position + Vector2(13, -62)
	self.get_parent().call_deferred("add_child", newMultiplierLabel)
	
func _on_timer_timeout() -> void:
	queue_free()
