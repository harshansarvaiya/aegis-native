extends Node3D
class_name CityBuilder

var world_env: WorldEnvironment
var sun: DirectionalLight3D
var sky_mat: ProceduralSkyMaterial
var _blocks: Array[Dictionary] = []
var _is_sunset := true
var _ultra_gi := false

func _ready() -> void:
	add_to_group("city_builder")
	_setup_environment()
	_build_ground_and_streets()
	_build_skyline()
	_spawn_vehicles()
	_spawn_pedestrians()

func _setup_environment() -> void:
	sky_mat = ProceduralSkyMaterial.new()
	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.05
	env.glow_enabled = true
	env.glow_intensity = 0.72
	env.glow_bloom = 0.24
	env.glow_hdr_threshold = 0.92
	env.ssao_enabled = true
	env.ssao_radius = 1.4
	env.ssao_intensity = 1.3
	env.ssr_enabled = true
	env.ssr_max_steps = 36
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.008
	env.sdfgi_enabled = _ultra_gi

	world_env = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 220.0
	add_child(sun)

	apply_lighting(_is_sunset)

func apply_lighting(sunset: bool) -> void:
	_is_sunset = sunset
	if sunset:
		sun.rotation_degrees = Vector3(-16.0, -38.0, 0.0)
		sun.light_color = Color(1.0, 0.74, 0.48)
		sun.light_energy = 2.4
		sky_mat.sky_top_color = Color(0.11, 0.19, 0.34)
		sky_mat.sky_horizon_color = Color(0.86, 0.46, 0.26)
		sky_mat.ground_bottom_color = Color(0.06, 0.07, 0.10)
		sky_mat.ground_horizon_color = Color(0.45, 0.26, 0.18)
		world_env.environment.volumetric_fog_albedo = Color(0.88, 0.58, 0.42)
	else:
		sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
		sun.light_color = Color(1.0, 0.96, 0.90)
		sun.light_energy = 2.8
		sky_mat.sky_top_color = Color(0.20, 0.46, 0.85)
		sky_mat.sky_horizon_color = Color(0.68, 0.82, 0.96)
		sky_mat.ground_bottom_color = Color(0.10, 0.11, 0.13)
		sky_mat.ground_horizon_color = Color(0.55, 0.62, 0.70)
		world_env.environment.volumetric_fog_albedo = Color(0.76, 0.84, 0.92)

func toggle_lighting() -> bool:
	apply_lighting(not _is_sunset)
	return _is_sunset

func toggle_ultra_gi() -> bool:
	_ultra_gi = not _ultra_gi
	if world_env and world_env.environment:
		world_env.environment.sdfgi_enabled = _ultra_gi
	return _ultra_gi

func _build_ground_and_streets() -> void:
	var asphalt := PbrLibrary.create_wet_asphalt()
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box_s := BoxShape3D.new()
	box_s.size = Vector3(360.0, 2.0, 360.0)
	cs.shape = box_s
	cs.position = Vector3(0.0, -1.0, 0.0)
	body.add_child(cs)

	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(360.0, 2.0, 360.0)
	mi.mesh = bm
	mi.material_override = asphalt
	mi.position = Vector3(0.0, -1.0, 0.0)
	body.add_child(mi)
	add_child(body)

	# Avenue lane markings and warm street lamps reflecting on wet puddles
	var stripe_mat := PbrLibrary.create_armor_material(Color(0.85, 0.72, 0.25), 0.1, 0.5)
	for z in range(-120, 125, 12):
		var dash := MeshInstance3D.new()
		var dm := BoxMesh.new()
		dm.size = Vector3(0.28, 0.04, 5.0)
		dash.mesh = dm
		dash.material_override = stripe_mat
		dash.position = Vector3(0.0, 0.02, float(z))
		add_child(dash)

	var pole_mat := PbrLibrary.create_armor_material(Color(0.2, 0.22, 0.26), 0.85, 0.3)
	var bulb_mat := PbrLibrary.create_armor_material(Color(1.0, 0.9, 0.65), 0.2, 0.1, Color(1.0, 0.78, 0.42), 5.0)
	for z in range(-90, 95, 30):
		for sx in [-9.5, 9.5]:
			var pole := MeshInstance3D.new()
			var pm := CylinderMesh.new()
			pm.top_radius = 0.1
			pm.bottom_radius = 0.14
			pm.height = 5.6
			pole.mesh = pm
			pole.material_override = pole_mat
			pole.position = Vector3(sx, 2.8, float(z))
			add_child(pole)

			var bulb := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.24
			bulb.mesh = sm
			bulb.material_override = bulb_mat
			bulb.position = Vector3(sx * 0.9, 5.6, float(z))
			add_child(bulb)

			var light := OmniLight3D.new()
			light.light_color = Color(1.0, 0.80, 0.48)
			light.light_energy = 2.2
			light.omni_range = 16.0
			light.position = bulb.position + Vector3(0.0, -0.3, 0.0)
			add_child(light)

