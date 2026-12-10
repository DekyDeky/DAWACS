extends Node

@onready var CombatContainer : Node = $CombatContainer
@onready var CombatScene : PackedScene = preload("res://scenes/combat.tscn")
@onready var EndMenu : PackedScene = preload("res://scenes/End.tscn")

@onready var main_theme : AudioStreamPlayer2D = $SFX/main_theme

var end : bool = false

func _ready() -> void:
	if not Oficina.retomada.is_empty():
		Oficina.restaurar_mundo(self)
	child_entered_tree.connect(GlobalWorld.restaurar_saques)
	for sala in get_children():
		GlobalWorld.restaurar_saques(sala)
	CombatContainer.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	main_theme.play()

func enterCombat(playerAdvantage: bool) -> void:
	print("Entrando em combate...")
	get_tree().paused = true
	var newCombatScene = CombatScene.instantiate()
	CombatContainer.add_child(newCombatScene)
	PhysicsServer2D.set_active(true)
	await newCombatScene.finished
	
	match GlobalCombat.actual_state:
		GlobalCombat.state.win:
			if(GlobalCombat.enemy_world.ID == "3"):
				end = true
			GlobalWorld.registrar_vitoria(GlobalCombat.enemy_world)
			GlobalCombat.enemy_world.queue_free()
		GlobalCombat.state.escaped:
			GlobalCombat.enemy_world.apos_fuga()
		GlobalCombat.state.lose:
			GlobalPlayer.player_current_hp = GlobalPlayer.player_max_hp
			get_tree().reload_current_scene()
			
	GlobalCombat.actual_state = GlobalCombat.state.outside
	
	GlobalCombat.enemy_world = null
	get_tree().paused = false
	
	if end:
		get_tree().change_scene_to_packed(EndMenu)
		queue_free()
