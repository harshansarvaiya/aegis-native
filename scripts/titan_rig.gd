extends Node3D
class_name TitanRig

# Articulated Iron Man Titan armor built from real imported Blender Titan GLB
# armor plates, supporting 16-track mechanical clamshell opening and lock-on assembly.

const TRACKS := {
	"calf": [0.03, 0.48, Vector3(0.07, -0.12, 0.19), Vector3(0.27, 0.25, -0.17)],
	"shin": [0.10, 0.56, Vector3(0.11, -0.11, -0.23), Vector3(-0.33, -0.23, 0.11)],
	"cap": [0.26, 0.64, Vector3(0.04, -0.09, -0.22), Vector3(-0.48, 0.06, 0.0)],
	"thighBack": [0.21, 0.66, Vector3(0.135, 0.01, 0.17), Vector3(0.13, 0.35, -0.19)],
	"thigh": [0.28, 0.75, Vector3(0.19, 0.07, -0.21), Vector3(0.04, -0.26, -0.21)],
	"waist0": [0.39, 0.82, Vector3(0.16, -0.1, -0.18), Vector3(0.19, -0.32, -0.05)],
	"waist1": [0.45, 0.87, Vector3(0.17, -0.07, -0.2), Vector3(0.18, -0.34, -0.03)],
	"waist2": [0.51, 0.92, Vector3(0.18, -0.04, -0.22), Vector3(0.16, -0.36, 0.0)],
	"wrist": [0.59, 0.98, Vector3(0.14, -0.04, -0.15), Vector3(-0.17, -0.48, 0.17)],
	"wristBack": [0.62, 1.03, Vector3(0.15, -0.03, 0.16), Vector3(0.17, 0.48, 0.17)],
	"rear": [0.69, 1.11, Vector3(0.12, 0.08, 0.28), Vector3(-0.26, 0.31, -0.14)],
	"shoulder": [0.76, 1.22, Vector3(0.264, 0.17, 0.064), Vector3(0.34, 0.32, -0.67)],
	"chest": [0.96, 1.38, Vector3(0.26, 0.019, -0.26), Vector3(0.17, -0.45, -0.24)],
	"core": [1.23, 1.56, Vector3(0.0, -0.015, -0.24), Vector3(0.03, 0.0, 0.0)],
	"mask": [1.57, 1.98, Vector3.ZERO, Vector3.ZERO],
	"eyes": [1.57, 1.98, Vector3.ZERO, Vector3.ZERO]
}

const ASSEMBLY_DURATION := 2.38

var hip: Node3D
var spine: Node3D
var head_pivot: Node3D
var arm_l: Node3D
var arm_r: Node3D
var forearm_l: Node3D
var forearm_r: Node3D
var thigh_l: Node3D
var thigh_r: Node3D
var shin_l: Node3D
var shin_r: Node3D

var _panels: Array[Dictionary] = []
var _core_mat: StandardMaterial3D
var _eye_mat: StandardMaterial3D
var _gait_phase := 0.0
var _assembly_t := -1.0

func _ready() -> void:
	_build_skeleton()
	_mount_armor()

func _build_skeleton() -> void:
	hip = Node3D.new()
	hip.position = Vector3(0.0, 0.94, 0.0)
	add_child(hip)

	spine = Node3D.new()
	spine.position = Vector3(0.0, 0.06, 0.0)
	hip.add_child(spine)

	head_pivot = Node3D.new()
	head_pivot.position = Vector3(0.0, 0.49, 0.0)
	spine.add_child(head_pivot)

	arm_l = Node3D.new()
	arm_l.position = Vector3(-0.22, 0.36, 0.0)
	spine.add_child(arm_l)
	forearm_l = Node3D.new()
	forearm_l.position = Vector3(0.0, -0.28, 0.0)
	arm_l.add_child(forearm_l)

	arm_r = Node3D.new()
	arm_r.position = Vector3(0.22, 0.36, 0.0)
	spine.add_child(arm_r)
	forearm_r = Node3D.new()
	forearm_r.position = Vector3(0.0, -0.28, 0.0)
	arm_r.add_child(forearm_r)

	thigh_l = Node3D.new()
	thigh_l.position = Vector3(-0.10, -0.02, 0.0)
	hip.add_child(thigh_l)
	shin_l = Node3D.new()
	shin_l.position = Vector3(0.0, -0.43, 0.0)
	thigh_l.add_child(shin_l)

	thigh_r = Node3D.new()
	thigh_r.position = Vector3(0.10, -0.02, 0.0)
	hip.add_child(thigh_r)
	shin_r = Node3D.new()
	shin_r.position = Vector3(0.0, -0.43, 0.0)
	thigh_r.add_child(shin_r)

