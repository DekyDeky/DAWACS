class_name EnemyResource
extends Resource

@export var name: String = "Enemy"
@export var max_health: float = 50.0
@export var speed: float = 300.0
@export var damage : Array[float] = [2.0, 5.0]
@export var damage_weight : float = 1
@export var xp_range : Array[float] = [5.0, 7.0]

@export var scale : float = 10.0
@export var attack_range_scale : Vector2 = Vector2(1.0, 1.0)

@export_group("animationsWorld")
@export var textureIdle: SpriteFrames
@export var textureMovement: SpriteFrames
@export var textureAttack: SpriteFrames
@export var textureHurt: SpriteFrames

@export_group("animationsCombat")
@export var textureIdleCombat: SpriteFrames
@export var textureAttackCombat: SpriteFrames
@export var textureHabilityCombat: SpriteFrames
@export var textureProjectileCombat: SpriteFrames
@export var textureHurtCombat: SpriteFrames

@export_group("drops")
@export var drops : Array[String]
