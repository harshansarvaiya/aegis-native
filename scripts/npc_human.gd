extends CharacterBody3D
class_name NpcHuman

enum Trait { COMMUTER, FILMER, TIMID, SOCIAL, CURIOUS }

var npc_trait: Trait = Trait.COMMUTER
var hp := 100.0
var knocked_out := false
var down_timer := 0.0
var panic_timer := 0.0
var limp := 0.0
var stun_timer := 0.0
var _wander_dir := Vector3.FORWARD
var _wander_timer := 0.0
var _gait_phase := 0.0
var _base_speed := 1.75
var _coat_col := Color(0.22, 0.28, 0.38)
var _pants_col := Color(0.12, 0.15, 0.22)
var _skin_col := Color(0.82, 0.60, 0.47)
var _hair_col := Color(0.14, 0.10, 0.08)

var _hips: Node3D
var _torso: Node3D
var _head: Node3D
var _arm_l: Node3D
var _arm_r: Node3D
var _thigh_l: Node3D
var _thigh_r: Node3D
var _shin_l: Node3D
var _shin_r: Node3D

func _ready() -> void:
	add_to_group("npcs")
	var rng := RandomNumberGenerator.new()
	rng.seed = int(position.x * 913.0 + position.z * 317.0)
	_base_speed = rng.randf_range(1.4, 2.05)
	var coats := [
		Color(0.20, 0.28, 0.40),
		Color(0.55, 0.19, 0.16),
		Color(0.24, 0.38, 0.28),
		Color(0.42, 0.34, 0.22),
		Color(0.18, 0.19, 0.25),
		Color(0.52, 0.48, 0.44)
	]
	_coat_col = coats[rng.randi() % coats.size()]
	var hairs := [Color(0.10, 0.07, 0.06), Color(0.32, 0.20, 0.12), Color(0.62, 0.50, 0.30), Color(0.22, 0.22, 0.25)]
	_hair_col = hairs[rng.randi() % hairs.size()]

	var col_shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.72
	col_shape.shape = cap
	col_shape.position = Vector3(0.0, 0.86, 0.0)
	add_child(col_shape)

	_build_body()
	_pick_wander()

func _make_part(parent: Node3D, mesh: Mesh, pos: Vector3, col: Color, rough: float = 0.72) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = rough
	m.material_override = mat
	m.position = pos
	parent.add_child(m)
	return m

func _build_body() -> void:
	_hips = Node3D.new()
	_hips.position = Vector3(0.0, 0.90, 0.0)
	add_child(_hips)

	_torso = Node3D.new()
	_torso.position = Vector3(0.0, 0.10, 0.0)
	_hips.add_child(_torso)

	var chest_m := CapsuleMesh.new()
	chest_m.radius = 0.155
	chest_m.height = 0.52
	_make_part(_torso, chest_m, Vector3(0.0, 0.24, 0.0), _coat_col)

	_head = Node3D.new()
	_head.position = Vector3(0.0, 0.52, 0.0)
	_torso.add_child(_head)
	var skull := SphereMesh.new()
	skull.radius = 0.105
	skull.height = 0.23
	_make_part(_head, skull, Vector3(0.0, 0.12, 0.0), _skin_col, 0.56)
	var hair_m := SphereMesh.new()
	hair_m.radius = 0.112
	hair_m.height = 0.16
	_make_part(_head, hair_m, Vector3(0.0, 0.17, 0.015), _hair_col, 0.65)

	var arm_m := CapsuleMesh.new()
	arm_m.radius = 0.048
	arm_m.height = 0.52
	_arm_l = Node3D.new()
	_arm_l.position = Vector3(-0.21, 0.42, 0.0)
	_torso.add_child(_arm_l)
	_make_part(_arm_l, arm_m, Vector3(0.0, -0.22, 0.0), _coat_col)

	_arm_r = Node3D.new()
	_arm_r.position = Vector3(0.21, 0.42, 0.0)
	_torso.add_child(_arm_r)
	_make_part(_arm_r, arm_m, Vector3(0.0, -0.22, 0.0), _coat_col)

	var leg_m := CapsuleMesh.new()
	leg_m.radius = 0.068
	leg_m.height = 0.42
	_thigh_l = Node3D.new()
	_thigh_l.position = Vector3(-0.09, 0.0, 0.0)
	_hips.add_child(_thigh_l)
	_make_part(_thigh_l, leg_m, Vector3(0.0, -0.20, 0.0), _pants_col)
	_shin_l = Node3D.new()
	_shin_l.position = Vector3(0.0, -0.42, 0.0)
	_thigh_l.add_child(_shin_l)
	_make_part(_shin_l, leg_m, Vector3(0.0, -0.20, 0.0), _pants_col)

	_thigh_r = Node3D.new()
	_thigh_r.position = Vector3(0.09, 0.0, 0.0)
	_hips.add_child(_thigh_r)
	_make_part(_thigh_r, leg_m, Vector3(0.0, -0.20, 0.0), _pants_col)
	_shin_r = Node3D.new()
	_shin_r.position = Vector3(0.0, -0.42, 0.0)
	_thigh_r.add_child(_shin_r)
	_make_part(_shin_r, leg_m, Vector3(0.0, -0.20, 0.0), _pants_col)

