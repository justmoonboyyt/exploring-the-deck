extends Node2D

@onready var levelHolder = $"/root/main/levelHolder"
var currentLevel: Node = null
var enemies: Array = []
var level = 1
var enemyTransformationList = []
var playerDataList = []

func _process(_delta):
	if Input.is_action_just_pressed("changeScene"):
		if level == 2:
			changeLevel("res://Scenes/pve.tscn")
			level = 3
		else: pass

func _ready() -> void:
	changeLevel("res://Scenes/main_menu.tscn")

func changeLevel(level_path: String) -> void:
	var playerTopDown = get_tree().get_first_node_in_group("playerBody2D")
	if currentLevel != null:
		currentLevel.queue_free()
	
	var levelResource = load(level_path)
	if levelResource:
		currentLevel = levelResource.instantiate()
		levelHolder.add_child(currentLevel)
		
		var spawnNode = currentLevel.get_node_or_null("SpawnPoint")
		if spawnNode:
			playerTopDown.global_position = spawnNode.global_position

func getActiveLevelName() -> String:
	if currentLevel and currentLevel.scene_file_path:
		return currentLevel.scene_file_path.get_file()
	else:
		return "nothing found..."

func switchScene():
	if level == 3:
		changeLevel("res://Scenes/stealthScreen.tscn")
		
		
func saveEnemy() -> void:
	enemies = get_tree().get_nodes_in_group("enemies")
	enemyTransformationList.clear()
	
	for enemy in enemies:
		if is_instance_valid(enemy):
			var enemyData = {
				"enemy_name": enemy.name,
				"position": enemy.global_position,
				"rotation": enemy.enemySprite.rotation_degrees,
				"facingDir": enemy.facingDir,
				"target": enemy.targetTile,
				"hasSeenPlayer": enemy.hasSpottedPlayer
			}
			enemyTransformationList.append(enemyData)
			

func getEnemyData(targetEnemy: Node) -> void:
	for data in enemyTransformationList:
		if data["enemy_name"] == targetEnemy.name:
			targetEnemy.loadData(
				data["position"],
				data["rotation"],
				data["facingDir"],
				data["target"],
				data["hasSeenPlayer"]
			)
			break

func savePlayerTopDown(player: Node) -> void:
	playerDataList.clear()
	var playerData = {
		"position": player.global_position,
		"rotation": player.playerSprite.rotation_degrees
	}
	playerDataList.append(playerData)

func getPlayerData(player: Node) -> void:
	for data in playerDataList:
		player.loadData(
			data["position"],
			data["rotation"],
		)
		break
