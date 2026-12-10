extends Node

@onready var CombatContainer : Node = $CombatContainer
@onready var CombatScene : PackedScene = preload("res://scenes/combat.tscn")

@onready var main_theme : AudioStreamPlayer2D = $SFX/main_theme

func _ready() -> void:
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
			GlobalCombat.enemy_world.queue_free()
		GlobalCombat.state.escaped:
			GlobalCombat.enemy_world.switch_state("idle")
			await get_tree().create_timer(1.5).timeout
			GlobalCombat.enemy_world.switch_state("chasing")
		GlobalCombat.state.lose:
			get_tree().reload_current_scene()
			
	GlobalCombat.actual_state = GlobalCombat.state.outside
	
	var room_name = GlobalCombat.enemy_world.get_parent().get_parent().name
	
	if not GlobalWorld.enemies_killed.has(room_name):
		GlobalWorld.enemies_killed[room_name] = []
		
	GlobalWorld.enemies_killed[room_name].append(GlobalCombat.enemy_world.ID)
	
	print(GlobalWorld.enemies_killed)
		
	GlobalCombat.enemy_world = null
	get_tree().paused = false
