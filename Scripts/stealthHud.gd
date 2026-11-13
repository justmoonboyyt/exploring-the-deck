extends CanvasLayer

func _process(delta: float) -> void:
	$Stealth.text = "Stealth: %s" % str(StealthHandling.playerStealth)