func _mount_armor() -> void:
	var crimson := PbrLibrary.create_armor_material(Color(0.68, 0.07, 0.05), 0.92, 0.21)
	var gold := PbrLibrary.create_armor_material(Color(0.92, 0.68, 0.16), 0.94, 0.18)
	var alloy := PbrLibrary.create_armor_material(Color(0.16, 0.19, 0.24), 0.88, 0.28)
	_core_mat = PbrLibrary.create_armor_material(Color(0.82, 0.98, 1.0), 0.2, 0.1, Color(0.25, 0.92, 1.0), 4.6)
	_eye_mat = PbrLibrary.create_armor_material(Color(0.88, 0.98, 1.0), 0.2, 0.1, Color(0.35, 0.95, 1.0), 4.2)

	var glb_scene := ResourceLoader.load("res://assets/glb/titan.glb") as PackedScene if ResourceLoader.exists("res://assets/glb/titan.glb") else null
	if glb_scene:
		var glb_root := glb_scene.instantiate()
		_collect_and_mount_glb(glb_root, crimson, gold, alloy)
		glb_root.queue_free()

	# Add dedicated glowing chest arc reactor dome & eye accents so suit stands out cleanly
	var core := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.052
	cm.bottom_radius = 0.052
	cm.height = 0.035
	core.mesh = cm
	core.material_override = _core_mat
	core.rotation.x = PI * 0.5
	core.position = Vector3(0.0, 0.28, -0.135)
	spine.add_child(core)
	_panels.append({"node": core, "track": "core", "side": 0.0, "base": core.position})

	if _panels.size() < 4:
		_build_fallback_suit(crimson, gold, alloy)

func _collect_and_mount_glb(node: Node, crimson: Material, gold: Material, alloy: Material) -> void:
	if node is MeshInstance3D and node.mesh:
		var m_name: String = String(node.name)
		var parts := m_name.split("__")
		if parts.size() >= 2:
			var part_id := parts[0]
			var track := parts[1]
			var slot := 0
			var parent_nodes: Array[Dictionary] = []
			if part_id == "head":
				parent_nodes.append({"p": head_pivot, "s": 0.0})
			elif part_id in ["spine", "hip", "collarLeft", "collarRight"]:
				var p_target := hip if part_id == "hip" else spine
				if part_id == "collarLeft":
					parent_nodes.append({"p": p_target, "s": -1.0})
				elif part_id == "collarRight":
					parent_nodes.append({"p": p_target, "s": 1.0})
				else:
					parent_nodes.append({"p": p_target, "s": -1.0})
					parent_nodes.append({"p": p_target, "s": 1.0})
			elif part_id in ["arm", "guard", "hatch", "scoop"]:
				parent_nodes.append({"p": arm_l, "s": -1.0})
				parent_nodes.append({"p": arm_r, "s": 1.0})
			elif part_id in ["elbow", "wrist", "knuckles", "tips", "distal", "thumb", "thumbTip"]:
				parent_nodes.append({"p": forearm_l, "s": -1.0})
				parent_nodes.append({"p": forearm_r, "s": 1.0})
			elif part_id == "thigh":
				parent_nodes.append({"p": thigh_l, "s": -1.0})
				parent_nodes.append({"p": thigh_r, "s": 1.0})
			elif part_id in ["knee", "boot"]:
				parent_nodes.append({"p": shin_l, "s": -1.0})
				parent_nodes.append({"p": shin_r, "s": 1.0})

			if m_name.contains("eyes"):
				slot = 7
			elif m_name.contains("mask") or m_name.contains("thigh") or m_name.contains("cap"):
				slot = 1
			elif m_name.contains("waist") or m_name.contains("wrist") or m_name.contains("elbow"):
				slot = 2

			var chosen_mat: Material = _eye_mat if slot == 7 else (gold if slot == 1 else (alloy if slot == 2 else crimson))
			for entry in parent_nodes:
				var inst := MeshInstance3D.new()
				inst.mesh = node.mesh
				inst.material_override = chosen_mat
				var s: float = entry["s"]
				if s < 0.0:
					inst.scale.x = -1.0
				(entry["p"] as Node3D).add_child(inst)
				_panels.append({
					"node": inst,
					"track": track if TRACKS.has(track) else "fixed",
					"side": s,
					"base": Vector3.ZERO
				})
	for child in node.get_children():
		_collect_and_mount_glb(child, crimson, gold, alloy)

func _build_fallback_suit(crimson: Material, gold: Material, alloy: Material) -> void:
	var specs := [
		[spine, "chest", 0.0, Vector3(0.0, 0.24, -0.02), Vector3(0.38, 0.44, 0.26), crimson],
		[spine, "rear", 0.0, Vector3(0.0, 0.26, 0.08), Vector3(0.32, 0.42, 0.16), crimson],
		[head_pivot, "mask", 0.0, Vector3(0.0, 0.10, -0.02), Vector3(0.20, 0.24, 0.22), gold],
		[arm_l, "shoulder", -1.0, Vector3(-0.04, -0.10, 0.0), Vector3(0.14, 0.34, 0.14), crimson],
		[arm_r, "shoulder", 1.0, Vector3(0.04, -0.10, 0.0), Vector3(0.14, 0.34, 0.14), crimson],
		[forearm_l, "wrist", -1.0, Vector3(-0.02, -0.14, 0.0), Vector3(0.12, 0.30, 0.12), gold],
		[forearm_r, "wrist", 1.0, Vector3(0.02, -0.14, 0.0), Vector3(0.12, 0.30, 0.12), gold],
		[thigh_l, "thigh", -1.0, Vector3(0.0, -0.20, 0.0), Vector3(0.16, 0.42, 0.16), gold],
		[thigh_r, "thigh", 1.0, Vector3(0.0, -0.20, 0.0), Vector3(0.16, 0.42, 0.16), gold],
		[shin_l, "calf", -1.0, Vector3(0.0, -0.22, 0.0), Vector3(0.15, 0.42, 0.15), alloy],
		[shin_r, "calf", 1.0, Vector3(0.0, -0.22, 0.0), Vector3(0.15, 0.42, 0.15), alloy]
	]
	for sp in specs:
		var m := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = sp[4]
		m.mesh = box
		m.material_override = sp[5]
		m.position = sp[3]
		(sp[0] as Node3D).add_child(m)
		_panels.append({"node": m, "track": sp[1], "side": sp[2], "base": sp[3]})

