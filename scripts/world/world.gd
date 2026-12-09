extends Node

@onready var CombatContainer : Node = $CombatContainer
@onready var CombatScene : PackedScene = preload("res://scenes/combat.tscn")

func _ready() -> void:
	CombatContainer.process_mode = Node.PROCESS_MODE_WHEN_PAUSED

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
			GlobalCombat.enemy_world.switch_state("chasing")
		GlobalCombat.state.lose:
			get_tree().reload_current_scene()
			
	GlobalCombat.actual_state = GlobalCombat.state.outside
		
	GlobalCombat.enemy_world = null
	get_tree().paused = false
