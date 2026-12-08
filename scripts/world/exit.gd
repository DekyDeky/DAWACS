extends Area2D

@export_file('*.tscn') var room_file: String
@export var exit_position : GlobalPlayer.Exit

var room
var actualRoom
var world 

func _ready() -> void:
	actualRoom = get_parent()
	world = actualRoom.get_parent()
	room = load(room_file)

func _on_body_entered(body: Node2D) -> void:
	if(body.is_in_group("player")):
		print("saindo...")
		GlobalPlayer.last_vector = body.global_position
		GlobalPlayer.last_exit = exit_position
		var newRoom = room.instantiate()
		world.add_child(newRoom)
		actualRoom.queue_free()
		
		
