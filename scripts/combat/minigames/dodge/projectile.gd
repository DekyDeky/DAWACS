extends Node2D
class_name Projectile

@export var speed : float = 50.0
@export var panel : Panel
@export var limit : float
@export var margem_fade: float = 50.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision : CollisionShape2D = $Projectile/CollisionShape2D

@export var sprite_texture: SpriteFrames

@export var axis : String = "y"
@export var direction : int = 1

var rng = RandomNumberGenerator.new()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite.sprite_frames = sprite_texture
	sprite.play("default")
	adaptar_colisao()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	var coordenates = get_global_transform_with_canvas().origin
	
	if axis == "y":
		position.y += direction * speed * delta
		if(coordenates[1] >= limit):
			queue_free()
	elif axis == "x":
		position.x += direction * speed * delta
		if (direction >0 and coordenates[0] >= limit): 
			queue_free()
		elif (direction < 0 and coordenates[0] <= limit):
			queue_free()
	sprite.rotate(delta)
	
	
	#print(get_global_transform_with_canvas().origin)
	#print(coordenates[1])
	
	#if axis == "y" and 
		
	

	# 1. Posição do objeto na tela e retângulo do painel
	var pos_tela: Vector2 = get_global_transform_with_canvas().origin
	var rect_painel: Rect2 = panel.get_global_rect()

	# 2. Calcula quanto o objeto passou para fora de cada borda
	#print(rect_painel.position.y)
	#print(pos_tela.y)
	#var fora_cima: float = rect_painel.position.y - pos_tela.y + 75
	#print(fora_cima)
	var fora_baixo: float = pos_tela.y - rect_painel.end.y + 75
	
	var fora_esquerda : float = rect_painel.position.x - pos_tela.x + 75
	var fora_direita : float = - pos_tela.x - rect_painel.end.x + 75

	# Pega a maior distância para fora (se <= 0, ainda está dentro do painel)
	var distancia_fora: float = max(0.0, 0.0, 0.0, fora_baixo, 0.0)

	# 3. Converte a distância em transparência (1.0 = visível, 0.0 = invisível)
	var alpha: float = 1.0 - clamp(distancia_fora / margem_fade, 0.0, 1.0)
	modulate.a = alpha
	

func adaptar_colisao():
	if sprite.sprite_frames:
		var tex := sprite.sprite_frames.get_frame_texture("default", 0)
		var tamanho = tex.get_size() * sprite.scale
		
		var novo_shape = RectangleShape2D.new()
		novo_shape.size = tamanho
		
		collision.shape = novo_shape
		collision.position = sprite.position
