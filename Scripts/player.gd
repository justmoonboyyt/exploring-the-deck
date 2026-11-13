extends CharacterBody2D

const tileSize: Vector2 = Vector2(32, 32)
var spriteNodePosTween: Tween
@onready var playerSprite: Sprite2D = $playerSprite
@export var playerStealthMoves := 2
var enemies: Array = []

signal playerDidAMove

func _ready() -> void:
	await get_tree().process_frame
	enemies = get_tree().get_nodes_in_group("enemies")
	StealthHandling.playerStealth = playerStealthMoves
	StealthHandling.register_player(self)
	Main.getPlayerData(self)
	for enemy in enemies:
		if is_instance_valid(enemy):
			Main.getEnemyData(enemy)

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("moveUp") and !$up.is_colliding() and StealthHandling.playerStealth > 0:
		_move(Vector2(0, -1))
		playerSprite.rotation_degrees = 0
		StealthHandling.playerStealth -= 1
		emit_signal("playerDidAMove")
	elif Input.is_action_just_pressed("moveDown") and !$down.is_colliding() and StealthHandling.playerStealth > 0:
		_move(Vector2(0, 1))
		playerSprite.rotation_degrees = 180
		StealthHandling.playerStealth -= 1
		emit_signal("playerDidAMove")
	elif Input.is_action_just_pressed("moveLeft") and !$left.is_colliding() and StealthHandling.playerStealth > 0:
		_move(Vector2(-1, 0))
		playerSprite.rotation_degrees = -90
		StealthHandling.playerStealth -= 1
		emit_signal("playerDidAMove")
	elif Input.is_action_just_pressed("moveRight") and !$right.is_colliding() and StealthHandling.playerStealth > 0:
		_move(Vector2(1, 0))
		playerSprite.rotation_degrees = 90
		StealthHandling.playerStealth -= 1
		emit_signal("playerDidAMove")
		
func _move(dir: Vector2):
	global_position += dir * tileSize
	playerSprite.global_position -= dir * tileSize
	
	if spriteNodePosTween and spriteNodePosTween.is_valid():
		spriteNodePosTween.kill()
	
	if spriteNodePosTween:
		spriteNodePosTween.kill()
	
	spriteNodePosTween = create_tween()
	spriteNodePosTween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	spriteNodePosTween.tween_property(playerSprite, "global_position", global_position, 0.185).set_trans(Tween.TRANS_SINE)
	
func loadData(playerPosition, spriteRotation):
	playerSprite.rotation_degrees = spriteRotation
	global_position = playerPosition