func set_assembly(t: float) -> void:
	_assembly_t = t
	var open := t >= 0.0 and t < ASSEMBLY_DURATION
	var a := smoothstep(0.0, 0.38, t) if open else 0.0
	var energy := 1.0 - a + smoothstep(1.54, 1.85, t) if open else 1.0
	if _core_mat:
		_core_mat.emission_energy_multiplier = 4.6 * clampf(energy, 0.25, 1.6)
	if _eye_mat:
		_eye_mat.emission_energy_multiplier = (4.2 if (not open or t >= 2.08 or t < 0.12) else 0.15)

	for item in _panels:
		var n: Node3D = item["node"]
		var tr: String = item["track"]
		var base: Vector3 = item["base"]
		if tr == "fixed" or not open or not TRACKS.has(tr):
			n.position = base
			n.rotation = Vector3.ZERO
			continue
		var spec: Array = TRACKS[tr]
		var start_t: float = spec[0]
		var end_t: float = spec[1]
		var disp: Vector3 = spec[2]
		var rot: Vector3 = spec[3]
		var s: float = item["side"] if absf(item["side"]) > 0.1 else 1.0
		var u := clampf((t - start_t) / maxf(0.01, end_t - start_t), 0.0, 1.0)
		var k := a * (1.0 - u * u * (2.25 - 1.25 * u)) + 0.025 * sin(clampf((t - end_t) / 0.085, 0.0, 1.0) * PI)

		if tr == "mask" or tr == "eyes":
			var theta := 0.93 * k
			var sn := sin(theta)
			var cs := cos(theta)
			n.rotation = Vector3(theta, 0.0, 0.0)
			n.position = base + Vector3(0.0, 0.146 * (1.0 - cs) - 0.068 * sn + 0.069 * k, -0.068 * (1.0 - cs) - 0.146 * sn - 0.043 * k)
		else:
			n.position = base + Vector3(s * disp.x * k, disp.y * k, disp.z * k)
			n.rotation = Vector3(rot.x * k, rot.y * s * k, rot.z * s * k)

func update_pose(dt: float, speed: float, vy: float, flying: bool, boosting: bool, pitching: float) -> void:
	if speed > 0.2 and not flying:
		_gait_phase += speed * dt * 2.1
	else:
		_gait_phase += dt * 1.4

	var step := sin(_gait_phase) * minf(1.0, speed / 5.0)
	if flying:
		spine.rotation.x = lerpf(spine.rotation.x, -pitching * 0.4 - (0.35 if boosting else 0.05), 1.0 - exp(-10.0 * dt))
		thigh_l.rotation.x = lerpf(thigh_l.rotation.x, -0.14 if boosting else -0.22, 1.0 - exp(-8.0 * dt))
		thigh_r.rotation.x = lerpf(thigh_r.rotation.x, -0.08 if boosting else -0.14, 1.0 - exp(-8.0 * dt))
		shin_l.rotation.x = lerpf(shin_l.rotation.x, 0.12, 1.0 - exp(-8.0 * dt))
		shin_r.rotation.x = lerpf(shin_r.rotation.x, 0.22, 1.0 - exp(-8.0 * dt))
		arm_l.rotation = Vector3(0.28 if boosting else 0.12, 0.0, -0.28)
		arm_r.rotation = Vector3(0.28 if boosting else 0.12, 0.0, 0.28)
		forearm_l.rotation.x = -0.18
		forearm_r.rotation.x = -0.18
	else:
		spine.rotation.x = -0.08 * clampf(speed / 10.0, 0.0, 1.0)
		thigh_l.rotation.x = -step * 0.55
		thigh_r.rotation.x = step * 0.55
		shin_l.rotation.x = maxf(0.0, cos(_gait_phase)) * 0.65 * minf(1.0, speed / 5.0)
		shin_r.rotation.x = maxf(0.0, -cos(_gait_phase)) * 0.65 * minf(1.0, speed / 5.0)
		arm_l.rotation = Vector3(step * 0.45, 0.0, -0.14)
		arm_r.rotation = Vector3(-step * 0.45, 0.0, 0.14)
		forearm_l.rotation.x = -0.35
		forearm_r.rotation.x = -0.35
	if vy < -15.0 and flying:
		spine.rotation.x -= 0.12
