extends StateWorld
class_name StatePatrol

var nextPosition : Vector2

func enter():
	if character.resource and character.resource.textureMovement:
		character.animated_sprite.sprite_frames = character.resource.textureMovement
		character.animated_sprite.play()
	
func exit():
	pass
	
func physics_update(delta: float) -> void:
	if not nextPosition:
		nextPosition = _get_closest_point()
		
	if character.global_position.distance_to(nextPosition) < 5:
		nextPosition = _get_next_point()
		
	var direction = character.global_position.direction_to(nextPosition)
	character.velocity = direction * (characterResource.speed - 200.0)
	
	if direction.x < 0: character.animated_sprite.flip_h = false
	elif direction.x > 0: character.animated_sprite.flip_h = true
	character.visao.rotation = character.velocity.angle()
	character.attack.rotation = character.velocity.angle()
		
	character.move_and_slide()
	
func _get_closest_point() -> Vector2:
	var closestPoint: Vector2
	
	for index in character.path.curve.point_count:
		var currentPosition = character.path.curve.get_point_position(index)
		var distanceClosest = character.global_position.distance_to(closestPoint)
		var distance = character.global_position.distance_to(currentPosition)
		
		if not closestPoint or distance < distanceClosest:
			closestPoint = currentPosition
		
	return closestPoint
	
func _get_next_point():
	var index = _get_current_point_index(nextPosition)
	
	index += 1
	
	if index >= character.path.curve.point_count:
		index = 0
		
	print(index)
		
	return character.path.curve.get_point_position(index)
	
func _get_current_point_index(point: Vector2):
	for index in character.path.curve.point_count:
		if character.path.curve.get_point_position(index) == point:
			return index
			
