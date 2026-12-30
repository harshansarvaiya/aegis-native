extends RefCounted
class_name PbrLibrary

static func _make_noise_textures(seed_val: int, freq: float, size: int = 256, bump_strength: float = 3.0) -> Dictionary:
	var noise := FastNoiseLite.new()
	noise.seed = seed_val
	noise.frequency = freq
	noise.fractal_octaves = 4
	var gray := noise.get_image(size, size, false, false, true)
	var rough_tex := ImageTexture.create_from_image(gray)

	var n_img := gray.duplicate() as Image
	n_img.bump_map_to_normal_map(bump_strength)
	var norm_tex := ImageTexture.create_from_image(n_img)
	return { "rough": rough_tex, "normal": norm_tex }

static func _make_facade_textures(seed_val: int, tint: Color) -> Dictionary:
	var w := 128
	var h := 128
	var albedo_img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rough_img := Image.create(w, h, false, Image.FORMAT_L8)
	var emit_img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val

	for y in h:
		for x in w:
			var gx := x % 16
			var gy := y % 16
			var is_glass := gx >= 3 and gx <= 12 and gy >= 3 and gy <= 11
			if is_glass:
				var col := Color(0.08, 0.14, 0.22).lerp(tint, 0.28)
				albedo_img.set_pixel(x, y, col)
				rough_img.set_pixel(x, y, Color(0.08, 0.08, 0.08))
				# Lit window interiors ~35% of rooms
				var room_hash: int = ((x / 16) * 73856093) ^ ((y / 16) * 19349663) ^ seed_val
				var lit: bool = (absi(room_hash) % 10) < 3
				if lit:
					var warm: Color = Color(1.0, 0.84, 0.56) if (absi(room_hash) % 3 != 0) else Color(0.65, 0.88, 1.0)
					emit_img.set_pixel(x, y, warm * 0.68)
				else:
					emit_img.set_pixel(x, y, Color.BLACK)
			else:
				var concrete := tint * rng.randf_range(0.75, 0.92)
				albedo_img.set_pixel(x, y, concrete)
				rough_img.set_pixel(x, y, Color(0.76, 0.76, 0.76))
				emit_img.set_pixel(x, y, Color.BLACK)

	var norm_img := rough_img.duplicate() as Image
	norm_img.bump_map_to_normal_map(2.2)

	return {
		"albedo": ImageTexture.create_from_image(albedo_img),
		"rough": ImageTexture.create_from_image(rough_img),
		"emit": ImageTexture.create_from_image(emit_img),
		"normal": ImageTexture.create_from_image(norm_img)
	}

static func create_wet_asphalt() -> StandardMaterial3D:
	var maps := _make_noise_textures(42, 0.038, 256, 2.8)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.06, 0.065, 0.075)
	mat.metallic = 0.08
	mat.roughness = 0.48
	mat.roughness_texture = maps["rough"]
	mat.normal_enabled = true
	mat.normal_texture = maps["normal"]
	mat.normal_scale = 0.55
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(0.08, 0.08, 0.08)
	mat.clearcoat_enabled = true
	mat.clearcoat = 0.45
	mat.clearcoat_roughness = 0.14
	return mat

static func create_facade_material(seed_val: int, tint: Color) -> StandardMaterial3D:
	var tex := _make_facade_textures(seed_val, tint)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex["albedo"]
	mat.roughness_texture = tex["rough"]
	mat.roughness = 1.0
	mat.metallic = 0.35
	mat.normal_enabled = true
	mat.normal_texture = tex["normal"]
	mat.normal_scale = 0.65
	mat.emission_enabled = true
	mat.emission_texture = tex["emit"]
	mat.emission_energy_multiplier = 1.45
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(0.14, 0.14, 0.14)
	return mat

static func create_armor_material(color: Color, metallic_val: float = 0.92, rough_val: float = 0.22, glow: Color = Color.BLACK, glow_energy: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = metallic_val
	mat.roughness = rough_val
	mat.clearcoat_enabled = true
	mat.clearcoat = 0.85
	mat.clearcoat_roughness = 0.12
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if glow_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = glow
		mat.emission_energy_multiplier = glow_energy
	return mat
