extends StateWorld
class_name StateCombatAttacking

func enter():
	if characterNode and characterResource and characterResource.textureAttackCombat:
			characterNode.animated_sprite.sprite_frames = characterResource.textureAttackCombat
			characterNode.animated_sprite.play()
	await characterNode.animated_sprite.animation_finished
	switch("idle")
	
func exit():
	pass

func physics_update(delta: float) -> void:
	pass
