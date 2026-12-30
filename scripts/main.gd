extends Node3D

func _ready() -> void:
	var city := CityBuilder.new()
	add_child(city)

	var player := PlayerController.new()
	add_child(player)

	var hud := HudOverlay.new()
	hud.player = player
	player.hud_node = hud
	add_child(hud)
