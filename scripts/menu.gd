extends Control

@onready var Main : Control = $Main
@onready var Credits : Control = $Credits
@onready var Menu_Theme : AudioStreamPlayer2D = $theme
@onready var start_audio : AudioStreamPlayer2D = $start
@onready var hover_audio : AudioStreamPlayer2D = $hover

@onready var game : PackedScene = preload("res://scenes/mundo.tscn")

func _ready() -> void:
	Menu_Theme.play()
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
	$Main/buttons/exit.disabled = true
	$Main/buttons/credits.disabled = true
	$Main/buttons/play.disabled = true
	start_audio.play()
	await start_audio.finished
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_packed(game)
	queue_free()


func _on_play_mouse_entered() -> void:
	hover_audio.play()
