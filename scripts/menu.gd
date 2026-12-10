extends Control

@onready var Main : Control = $Main
@onready var Credits : Control = $Credits

@onready var game : PackedScene = preload("res://scenes/mundo.tscn")

func _ready() -> void:
	Credits.hide()

func _on_credits_pressed() -> void:
	Main.hide()
	Credits.show()

func _on_back_pressed() -> void:
	Credits.hide()
	Main.show()


func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_play_pressed() -> void:
	get_tree().change_scene_to_packed(game)
	queue_free()
