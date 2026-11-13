extends Node2D

@export var playerStrengthMoves := 1
@export var playerHealth := 10
@export var totalPlayerHealth := 10
@onready var healthBar = $playerHealthBar

func _ready() -> void:
	CombatHandling.playerStrength = playerStrengthMoves
	healthBar.max_value = totalPlayerHealth
	healthBar.value = playerHealth

func _process(delta: float) -> void:
	healthBar.value = playerHealth
