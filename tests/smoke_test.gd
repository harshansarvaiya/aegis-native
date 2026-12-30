extends SceneTree

var _scene: Node
var _player: PlayerController
var _step := 0
var _frames := 0
var _npc_count_start := 0

func _initialize() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null, "Failed to load main.tscn")
	_scene = packed.instantiate()
	root.add_child(_scene)

func _physics_process(delta: float) -> bool:
	_frames += 1
	if _frames == 2:
		_player = root.get_tree().get_first_node_in_group("player") as PlayerController
		assert(_player != null, "Player missing")
		assert(_player.suit_phase == PlayerController.SuitPhase.ARMORED, "Starts armored")
		_npc_count_start = root.get_tree().get_nodes_in_group("npcs").size()
		assert(_npc_count_start >= 30, "NPC crowd spawned")
		_player.toggle_suit()
		assert(_player.suit_phase == PlayerController.SuitPhase.EXITING, "Exit transition started")
		_step = 1
	elif _step == 1 and _frames > 80:
		assert(_player.suit_phase == PlayerController.SuitPhase.OUT, "Finished stepping out as Tony Stark")
		assert(_player.stark.visible, "Tony Stark visible")
		_player.toggle_suit()
		assert(_player.suit_phase == PlayerController.SuitPhase.RECALLING, "Suit recall started")
		_step = 2
	elif _step == 2 and _frames > 240:
		assert(_player.suit_phase == PlayerController.SuitPhase.ARMORED, "Armor reassembled cleanly")
		assert(not _player.stark.visible and _player.titan.visible, "Armored visuals active")
		var target_npc := root.get_tree().get_first_node_in_group("npcs") as NpcHuman
		assert(target_npc != null, "NPC present for combat check")
		_player._do_blast(target_npc.global_position, 14.0, 150.0, Vector3.FORWARD)
		_step = 3
	elif _step == 3 and _frames > 255:
		var npcs_after := root.get_tree().get_nodes_in_group("npcs").size()
		assert(npcs_after < _npc_count_start, "Blast killed/ragdolled at least one NPC cleanly")
		print("GODOT_SMOKE_TEST_PASSED ", {"npcs_before": _npc_count_start, "npcs_after": npcs_after})
		_scene.queue_free()
		_step = 4
	elif _step == 4 and _frames > 260:
		quit(0)
		return true
	if _frames > 400:
		push_error("Smoke test timeout in step %d phase %d" % [_step, _player.suit_phase if _player else -1])
		quit(1)
		return true
	return false