func _pick_wander() -> void:
	var angle := randf() * TAU
	_wander_dir = Vector3(sin(angle), 0.0, cos(angle)).normalized()
	_wander_timer = randf_range(3.0, 7.5)

func trigger_alarm(origin: Vector3) -> void:
	if knocked_out:
		return
	panic_timer = 7.5
	var away := global_position - origin
	away.y = 0.0
	if away.length_squared() < 0.01:
		away = Vector3.FORWARD
	_wander_dir = away.normalized()
	_wander_timer = 4.0

func apply_impact(origin: Vector3, radius: float, damage: float, dir: Vector3) -> bool:
	if knocked_out:
		return false
	var d := global_position.distance_to(origin)
	if d > radius:
		return false

	var t := clampf(1.0 - d / maxf(0.5, radius), 0.25, 1.0)
	var dmg := damage * t
	hp = maxf(0.0, hp - dmg)

	# Alert bystanders around the impact
	for other in get_tree().get_nodes_in_group("npcs"):
		if other != self and other is NpcHuman:
			if other.global_position.distance_squared_to(origin) < 28.0 * 28.0:
				other.trigger_alarm(origin)

	var push_dir := (global_position - origin).normalized()
	if dir.length_squared() > 0.01:
		push_dir = (push_dir * 0.45 + dir.normalized() * 0.75).normalized()
	var launch_spd := clampf(dmg * 0.16 + 5.0, 4.5, 22.0)

	if hp <= 0.0:
		knocked_out = true
		limp = 1.0
		_spawn_physics_ragdoll(origin, push_dir, launch_spd)
		queue_free()
		return true
	elif dmg >= 22.0:
		down_timer = 2.6
		stun_timer = 2.6
		limp = clampf((80.0 - hp) / 80.0, 0.25, 0.85)
		velocity = push_dir * (launch_spd * 0.75) + Vector3(0.0, clampf(launch_spd * 0.38, 2.5, 7.5), 0.0)
		panic_timer = 8.0
		return true
	else:
		limp = maxf(limp, 0.25)
		stun_timer = 0.45
		trigger_alarm(origin)
		return true

func _spawn_physics_ragdoll(origin: Vector3, dir: Vector3, launch_spd: float) -> void:
	var parent_world := get_parent()
	if not parent_world:
		return

	# Dust burst particle puff at impact point
	var dust := CPUParticles3D.new()
	dust.one_shot = true
	dust.emitting = true
	dust.amount = 14
	dust.lifetime = 0.55
	dust.explosiveness = 0.9
	dust.initial_velocity_min = 2.0
	dust.initial_velocity_max = 6.0
	var dm := SphereMesh.new()
	dm.radius = 0.16
	dm.height = 0.32
	dust.mesh = dm
	dust.position = global_position + Vector3(0.0, 0.8, 0.0)
	parent_world.add_child(dust)

	# Spawn multi-limb RigidBody3D ragdoll pieces that launch, spin, and bounce cleanly in Godot physics
	var limb_specs := [
		["Torso", Vector3(0.0, 1.05, 0.0), Vector3(0.32, 0.54, 0.22), _coat_col, 28.0],
		["Head", Vector3(0.0, 1.56, 0.0), Vector3(0.21, 0.23, 0.22), _skin_col, 5.0],
		["ArmL", Vector3(-0.24, 1.10, 0.0), Vector3(0.11, 0.48, 0.11), _coat_col, 4.0],
		["ArmR", Vector3(0.24, 1.10, 0.0), Vector3(0.11, 0.48, 0.11), _coat_col, 4.0],
		["LegL", Vector3(-0.10, 0.45, 0.0), Vector3(0.14, 0.72, 0.14), _pants_col, 10.0],
		["LegR", Vector3(0.10, 0.45, 0.0), Vector3(0.14, 0.72, 0.14), _pants_col, 10.0]
	]
	for sp in limb_specs:
		var rb := RigidBody3D.new()
		rb.mass = sp[4]
		rb.position = global_position + sp[1]
		var pm := PhysicsMaterial.new()
		pm.bounce = 0.28
		pm.friction = 0.8
		rb.physics_material_override = pm

		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = sp[2]
		cs.shape = box
		rb.add_child(cs)

		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = sp[2]
		mi.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = sp[3]
		mat.roughness = 0.72
		mi.material_override = mat
		rb.add_child(mi)

		parent_world.add_child(rb)
		var out := (dir + Vector3(randf_range(-0.35, 0.35), randf_range(0.35, 0.85), randf_range(-0.35, 0.35))).normalized()
		rb.apply_central_impulse(out * rb.mass * launch_spd * randf_range(0.75, 1.25))
		rb.apply_torque_impulse(Vector3(randf_range(-18.0, 18.0), randf_range(-18.0, 18.0), randf_range(-18.0, 18.0)) * rb.mass * 0.25)
	if dust.position.distance_to(origin) < 0.01:
		dust.position.y += 0.2

