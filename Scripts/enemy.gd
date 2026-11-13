extends CharacterBody2D

@onready var tileMap: TileMapLayer = $"../TileMapLayer"
@export var viewRadius: int = 5
@export var fovDegrees: float = 90.0
@export var usesNodeRotation: bool = false
@export var wallTerrainSet: int = 0
@export var Terrain: int = 0
@export var floorTerrainSet: int = 1

@export var visualPathLine: Line2D
@export var combatRange: Area2D

@export var facingDir: Vector2 = Vector2.UP
var visibleTiles: Array[Vector2i] = []
var showDebugCone: bool = false
var comboWasActive: bool = false
var playerGridPos: Vector2i
var player: CharacterBody2D
var turnsToMove: int = 1
var pathfindingGrid: AStarGrid2D = AStarGrid2D.new()
var pathToGoal: Array[Vector2i] = [] 
var turnCounter: int = 1
const TILE_SIZE = 32
var playerInSight: bool = false
var hasSpottedPlayer: bool
@onready var enemySprite = $Sprite2D
var yourTurn := false
var spriteNodePosTween: Tween
@onready var currentTile = tileMap.local_to_map(global_position)
var targetTile
var currentPos: Vector2

func _ready() -> void:
	player = get_tree().get_first_node_in_group("playerBody2D")

	if visualPathLine:
		visualPathLine.visible = false
		visualPathLine.top_level = true 
	
	if combatRange:
		combatRange.visible = false

	pathfindingGrid.region = tileMap.get_used_rect()
	pathfindingGrid.cell_size = Vector2(TILE_SIZE, TILE_SIZE)
	pathfindingGrid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	pathfindingGrid.update()

	for cell in tileMap.get_used_cells():
		if isTileAWall(cell):
			pathfindingGrid.set_point_solid(cell, true)

func moveCalcuations():
	calculateVisionCone()
	checkPlayerDetection()
	
	if playerInSight:
		hasSpottedPlayer = true
		
	currentTile = tileMap.local_to_map(global_position)
	
	if hasSpottedPlayer:
		targetTile = tileMap.local_to_map(player.global_position)
		setGoal(currentTile, targetTile)
	else:
		var rng = RandomNumberGenerator.new()
		var direction = rng.randi_range(1, 4)
		targetTile = currentTile
		
		match direction:
			1: targetTile.y -= 1 # Up
			2: targetTile.y += 1 # Down
			3: targetTile.x -= 1 # Left
			4: targetTile.x += 1 # Right
			
		if pathfindingGrid.is_in_bounds(targetTile.x, targetTile.y):
			if not isTileAWall(targetTile) and not pathfindingGrid.is_point_solid(targetTile):
				setGoal(currentTile, targetTile)
			else:
				pathToGoal.clear() 

func setGoal(start_tile: Vector2i, target_tile: Vector2i):
	var start_was_solid = pathfindingGrid.is_point_solid(start_tile)
	var target_was_solid = pathfindingGrid.is_point_solid(target_tile)
	
	pathfindingGrid.set_point_solid(start_tile, false)
	pathfindingGrid.set_point_solid(target_tile, false)
	
	var calculatedPath = pathfindingGrid.get_id_path(start_tile, target_tile)
	
	pathfindingGrid.set_point_solid(start_tile, start_was_solid)
	pathfindingGrid.set_point_solid(target_tile, target_was_solid)
	
	if calculatedPath.is_empty() or calculatedPath.size() < 2:
		pathToGoal.clear()
		if visualPathLine:
			visualPathLine.points = []
		return 
		
	pathToGoal = calculatedPath
		
	var globalPath: Array[Vector2] = []
	for point in pathToGoal:
		globalPath.append(tileMap.map_to_local(point))
	if visualPathLine:
		visualPathLine.points = globalPath

