extends Node3D
class_name StarkRig

# Sculpted high-detail 3D Tony Stark rig aligned natively to -Z forward
# with GTA San Andreas-inspired idle swagger, sprint pumps, jump tuck, and combat punches.

var hips: Node3D
var chest: Node3D
var head_pivot: Node3D
var arm_l: Node3D
var arm_r: Node3D
var forearm_l: Node3D
var forearm_r: Node3D
var thigh_l: Node3D
var thigh_r: Node3D
var shin_l: Node3D
var shin_r: Node3D

var _core_mat: StandardMaterial3D
var _phase := 0.0
var _gait := 0.0
var _air_blend := 0.0
var _land_squat := 0.0
var _was_air := false
var _clock := 0.0

func _ready() -> void:
	_build_tony()

func _add_capsule(parent: Node3D, r: float, h: float, pos: Vector3, rot: Vector3, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = r
	cap.height = h
	cap.radial_segments = 16
	cap.rings = 6
	m.mesh = cap
	m.material_override = mat
	m.position = pos
	m.rotation = rot
	parent.add_child(m)
	return m

func _add_box(parent: Node3D, sz: Vector3, pos: Vector3, rot: Vector3, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = sz
	m.mesh = box
	m.material_override = mat
	m.position = pos
	m.rotation = rot
	parent.add_child(m)
	return m

func _build_tony() -> void:
	var skin := PbrLibrary.create_armor_material(Color(0.84, 0.62, 0.49), 0.0, 0.56)
	var jacket := PbrLibrary.create_armor_material(Color(0.15, 0.19, 0.27), 0.06, 0.72)
	var trim := PbrLibrary.create_armor_material(Color(0.08, 0.10, 0.15), 0.15, 0.52)
	var shirt := PbrLibrary.create_armor_material(Color(0.28, 0.34, 0.44), 0.04, 0.78)
	var jeans := PbrLibrary.create_armor_material(Color(0.13, 0.20, 0.30), 0.04, 0.80)
	var hair := PbrLibrary.create_armor_material(Color(0.11, 0.07, 0.05), 0.05, 0.62)
	var metal := PbrLibrary.create_armor_material(Color(0.68, 0.74, 0.82), 0.88, 0.24)
	var shoes := PbrLibrary.create_armor_material(Color(0.09, 0.10, 0.13), 0.15, 0.42)
	var lens := PbrLibrary.create_armor_material(Color(0.14, 0.38, 0.62), 0.3, 0.06)
	lens.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lens.albedo_color.a = 0.82
	_core_mat = PbrLibrary.create_armor_material(Color(0.84, 0.99, 1.0), 0.2, 0.12, Color(0.26, 0.92, 1.0), 3.6)

	hips = Node3D.new()
	hips.position = Vector3(0.0, 0.92, 0.0)
	add_child(hips)
	_add_capsule(hips, 0.15, 0.34, Vector3(0.0, 0.02, 0.0), Vector3(0.0, 0.0, PI * 0.5), jeans)
	_add_box(hips, Vector3(0.30, 0.04, 0.22), Vector3(0.0, 0.07, 0.0), Vector3.ZERO, trim)
	_add_box(hips, Vector3(0.06, 0.045, 0.025), Vector3(0.0, 0.07, -0.115), Vector3.ZERO, metal)

	chest = Node3D.new()
	chest.position = Vector3(0.0, 0.14, 0.0)
	hips.add_child(chest)
	_add_capsule(chest, 0.165, 0.48, Vector3(0.0, 0.22, 0.0), Vector3.ZERO, shirt)
	# Open tailored jacket sides + collar lapels so chest arc reactor stands out against tee
	_add_box(chest, Vector3(0.34, 0.46, 0.18), Vector3(0.0, 0.22, 0.05), Vector3.ZERO, jacket)
	for s in [-1.0, 1.0]:
		_add_box(chest, Vector3(0.11, 0.44, 0.08), Vector3(s * 0.105, 0.22, -0.095), Vector3(0.0, -s * 0.18, s * 0.05), jacket)
		_add_box(chest, Vector3(0.018, 0.38, 0.016), Vector3(s * 0.052, 0.21, -0.135), Vector3(0.0, 0.0, -s * 0.08), metal)
		_add_capsule(chest, 0.075, 0.15, Vector3(s * 0.21, 0.37, 0.0), Vector3.ZERO, jacket)

	# 3D Volumetric Chest Arc Reactor housing
	var arc_bezel := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.028
	torus.outer_radius = 0.045
	arc_bezel.mesh = torus
	arc_bezel.material_override = metal
	arc_bezel.rotation.x = PI * 0.5
	arc_bezel.position = Vector3(0.0, 0.27, -0.152)
	chest.add_child(arc_bezel)

	var arc_core := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.032
	arc_core.mesh = sph
	arc_core.scale = Vector3(1.0, 1.0, 0.45)
	arc_core.material_override = _core_mat
	arc_core.position = Vector3(0.0, 0.27, -0.150)
	chest.add_child(arc_core)

	# Sculpted 3D Head facing -Z forward + goatee + hair + curved EDITH shades
	head_pivot = Node3D.new()
	head_pivot.position = Vector3(0.0, 0.49, 0.0)
	chest.add_child(head_pivot)
	_add_capsule(head_pivot, 0.056, 0.13, Vector3(0.0, 0.03, 0.0), Vector3.ZERO, skin)
	var cranium := _add_capsule(head_pivot, 0.092, 0.24, Vector3(0.0, 0.14, 0.0), Vector3.ZERO, skin)
	cranium.scale = Vector3(0.95, 1.0, 1.08)
	_add_capsule(head_pivot, 0.015, 0.06, Vector3(0.0, 0.135, -0.105), Vector3(-0.28, 0.0, 0.0), skin)
	# Swept Stark Hair
	_add_capsule(head_pivot, 0.096, 0.20, Vector3(0.0, 0.18, 0.018), Vector3(0.18, 0.0, 0.0), hair)
	_add_box(head_pivot, Vector3(0.14, 0.055, 0.13), Vector3(0.0, 0.25, -0.025), Vector3(-0.2, 0.0, 0.08), hair)
	# Contoured Goatee
	_add_box(head_pivot, Vector3(0.062, 0.014, 0.022), Vector3(0.0, 0.098, -0.104), Vector3.ZERO, hair)
	_add_box(head_pivot, Vector3(0.044, 0.032, 0.028), Vector3(0.0, 0.072, -0.098), Vector3.ZERO, hair)
	# EDITH Glasses
	_add_box(head_pivot, Vector3(0.032, 0.008, 0.012), Vector3(0.0, 0.16, -0.112), Vector3.ZERO, trim)
	for s in [-1.0, 1.0]:
		_add_box(head_pivot, Vector3(0.055, 0.034, 0.008), Vector3(s * 0.038, 0.156, -0.110), Vector3(0.0, s * 0.16, 0.0), lens)
		_add_box(head_pivot, Vector3(0.006, 0.006, 0.105), Vector3(s * 0.068, 0.162, -0.055), Vector3.ZERO, trim)

	# Articulated Arms + Watch Beacon
	arm_l = Node3D.new()
	arm_l.position = Vector3(-0.23, 0.37, 0.0)
	chest.add_child(arm_l)
	_add_capsule(arm_l, 0.058, 0.29, Vector3(0.0, -0.14, 0.0), Vector3.ZERO, jacket)
	forearm_l = Node3D.new()
	forearm_l.position = Vector3(0.0, -0.27, 0.0)
	arm_l.add_child(forearm_l)
	_add_capsule(forearm_l, 0.046, 0.26, Vector3(0.0, -0.12, 0.0), Vector3.ZERO, jacket)
	_add_capsule(forearm_l, 0.038, 0.10, Vector3(0.0, -0.26, 0.0), Vector3.ZERO, skin)

	arm_r = Node3D.new()
	arm_r.position = Vector3(0.23, 0.37, 0.0)
	chest.add_child(arm_r)
	_add_capsule(arm_r, 0.058, 0.29, Vector3(0.0, -0.14, 0.0), Vector3.ZERO, jacket)
	forearm_r = Node3D.new()
	forearm_r.position = Vector3(0.0, -0.27, 0.0)
	arm_r.add_child(forearm_r)
	_add_capsule(forearm_r, 0.046, 0.26, Vector3(0.0, -0.12, 0.0), Vector3.ZERO, jacket)
	_add_box(forearm_r, Vector3(0.046, 0.03, 0.046), Vector3(0.0, -0.20, 0.0), Vector3.ZERO, metal)
	_add_capsule(forearm_r, 0.038, 0.10, Vector3(0.0, -0.26, 0.0), Vector3.ZERO, skin)

	# Articulated Legs + Crisp Sneaker Boots
	thigh_l = Node3D.new()
	thigh_l.position = Vector3(-0.095, -0.02, 0.0)
	hips.add_child(thigh_l)
	_add_capsule(thigh_l, 0.082, 0.42, Vector3(0.0, -0.21, 0.0), Vector3.ZERO, jeans)
	shin_l = Node3D.new()
	shin_l.position = Vector3(0.0, -0.42, 0.0)
	thigh_l.add_child(shin_l)
	_add_capsule(shin_l, 0.064, 0.40, Vector3(0.0, -0.20, 0.0), Vector3.ZERO, jeans)
	_add_box(shin_l, Vector3(0.11, 0.08, 0.23), Vector3(0.0, -0.42, -0.035), Vector3.ZERO, shoes)
	_add_box(shin_l, Vector3(0.114, 0.025, 0.236), Vector3(0.0, -0.455, -0.035), Vector3.ZERO, metal)

	thigh_r = Node3D.new()
	thigh_r.position = Vector3(0.095, -0.02, 0.0)
	hips.add_child(thigh_r)
	_add_capsule(thigh_r, 0.082, 0.42, Vector3(0.0, -0.21, 0.0), Vector3.ZERO, jeans)
	shin_r = Node3D.new()
	shin_r.position = Vector3(0.0, -0.42, 0.0)
	thigh_r.add_child(shin_r)
	_add_capsule(shin_r, 0.064, 0.40, Vector3(0.0, -0.20, 0.0), Vector3.ZERO, jeans)
	_add_box(shin_r, Vector3(0.11, 0.08, 0.23), Vector3(0.0, -0.42, -0.035), Vector3.ZERO, shoes)
	_add_box(shin_r, Vector3(0.114, 0.025, 0.236), Vector3(0.0, -0.455, -0.035), Vector3.ZERO, metal)

func update_pose(dt: float, speed: float, vy: float, grounded: bool, calling: bool, punch_t: float, punch_side: int) -> void:
	_clock += dt
	if _was_air and grounded and vy <= -2.0:
		_land_squat = 1.0
	_was_air = not grounded
	_land_squat = maxf(0.0, _land_squat - dt * 3.4)
	var land_curve := sin(minf(1.0, _land_squat) * PI)

	var target_gait := minf(1.4, speed / 4.4) if grounded else 0.0
	_gait = lerpf(_gait, target_gait, 1.0 - exp(-12.0 * dt))
	_air_blend = lerpf(_air_blend, 0.0 if grounded else 1.0, 1.0 - exp(-14.0 * dt))

	if grounded and speed > 0.15:
		_phase += speed * dt * 2.15
	else:
		_phase += dt * 1.1

	var active := minf(1.0, _gait)
	var walk_frac := clampf(_gait, 0.0, 1.0) * (1.0 - clampf((_gait - 0.85) * 2.4, 0.0, 1.0))
	var sprint_frac := clampf((_gait - 0.72) * 1.65, 0.0, 1.0)
	var step := sin(_phase) * active
	var jump_up := _air_blend * clampf((vy + 1.0) / 6.0, 0.0, 1.0)
	var free_fall := _air_blend * (1.0 - jump_up)

	if _core_mat:
		_core_mat.emission_energy_multiplier = 5.4 if calling else (3.4 + 0.5 * sin(_clock * 3.2))

	# Note: in Godot -Z forward coordinates, positive X rotation swings limbs forward-up!
	var lean_forward := -0.10 * walk_frac - 0.34 * sprint_frac - 0.24 * land_curve
	hips.position = Vector3(
		0.025 * cos(_phase) * walk_frac + 0.02 * (1.0 - active),
		0.92 - 0.20 * land_curve + 0.026 * absf(sin(_phase)) * active,
		0.0
	)
	hips.rotation = Vector3(0.0, -(0.22 * walk_frac + 0.12 * sprint_frac) * step + punch_t * punch_side * 0.45, 0.04 * cos(_phase) * walk_frac)
	chest.rotation = Vector3(lean_forward - 0.18 * punch_t, (0.30 * walk_frac + 0.18 * sprint_frac) * step - punch_t * punch_side * 0.55, 0.0)
	head_pivot.rotation = Vector3(-lean_forward * 0.55 + (0.22 if calling else 0.0), (1.0 - active) * 0.14 * sin(_clock * 0.85), 0.0)

	# Legs: thigh positive X -> swings leg forward (-Z); knee negative X -> bends knee backward (+Z)
	var stride_amp := 0.58 * walk_frac + 0.92 * sprint_frac
	var lift_l := maxf(0.0, cos(_phase)) * active
	var lift_r := maxf(0.0, -cos(_phase)) * active
	thigh_l.rotation.x = step * stride_amp + 0.38 * lift_l + (1.0 - active) * -0.08 + jump_up * 0.26 + free_fall * (0.35 + 0.2 * sin(_clock * 8.0)) + 0.34 * land_curve
	thigh_r.rotation.x = -step * stride_amp + 0.38 * lift_r + (1.0 - active) * 0.08 + jump_up * 1.05 + free_fall * (0.35 - 0.2 * sin(_clock * 8.0)) + 0.34 * land_curve
	shin_l.rotation.x = -(0.14 + (0.72 + 0.5 * sprint_frac) * lift_l + jump_up * 0.42 + free_fall * 0.6 + 0.68 * land_curve)
	shin_r.rotation.x = -(0.14 + (0.72 + 0.5 * sprint_frac) * lift_r + jump_up * 1.48 + free_fall * 0.6 + 0.68 * land_curve)

	# Arms: arm positive X -> swings forward (-Z); elbow positive X -> bends forearm up/forward
	var elbow_sprint := 1.56 * sprint_frac
	var elbow_walk := (0.35 + 0.35 * maxf(0.0, -step)) * walk_frac
	var punch_ext_l := punch_t * 1.62 if (punch_t > 0.0 and punch_side < 0) else 0.0
	var punch_ext_r := punch_t * 1.62 if (punch_t > 0.0 and punch_side > 0) else 0.0
	var call_r := 2.05 if calling else 0.0

	arm_l.rotation = Vector3(-step * (0.58 * walk_frac + 1.02 * sprint_frac) + punch_ext_l + jump_up * 0.72 + free_fall * 0.65, 0.0, -0.14 - 0.16 * sprint_frac - 0.52 * free_fall)
	arm_r.rotation = Vector3(step * (0.58 * walk_frac + 1.02 * sprint_frac) + punch_ext_r + call_r + jump_up * 0.45 + free_fall * 0.65, 0.0, 0.14 + 0.16 * sprint_frac + 0.52 * free_fall + (0.28 if calling else 0.0))
	forearm_l.rotation.x = (1.0 - active) * 0.42 + elbow_walk + elbow_sprint + (0.15 if punch_ext_l > 0.0 else (1.45 if punch_t > 0.0 else 0.0)) + jump_up * 0.6
	forearm_r.rotation.x = (1.0 - active) * 0.42 + elbow_walk + elbow_sprint + (0.15 if punch_ext_r > 0.0 else (1.45 if punch_t > 0.0 else 0.0)) + jump_up * 0.6 + (0.25 if calling else 0.0)
