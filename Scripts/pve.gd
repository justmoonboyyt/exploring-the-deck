extends Node2D

signal switch

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


func _process(delta: float) -> void:
	$CanvasLayer/strengthLabel.text = "Strength: %s" % str(CombatHandling.playerStrength)


func _on_button_pressed() -> void:
	Main.changeLevel("res://Scenes/stealthScreen.tscn")
	Main.level = 2
