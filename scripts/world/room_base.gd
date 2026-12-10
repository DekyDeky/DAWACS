extends Node2D

@onready var enemies = $Enemies

@export var room_name = "room"

func _ready() -> void:	
	var player = get_tree().get_first_node_in_group("player")
	
	print(room_name)
	if GlobalWorld.enemies_killed.has(room_name):
		for ID in GlobalWorld.enemies_killed[room_name]:
			print(ID)
			for enemy : enemy in enemies.get_children():
				if GlobalWorld.id_inimigo(enemy, self) == ID:
					enemy.queue_free()

	if GlobalPlayer.last_exit != null:
		if GlobalPlayer.last_exit == GlobalPlayer.Exit.right:
			player.global_position = Vector2(60, GlobalPlayer.last_y)
		if GlobalPlayer.last_exit == GlobalPlayer.Exit.left:
			player.global_position = Vector2(1050, GlobalPlayer.last_y)
		if GlobalPlayer.last_exit == GlobalPlayer.Exit.down:
			player.global_position = Vector2(GlobalPlayer.last_x, 150)
		if GlobalPlayer.last_exit == GlobalPlayer.Exit.up:
			player.global_position = Vector2(GlobalPlayer.last_x, 550)
