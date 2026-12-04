extends Node2D

@onready var CombatContainer : Node = $CombatContainer
@onready var CombatScene : PackedScene = preload("res://scenes/combat.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	CombatContainer.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	pass # Replace with function body.


func enterCombat(playerAdvantage: bool) -> void:
	print("Entrando em combate...")
	get_tree().paused = true
	await get_tree().create_timer(1.0).timeout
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