func move():
	# 1. Update vision and build the path array
	moveCalcuations()

	if pathToGoal.size() > 1:
		pathToGoal.remove_at(0)
		
	if pathToGoal.is_empty():
		return
		
	targetTile = pathToGoal[0]
	var goToPos: Vector2 = tileMap.map_to_local(targetTile)
	
	currentTile = tileMap.local_to_map(global_position)
	var step_dir: Vector2i = targetTile - currentTile
	
	$up.force_raycast_update()
	$down.force_raycast_update()
	$left.force_raycast_update()
	$right.force_raycast_update()
	
	var ray_is_colliding: bool = false
	if step_dir == Vector2i(0, -1) and $up.is_colliding():
		ray_is_colliding = true
	elif step_dir == Vector2i(0, 1) and $down.is_colliding():
		ray_is_colliding = true
	elif step_dir == Vector2i(-1, 0) and $left.is_colliding():
		ray_is_colliding = true
	elif step_dir == Vector2i(1, 0) and $right.is_colliding():
		ray_is_colliding = true

	if isTileAWall(targetTile) or pathfindingGrid.is_point_solid(targetTile) or ray_is_colliding:
		pathToGoal.clear()
		if visualPathLine:
			visualPathLine.points = []
		return
		
	var oldTile: Vector2i = tileMap.local_to_map(global_position)
	pathfindingGrid.set_point_solid(oldTile, false)
	
	currentPos = global_position
	var direction = (goToPos - currentPos).normalized()
	if direction.x > 0:
		enemySprite.rotation_degrees = 90
		facingDir = Vector2.RIGHT
	elif direction.x < 0:
		enemySprite.rotation_degrees = -90
		facingDir = Vector2.LEFT
	elif direction.y > 0:
		enemySprite.rotation_degrees = 180
		facingDir = Vector2.DOWN
	elif direction.y < 0:
		enemySprite.rotation_degrees = 0
		facingDir = Vector2.UP
		
	global_position = goToPos
	
	enemySprite.global_position = currentPos
	if spriteNodePosTween and spriteNodePosTween.is_valid():
		spriteNodePosTween.kill()
	
	spriteNodePosTween = create_tween()
	spriteNodePosTween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	spriteNodePosTween.tween_property(enemySprite, "global_position", global_position, 0.185).set_trans(Tween.TRANS_SINE)
	
	var newTile: Vector2i = tileMap.local_to_map(global_position)
	pathfindingGrid.set_point_solid(newTile, true)
	
	var updatedGlobalPath: Array[Vector2] = []
	for point in pathToGoal:
		updatedGlobalPath.append(tileMap.map_to_local(point))
	if visualPathLine:
		visualPathLine.points = updatedGlobalPath
	
	turnCounter = 1

func _process(_delta):
	calculateVisionCone()
	checkPlayerDetection()
	
	if StealthHandling.playerStealth > turnsToMove:
		turnsToMove = StealthHandling.playerStealth
		
	var comboIsActive: bool = Input.is_key_pressed(KEY_F5) and Input.is_key_pressed(KEY_H)
	if comboIsActive and not comboWasActive:
		showDebugCone = !showDebugCone
		
		if visualPathLine:
			visualPathLine.visible = showDebugCone
			
		if combatRange:
			combatRange.visible = showDebugCone
			
		queue_redraw()
	comboWasActive = comboIsActive
	
	if showDebugCone:
		queue_redraw()

func _draw():
	if not showDebugCone:
		return
	var localtileSize = Vector2(tileMap.tile_set.tile_size)
	var halfTile: Vector2 = localtileSize / 2.0
	for tilePos in visibleTiles:
		var worldCenter: Vector2 = tileMap.map_to_local(tilePos)
		var localCenter: Vector2 = to_local(worldCenter)
		draw_rect(Rect2(localCenter - halfTile, localtileSize), Color(1.0, 0.0, 0.11, 0.447))

