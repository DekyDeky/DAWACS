extends StateWorld
class_name StateCombatHurt

func enter():
	if characterNode and characterResource and characterResource.textureHurtCombat:
		characterNode.animated_sprite.sprite_frames = characterResource.textureHurtCombat
		characterNode.animated_sprite.play()
		await characterNode.get_tree().create_timer(0.5).timeout
		switch("idle")
	
func exit():
	pass

func physics_update(delta: float) -> void:
	pass
