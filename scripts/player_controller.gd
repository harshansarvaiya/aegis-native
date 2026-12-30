extends CharacterBody3D
class_name PlayerController

enum SuitPhase { ARMORED, EXITING, OUT, RECALLING, ASSEMBLING }

var suit_phase: SuitPhase = SuitPhase.ARMORED
var phase_t := 0.0
var flying := false
var boosting := false
var health := 100.0
var max_health := 100.0
var dead := false

var cam_yaw := 0.0
var cam_pitch := -0.14
var stark_yaw := 0.0
var _suit_cam := 0.0
var _peak_vy := 0.0
var _punch_t := 0.0
var _punch_side := 1
var _fire_cd := 0.0
var _beam_held := false
var _exit_origin := Vector3.ZERO
var _exit_goal := Vector3.ZERO

var titan: TitanRig
var stark: StarkRig
var proxy: SuitProxy
var spring_arm: SpringArm3D
var cam: Camera3D
var reactor_light: OmniLight3D
var beam_mesh: MeshInstance3D
var hud_node: HudOverlay

func _ready() -> void:
	add_to_group("player")
	position = Vector3(0.0, 0.2, 42.0)

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.38
	cap.height = 1.82
	col.shape = cap
	col.position = Vector3(0.0, 0.91, 0.0)
	add_child(col)

	titan = TitanRig.new()
	add_child(titan)

	stark = StarkRig.new()
	stark.visible = false
	add_child(stark)

	reactor_light = OmniLight3D.new()
	reactor_light.light_color = Color(0.28, 0.90, 1.0)
	reactor_light.light_energy = 2.0
	reactor_light.omni_range = 11.0
	reactor_light.position = Vector3(0.0, 1.25, -0.25)
	add_child(reactor_light)

	spring_arm = SpringArm3D.new()
	spring_arm.position = Vector3(0.0, 1.48, 0.0)
	spring_arm.spring_length = 4.2
	spring_arm.collision_mask = 1
	add_child(spring_arm)

	cam = Camera3D.new()
	cam.current = true
	cam.fov = 62.0
	spring_arm.add_child(cam)

	beam_mesh = MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.055
	bm.bottom_radius = 0.055
	bm.height = 1.0
	beam_mesh.mesh = bm
	beam_mesh.material_override = PbrLibrary.create_armor_material(Color(0.65, 0.96, 1.0), 0.1, 0.1, Color(0.32, 0.94, 1.0), 6.5)
	beam_mesh.visible = false
	get_parent().call_deferred("add_child", beam_mesh)

	if not DisplayServer.get_name().contains("headless"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func is_human_mode() -> bool:
	return suit_phase in [SuitPhase.EXITING, SuitPhase.OUT, SuitPhase.RECALLING]

func get_stance_label() -> String:
	match suit_phase:
		SuitPhase.EXITING: return "EXITING SUIT"
		SuitPhase.OUT:
			if not is_on_floor(): return "FREE FALL"
			var spd := Vector2(velocity.x, velocity.z).length()
			return "SPRINT" if (boosting and spd > 4.5) else ("WALK" if spd > 0.4 else "TONY STARK")
		SuitPhase.RECALLING: return "RECALLING SUIT"
		SuitPhase.ASSEMBLING: return "LOCKING ON"
		_:
			if flying: return "BOOST" if boosting else ("FLIGHT" if velocity.length() > 3.0 else "HOVER")
			return "GROUND"

func get_suit_range_m() -> float:
	if proxy and is_instance_valid(proxy):
		return global_position.distance_to(proxy.global_position)
	return 0.0

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cam_yaw -= ev.relative.x * 0.0024
		cam_pitch = clampf(cam_pitch - ev.relative.y * 0.0022, -1.38, 1.35)
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.keycode:
			KEY_ESCAPE:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
			KEY_Y:
				toggle_suit()
			KEY_F:
				if not is_human_mode() and suit_phase == SuitPhase.ARMORED:
					flying = not flying
					if flying and is_on_floor():
						velocity.y = 8.0
			KEY_Q:
				if suit_phase == SuitPhase.ARMORED:
					_do_blast(global_position, 18.0, 120.0, Vector3.UP)
			KEY_J:
				_do_melee()
			KEY_L:
				_do_dodge()
			KEY_N:
				for c in get_tree().get_nodes_in_group("city_builder"):
					if c is CityBuilder: c.toggle_lighting()
			KEY_F4:
				for c in get_tree().get_nodes_in_group("city_builder"):
					if c is CityBuilder: c.toggle_ultra_gi()
			KEY_R:
				get_tree().reload_current_scene()
	elif ev is InputEventMouseButton:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and ev.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return
		if ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
			if suit_phase == SuitPhase.ARMORED:
				_fire_ray_shot(220.0, 3.8, 65.0)
		elif ev.button_index == MOUSE_BUTTON_RIGHT:
			_beam_held = ev.pressed and suit_phase == SuitPhase.ARMORED

func toggle_suit() -> void:
	if dead:
		return
	if suit_phase == SuitPhase.ARMORED:
		flying = false
		boosting = false
		_beam_held = false
		_exit_origin = global_position
		var fwd := Vector3(-sin(cam_yaw), 0.0, -cos(cam_yaw)).normalized()
		_exit_goal = _exit_origin + fwd * 1.25
		stark_yaw = cam_yaw

		proxy = SuitProxy.new()
		proxy.position = _exit_origin
		proxy.rotation.y = cam_yaw
		get_parent().add_child(proxy)
		proxy.set_open_t(2.35)

		titan.visible = false
		stark.visible = true
		stark.rotation.y = stark_yaw
		suit_phase = SuitPhase.EXITING
		phase_t = 0.0
	elif suit_phase == SuitPhase.OUT and proxy and is_instance_valid(proxy):
		suit_phase = SuitPhase.RECALLING
		phase_t = 0.0
		proxy.set_thrusters(true)

func _do_melee() -> void:
	if dead or _punch_t > 0.0:
		return
	_punch_t = 0.36
	_punch_side = -_punch_side
	stark_yaw = cam_yaw
	var dmg := 62.0 if suit_phase == SuitPhase.ARMORED else 28.0
	var rad := 2.4 if suit_phase == SuitPhase.ARMORED else 1.7
	var fwd := Vector3(-sin(cam_yaw), 0.0, -cos(cam_yaw))
	_do_blast(global_position + Vector3(0.0, 1.0, 0.0) + fwd * 1.2, rad, dmg, fwd)

func _do_dodge() -> void:
	if dead:
		return
	var right := Vector3(cos(cam_yaw), 0.0, -sin(cam_yaw))
	var spd := 12.0 if suit_phase == SuitPhase.ARMORED else 7.2
	velocity += right * (-spd if Input.is_key_pressed(KEY_A) else spd)
	if is_on_floor():
		velocity.y = 2.6

func _fire_ray_shot(max_dist: float, radius: float, dmg: float) -> void:
	var dir := -cam.global_transform.basis.z
	var start := cam.global_position + dir * 1.8
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(start, start + dir * max_dist)
	q.exclude = [get_rid()]
	var hit := space.intersect_ray(q)
	var end_pt := hit["position"] if not hit.is_empty() else (start + dir * max_dist)

	var chest_pos := global_position + Vector3(0.0, 1.32, 0.0)
	var span := maxf(0.1, chest_pos.distance_to(end_pt))
	if beam_mesh.is_inside_tree():
		beam_mesh.visible = true
		beam_mesh.position = chest_pos.lerp(end_pt, 0.5)
		if end_pt.distance_squared_to(chest_pos) > 0.05:
			beam_mesh.look_at(end_pt, Vector3.UP)
			beam_mesh.rotate_object_local(Vector3.RIGHT, PI * 0.5)
		beam_mesh.scale = Vector3(1.5 if _beam_held else 0.9, span, 1.5 if _beam_held else 0.9)

	_do_blast(end_pt, radius, dmg, dir)

func _do_blast(origin: Vector3, radius: float, dmg: float, dir: Vector3) -> void:
	for npc in get_tree().get_nodes_in_group("npcs"):
		if npc is NpcHuman:
			npc.apply_impact(origin, radius, dmg, dir)
	for city in get_tree().get_nodes_in_group("city_builder"):
		if city is CityBuilder:
			city.apply_blast(origin, radius, dmg, dir)

func _update_suit_transitions(dt: float) -> void:
	if suit_phase == SuitPhase.EXITING:
		phase_t += dt
		var frac := clampf(phase_t / 0.95, 0.0, 1.0)
		var open_t := (2.35 - (frac / 0.45) * 1.97) if frac < 0.45 else (0.38 + ((frac - 0.45) / 0.55) * 0.80)
		if proxy and is_instance_valid(proxy):
			proxy.set_open_t(open_t)
		if is_on_floor():
			global_position = _exit_origin.lerp(_exit_goal, smoothstep(0.16, 0.84, frac))
		if frac >= 1.0:
			suit_phase = SuitPhase.OUT
			phase_t = 0.0
	elif suit_phase == SuitPhase.RECALLING and proxy and is_instance_valid(proxy):
		phase_t += dt
		var tgt := global_position + Vector3(0.0, 1.35 if phase_t < 0.36 else 0.0, 0.0)
		var gap := proxy.global_position.distance_to(tgt)
		proxy.set_open_t(0.38)
		if phase_t >= 0.40 and gap < 1.1:
			suit_phase = SuitPhase.ASSEMBLING
			phase_t = 0.38
			proxy.position = global_position
		else:
			var step_spd := clampf(gap * 7.2 + 24.0, 24.0, 165.0)
			var dir := (tgt - proxy.global_position).normalized()
			proxy.position += dir * minf(gap, step_spd * dt)
			if Vector2(dir.x, dir.z).length_squared() > 0.01:
				proxy.rotation.y = lerp_angle(proxy.rotation.y, atan2(-dir.x, -dir.z), 12.0 * dt)
	elif suit_phase == SuitPhase.ASSEMBLING and proxy and is_instance_valid(proxy):
		phase_t += dt * 1.48
		if not is_on_floor():
			velocity.y = maxf(velocity.y, -1.5) # Mid-air suit rescue catch!
		proxy.position = global_position
		proxy.rotation.y = cam_yaw
		stark_yaw = cam_yaw
		stark.visible = phase_t < 2.02
		proxy.set_open_t(phase_t)
		if phase_t >= TitanRig.ASSEMBLY_DURATION:
			proxy.queue_free()
			proxy = null
			stark.visible = false
			titan.visible = true
			suit_phase = SuitPhase.ARMORED
			flying = not is_on_floor()

func _physics_process(dt: float) -> void:
	if _fire_cd > 0.0:
		_fire_cd -= dt
	if not _beam_held and _fire_cd <= 0.0:
		beam_mesh.visible = false
	if _beam_held and _fire_cd <= 0.0:
		_fire_cd = 0.075
		_fire_ray_shot(240.0, 4.4, 34.0)

	_punch_t = maxf(0.0, _punch_t - dt)
	_update_suit_transitions(dt)

	var busy := suit_phase in [SuitPhase.EXITING, SuitPhase.ASSEMBLING]
	var civ := is_human_mode()
	boosting = Input.is_key_pressed(KEY_SHIFT) and not busy

	var fwd_in := 0.0 if busy else ((1.0 if Input.is_key_pressed(KEY_W) else 0.0) - (1.0 if Input.is_key_pressed(KEY_S) else 0.0))
	var side_in := 0.0 if busy else ((1.0 if Input.is_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_key_pressed(KEY_A) else 0.0))
	var climb_in := 0.0 if busy else ((1.0 if Input.is_key_pressed(KEY_SPACE) else 0.0) - (1.0 if (Input.is_key_pressed(KEY_C) or Input.is_key_pressed(KEY_CTRL)) else 0.0))

	if not civ and suit_phase == SuitPhase.ARMORED and not flying and climb_in > 0.0:
		flying = true
		velocity.y = 8.5

	var wish := Vector3.ZERO
	if flying and not civ:
		var look_dir := Vector3(-sin(cam_yaw) * cos(cam_pitch), sin(cam_pitch), -cos(cam_yaw) * cos(cam_pitch))
		var right := Vector3(cos(cam_yaw), 0.0, -sin(cam_yaw))
		wish = look_dir * fwd_in + right * side_in + Vector3.UP * climb_in
		if wish.length_squared() > 1.0:
			wish = wish.normalized()
		elif boosting and wish.length_squared() < 0.01:
			wish = look_dir
		var fly_spd := 46.0 if boosting else 19.0
		velocity = velocity.lerp(wish * fly_spd, (7.0 if boosting else 5.5) * dt)
	else:
		var h_fwd := Vector3(-sin(cam_yaw), 0.0, -cos(cam_yaw))
		var h_right := Vector3(cos(cam_yaw), 0.0, -sin(cam_yaw))
		wish = h_fwd * fwd_in + h_right * side_in
		if wish.length_squared() > 1.0:
			wish = wish.normalized()
		var move_spd := (7.8 if boosting else 4.4) if civ else (11.5 if boosting else 5.6)
		var rate := 12.0 if is_on_floor() else 3.5
		velocity.x = lerpf(velocity.x, wish.x * move_spd, rate * dt)
		velocity.z = lerpf(velocity.z, wish.z * move_spd, rate * dt)
		if is_on_floor():
			if _peak_vy < -10.5 and civ:
				health = maxf(0.0, health - (-_peak_vy - 10.5) * 4.5)
				if health <= 0.0:
					dead = true
			_peak_vy = 0.0
			if climb_in > 0.0 and not dead and not busy:
				velocity.y = 7.2 if civ else 8.5
		else:
			velocity.y = maxf(-68.0, velocity.y - 22.0 * dt)
			_peak_vy = minf(_peak_vy, velocity.y)

	move_and_slide()

	# GTA San Andreas-style directional character turn toward travel velocity when human
	var spd2d := Vector2(velocity.x, velocity.z).length()
	if civ:
		if suit_phase == SuitPhase.EXITING or suit_phase == SuitPhase.RECALLING or _punch_t > 0.0:
			stark_yaw = lerp_angle(stark_yaw, cam_yaw, 14.0 * dt)
		elif spd2d > 0.45:
			var move_yaw := atan2(-velocity.x, -velocity.z)
			stark_yaw = lerp_angle(stark_yaw, move_yaw, 11.5 * dt)
		stark.rotation.y = stark_yaw
		var exit_walk := 2.6 if (suit_phase == SuitPhase.EXITING and phase_t > 0.14 and phase_t < 0.8) else 0.0
		stark.update_pose(dt, maxf(exit_walk, spd2d), velocity.y, is_on_floor(), suit_phase == SuitPhase.RECALLING, sin((_punch_t / 0.36) * PI) if _punch_t > 0.0 else 0.0, _punch_side)
		reactor_light.light_energy = 1.6 if suit_phase == SuitPhase.RECALLING else 0.55
	else:
		titan.rotation.y = lerp_angle(titan.rotation.y, cam_yaw, 12.0 * dt)
		titan.update_pose(dt, spd2d, velocity.y, flying, boosting, cam_pitch)
		reactor_light.light_energy = (5.0 if boosting else 2.6) if flying else 1.5

	# Smooth 3/4 orbital camera during suit exit/reassembly + supersonic boost pull
	_suit_cam = lerpf(_suit_cam, 1.0 if busy else 0.0, 6.5 * dt)
	spring_arm.rotation = Vector3(cam_pitch, cam_yaw - _suit_cam * 0.72, 0.0)
	spring_arm.spring_length = lerpf(spring_arm.spring_length, 3.2 if civ else (5.2 if boosting else 4.2), 6.0 * dt)
	cam.fov = lerpf(cam.fov, 76.0 if (flying and boosting) else 62.0, 7.0 * dt)
