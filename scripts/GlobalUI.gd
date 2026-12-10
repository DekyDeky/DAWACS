extends Node

var hover_player := AudioStreamPlayer.new()
var click_player := AudioStreamPlayer.new()

var hover_stream: AudioStream = preload("res://sfx/menu/mouse_hover.mp3")
var click_stream: AudioStream = preload("res://sfx/menu/mouse_click.mp3")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	hover_player.stream = hover_stream
	hover_player.max_polyphony = 5
	add_child(hover_player)
	
	click_player.stream = click_stream
	click_player.max_polyphony = 5
	add_child(click_player)
	
	_connect_existing_buttons(get_tree().root)
	get_tree().node_added.connect(_on_node_added)

func _connect_existing_buttons(node: Node) -> void:
	_on_node_added(node)
	for child in node.get_children():
		_connect_existing_buttons(child)

func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		if node.is_in_group("outro_som"):
			return
		
		if not node.mouse_entered.is_connected(_on_button_hover):
			node.mouse_entered.connect(_on_button_hover.bind(node))
		if not node.pressed.is_connected(_on_button_pressed):
			node.pressed.connect(_on_button_pressed)

func _on_button_hover(button: BaseButton) -> void:
	if button.disabled:
		return
	hover_player.pitch_scale = randf_range(0.95, 1.05)
	hover_player.play()

func _on_button_pressed() -> void:
	click_player.pitch_scale = randf_range(0.98, 1.02)
	click_player.play()
