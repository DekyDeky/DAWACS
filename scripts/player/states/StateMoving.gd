extends StateWorld
class_name StatePlayerMoving

func enter():
	if character.character_sprites:
		character.character_sprites.play("walking")
		character.sfx_walk.play()
	
func exit():
	character.sfx_walk.stop()
	pass

func physics_update(delta: float) -> void:
	character.velocity = character.character_direction * character.movement_speed
	character.attackArea.rotation = character.velocity.angle()
	character.move_and_slide()

	
	if character.character_direction == Vector2.ZERO:
		switch("idle")