func _build_skyline() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261230
	var tints := [
		Color(0.24, 0.34, 0.46),
		Color(0.32, 0.36, 0.42),
		Color(0.20, 0.28, 0.38),
		Color(0.38, 0.30, 0.26)
	]

	var b_id := 0
	for gx in range(-2, 3):
		for gz in range(-3, 3):
			if gx == 0 and abs(gz) <= 1:
				continue # Leave central spawn avenue clear
			var bx := float(gx) * 34.0 + (16.0 if gx == 0 else 0.0)
			var bz := float(gz) * 34.0
			var floors := rng.randi_range(4, 12)
			var w := rng.randf_range(12.0, 19.0)
			var d := rng.randf_range(12.0, 19.0)
			var h := 4.2
			var f_mat := PbrLibrary.create_facade_material(100 + b_id, tints[b_id % tints.size()])
			b_id += 1

			for f in range(floors):
				var slab := StaticBody3D.new()
				slab.position = Vector3(bx, h * 0.5 + float(f) * h, bz)
				var cs := CollisionShape3D.new()
				var bshape := BoxShape3D.new()
				bshape.size = Vector3(w, h - 0.1, d)
				cs.shape = bshape
				slab.add_child(cs)

				var mi := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(w, h - 0.1, d)
				mi.mesh = bm
				mi.material_override = f_mat
				slab.add_child(mi)
				add_child(slab)

				_blocks.append({"body": slab, "size": bm.size, "mat": f_mat, "hp": 95.0, "dead": false})

func _spawn_vehicles() -> void:
	var car_colors := [Color(0.75, 0.16, 0.14), Color(0.90, 0.72, 0.14), Color(0.18, 0.34, 0.62), Color(0.22, 0.24, 0.28)]
	for i in range(12):
		var cz := -90.0 + float(i) * 16.0
		var cx := -4.2 if (i % 2 == 0) else 4.2
		var car := RigidBody3D.new()
		car.mass = 1200.0
		car.position = Vector3(cx, 0.75, cz)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(1.9, 1.35, 4.3)
		cs.shape = bs
		car.add_child(cs)

		var body_m := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.9, 0.85, 4.3)
		body_m.mesh = bm
		body_m.material_override = PbrLibrary.create_armor_material(car_colors[i % car_colors.size()], 0.7, 0.24)
		body_m.position.y = -0.15
		car.add_child(body_m)

		var cab := MeshInstance3D.new()
		var cm := BoxMesh.new()
		cm.size = Vector3(1.65, 0.62, 2.2)
		cab.mesh = cm
		cab.material_override = PbrLibrary.create_armor_material(Color(0.08, 0.11, 0.16), 0.25, 0.08)
		cab.position = Vector3(0.0, 0.45, 0.15)
		car.add_child(cab)
		add_child(car)

func _spawn_pedestrians() -> void:
	var traits := [NpcHuman.Trait.COMMUTER, NpcHuman.Trait.FILMER, NpcHuman.Trait.TIMID, NpcHuman.Trait.SOCIAL, NpcHuman.Trait.CURIOUS]
	for i in range(44):
		var npc := NpcHuman.new()
		npc.npc_trait = traits[i % traits.size()]
		var side := -8.5 if (i % 2 == 0) else 8.5
		npc.position = Vector3(side + randf_range(-3.0, 3.0), 0.1, randf_range(-95.0, 95.0))
		add_child(npc)

func apply_blast(origin: Vector3, radius: float, damage: float, dir: Vector3) -> int:
	var collapsed := 0
	for blk in _blocks:
		if blk["dead"]:
			continue
		var sb: StaticBody3D = blk["body"]
		if not is_instance_valid(sb):
			continue
		var dist := sb.global_position.distance_to(origin)
		if dist > radius + 8.0:
			continue
		var t := clampf(1.0 - dist / (radius + 8.0), 0.2, 1.0)
		blk["hp"] -= damage * t
		if blk["hp"] <= 0.0:
			blk["dead"] = true
			collapsed += 1
			var pos := sb.global_position
			var rot := sb.global_rotation
			var sz: Vector3 = blk["size"]
			var mat: Material = blk["mat"]
			sb.queue_free()

			var rb := RigidBody3D.new()
			rb.mass = 650.0
			rb.position = pos
			rb.rotation = rot
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = sz
			cs.shape = bs
			rb.add_child(cs)
			var mi := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = sz
			mi.mesh = bm
			mi.material_override = mat
			rb.add_child(mi)
			add_child(rb)

			var push := (pos - origin + dir * 2.0).normalized()
			rb.apply_central_impulse(push * rb.mass * clampf(damage * 0.15, 6.0, 18.0))
			rb.apply_torque_impulse(Vector3(randf_range(-3.0, 3.0), randf_range(-3.0, 3.0), randf_range(-3.0, 3.0)) * rb.mass)

			# Collapse injures NPCs on street beneath the falling floor
			var street_hit := Vector3(pos.x, 1.0, pos.z)
			for npc in get_tree().get_nodes_in_group("npcs"):
				if npc is NpcHuman:
					npc.apply_impact(street_hit, 11.0, 85.0, push)
	return collapsed
