extends Node2D

func _ready() -> void:	
	var player = get_tree().get_first_node_in_group("player")
	print(player.get_path())
	
	if GlobalPlayer.last_exit != null:
		if GlobalPlayer.last_exit == GlobalPlayer.Exit.right:
			print(GlobalPlayer.last_exit)
			player.global_position = Vector2(60, GlobalPlayer.last_y)
			print(player.global_position)
		if GlobalPlayer.last_exit == GlobalPlayer.Exit.left:
			player.global_position = Vector2(1050, GlobalPlayer.last_y)
			print(player.global_position)
	
	print(player.global_position)
