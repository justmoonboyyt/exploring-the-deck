class_name CardData extends Resource

@export var cardName := ""
@export_enum("stealth", "combat") var type := "stealth"
@export_enum("common", "uncommon", "rare") var rarity := 0
@export_enum("none", "tile", "enemy") var target := "none"
@export var amount := 1
@export var effectId := ""
@export_multiline var description := ""
func rarityName() -> String: return ["Common", "Uncommon", "Rare"][rarity]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
