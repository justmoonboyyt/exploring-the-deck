extends Node
var playerStealth: int = 0
var enemies: Array = []
var enemyTransformationList: Array = []
var player: CharacterBody2D

func register_player(player_node: CharacterBody2D) -> void:
	player = player_node
	
	enemies = get_tree().get_nodes_in_group("enemies")
	
	if player.playerDidAMove.is_connected(enemyThings):
		player.playerDidAMove.disconnect(enemyThings)
		
	player.playerDidAMove.connect(enemyThings)
	print("Player successfully registered! Found " + str(enemies.size()) + " enemies.")

func enemyThings() -> void:
	enemies = get_tree().get_nodes_in_group("enemies")
	
	var all_enemies_moved: bool = true
	for enemy in enemies:
		if is_instance_valid(enemy):
			if enemy.turnCounter != enemy.turnsToMove:
				enemy.turnCounter += 1
				all_enemies_moved = false
				await get_tree().create_timer(0.25).timeout
			else:
				await get_tree().create_timer(0.125).timeout
				enemy.move()
				await get_tree().create_timer(0.125).timeout
	Main.saveEnemy()
	Main.savePlayerTopDown(player)
			
	if enemies.is_empty() or all_enemies_moved:
		if player:
			playerStealth = player.playerStealthMoves
