extends Node2D

@export var totalEnemyHealth := 10
@export var enemyHealth := 10
@onready var healthBar = $enemyHealthBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	healthBar.max_value = totalEnemyHealth
	healthBar.value = enemyHealth

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	healthBar.value = enemyHealth
