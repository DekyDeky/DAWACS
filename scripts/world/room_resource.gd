class_name RoomResource
extends Resource

@export_group("general")
@export var room_name : String = "room"
@export var level : int = 1

@export_group("rooms")
@export var back_room : PackedScene = null
@export var up_room : PackedScene = null
@export var front_room : PackedScene = null
@export var down_room : PackedScene = null
