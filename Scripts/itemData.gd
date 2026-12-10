class_name ItemData extends Resource

@export var itemName := ""
@export var price := 3
@export var strength := 0
@export var stealth := 0
@export var agility := 0
@export var power := 0
@export var precision := 0
@export var luck := 0

func statText() -> String:
	var parts := []
	for s in ["strength", "stealth", "agility", "power", "precision", "luck"]:
		if get(s) != 0: parts.append("%s %+d" % [s.capitalize(), get(s)])
	return ", ".join(parts)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