func calculateVisionCone():
	visibleTiles.clear()
	var enemyGridPos = tileMap.local_to_map(global_position)
	var enemyLocalPos = tileMap.map_to_local(enemyGridPos)
	var enemyForward: Vector2
	if usesNodeRotation:
		enemyForward = Vector2.UP.rotated(global_rotation - tileMap.global_rotation)
	else:
		enemyForward = facingDir.normalized()
		
	var tSize: Vector2 = Vector2(tileMap.tile_set.tile_size)
	var halfTile: Vector2 = tSize / 2.0
	var halfFov: float = fovDegrees / 2.0
	
	for x in range(-viewRadius, viewRadius + 1):
		for y in range(-viewRadius, viewRadius + 1):
			var targetGridPos = enemyGridPos + Vector2i(x, y)
			if targetGridPos == enemyGridPos:
				continue
			var targetCenter: Vector2 = tileMap.map_to_local(targetGridPos)
			var distInTiles: float = enemyLocalPos.distance_to(targetCenter) / tSize.x
			if distInTiles > viewRadius:
				continue
			var pointsToCheck: Array[Vector2] = [
				targetCenter,
				targetCenter + Vector2(-halfTile.x, -halfTile.y),
				targetCenter + Vector2(halfTile.x, -halfTile.y),
				targetCenter + Vector2(-halfTile.x, halfTile.y),
				targetCenter + Vector2(halfTile.x, halfTile.y),
			]
			var inCone := false
			for p in pointsToCheck:
				var toPoint: Vector2 = (p - enemyLocalPos)
				if toPoint.length() < 0.001:
					continue
				var angleDiff: float = abs(rad_to_deg(enemyForward.angle_to(toPoint)))
				if angleDiff <= halfFov:
					inCone = true
					break
			if not inCone:
				continue
			if hasLineOfSight(enemyGridPos, targetGridPos):
				visibleTiles.append(targetGridPos)

func hasLineOfSight(start: Vector2i, end: Vector2i) -> bool:
	var points := getGridLine(start, end)
	for i in range(1, points.size() - 1):
		if isTileAWall(points[i]):
			return false
	return true

func isTileAWall(grid_pos: Vector2i) -> bool:
	var tileData = tileMap.get_cell_tile_data(grid_pos)
	if tileData == null:
		return false
	return tileData.get_terrain_set() == wallTerrainSet and tileData.get_terrain() == Terrain

func getGridLine(start: Vector2i, end: Vector2i) -> Array[Vector2i]:
	var points: Array[Vector2i] = []
	var x0 := start.x
	var y0 := start.y
	var x1 := end.x
	var y1 := end.y
	var dx: int = abs(x1 - x0)
	var dy: int = abs(y1 - y0)
	var sx: int = 1 if x0 < x1 else -1
	var sy: int = 1 if y0 < y1 else -1
	var err: int = dx - dy
	var x: int = x0
	var y: int = y0
	while true:
		points.append(Vector2i(x, y))
		if x == x1 and y == y1:
			break
		var e2: int = err * 2
		var stepped_x: bool = false
		var stepped_y: bool = false
		if e2 > -dy:
			err -= dy
			x += sx
			stepped_x = true
		if e2 < dx:
			err += dx
			y += sy
			stepped_y = true
		if stepped_x and stepped_y:
			points.append(Vector2i(x - sx, y))
			points.append(Vector2i(x, y - sy))
	return points

func checkPlayerDetection() -> bool:
	if player:
		playerGridPos = tileMap.local_to_map(player.global_position)
		if playerGridPos in visibleTiles:
			playerInSight = true
			return true
	playerInSight = false
	return false
	
func loadData(enemyPosition: Vector2, rotationDegrees: float, savedFacingDir: Vector2, target, seenPlayer: bool) -> void:
	var spawnTile: Vector2i = tileMap.local_to_map(global_position)
	if pathfindingGrid.is_in_bounds(spawnTile.x, spawnTile.y):
		pathfindingGrid.set_point_solid(spawnTile, false)
		
	global_position = enemyPosition
	enemySprite.rotation_degrees = rotationDegrees
	facingDir = savedFacingDir
	hasSpottedPlayer = seenPlayer
	
	currentTile = tileMap.local_to_map(global_position)
	if pathfindingGrid.is_in_bounds(currentTile.x, currentTile.y):
		pathfindingGrid.set_point_solid(currentTile, true)
	
	if target != null:
		targetTile = target
		setGoal(currentTile, targetTile)
	moveCalcuations()