func _physics_process(dt: float) -> void:
	if not is_on_floor():
		velocity.y -= 22.0 * dt
	else:
		velocity.y = 0.0

	if down_timer > 0.0:
		down_timer -= dt
		if is_on_floor():
			velocity.x = lerpf(velocity.x, 0.0, 8.0 * dt)
			velocity.z = lerpf(velocity.z, 0.0, 8.0 * dt)
		_hips.rotation.x = lerpf(_hips.rotation.x, -PI * 0.45, 12.0 * dt)
		_hips.position.y = lerpf(_hips.position.y, 0.16, 12.0 * dt)
		move_and_slide()
		return

	_hips.rotation.x = lerpf(_hips.rotation.x, 0.0, 10.0 * dt)
	_hips.position.y = lerpf(_hips.position.y, 0.90, 10.0 * dt)

	panic_timer = maxf(0.0, panic_timer - dt)
	stun_timer = maxf(0.0, stun_timer - dt)
	_wander_timer -= dt
	if _wander_timer <= 0.0:
		_pick_wander()

	var heroes := get_tree().get_nodes_in_group("player")
	var watching_hero := false
	var hero_pos := Vector3.ZERO
	var hero_human := false
	if heroes.size() > 0:
		var p = heroes[0]
		hero_pos = p.global_position
		if p.has_method("is_human_mode"):
			hero_human = p.is_human_mode()
		var d2 := global_position.distance_squared_to(hero_pos)
		if panic_timer <= 0.0 and d2 < 225.0 and not hero_human:
			watching_hero = true

	var target_spd := 0.0
	if stun_timer > 0.0:
		target_spd = 0.2
	elif watching_hero and npc_trait in [Trait.FILMER, Trait.CURIOUS]:
		target_spd = 0.35
	elif panic_timer > 0.0:
		target_spd = 4.9 * (1.0 - 0.38 * limp)
	else:
		target_spd = _base_speed * (1.0 - 0.38 * limp)

	var desired_vel := _wander_dir * target_spd
	velocity.x = lerpf(velocity.x, desired_vel.x, 7.0 * dt)
	velocity.z = lerpf(velocity.z, desired_vel.z, 7.0 * dt)
	move_and_slide()

	if absf(global_position.x) > 155.0 or absf(global_position.z) > 155.0:
		_wander_dir = (-global_position * Vector3(1.0, 0.0, 1.0)).normalized()

	var look_dir := Vector3(hero_pos.x - global_position.x, 0.0, hero_pos.z - global_position.z) if watching_hero else Vector3(velocity.x, 0.0, velocity.z)
	if look_dir.length_squared() > 0.04:
		var target_yaw := atan2(-look_dir.x, -look_dir.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, 10.0 * dt)

	# Animate walking, limping, cowering, and smartphone filming
	var spd2d := Vector2(velocity.x, velocity.z).length()
	_gait_phase += spd2d * dt * 2.3
	var w := clampf(spd2d / 2.2, 0.0, 1.4)
	var sw := sin(_gait_phase) * w
	var filming := watching_hero and npc_trait == Trait.FILMER
	var cower := panic_timer > 0.0 and npc_trait == Trait.TIMID

	_torso.rotation = Vector3(-0.35 if cower else (-0.12 * w), 0.0, limp * 0.14)
	_thigh_l.rotation.x = sw * 0.55
	_thigh_r.rotation.x = -sw * 0.55
	_shin_l.rotation.x = -maxf(0.0, cos(_gait_phase)) * 0.55 * w
	_shin_r.rotation.x = -maxf(0.0, -cos(_gait_phase)) * 0.55 * w

	_arm_l.rotation = Vector3((-1.25 if cower else (-sw * 0.5)) + (-0.6 if limp > 0.0 else 0.0), 0.0, -0.15 - (0.35 if cower else 0.0))
	_arm_r.rotation = Vector3((1.95 if filming else (-1.25 if cower else (sw * 0.5))), 0.0, 0.15 + (0.35 if cower else 0.0))
