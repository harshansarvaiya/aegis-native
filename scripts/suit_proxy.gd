extends Node3D
class_name SuitProxy

var titan: TitanRig
var thruster_light: OmniLight3D
var thruster_fx: CPUParticles3D

func _ready() -> void:
	titan = TitanRig.new()
	add_child(titan)
	titan.set_assembly(1.18)

	thruster_light = OmniLight3D.new()
	thruster_light.light_color = Color(0.28, 0.88, 1.0)
	thruster_light.light_energy = 0.0
	thruster_light.omni_range = 14.0
	thruster_light.position = Vector3(0.0, 1.0, 0.0)
	add_child(thruster_light)

	thruster_fx = CPUParticles3D.new()
	thruster_fx.emitting = false
	thruster_fx.amount = 28
	thruster_fx.lifetime = 0.35
	thruster_fx.direction = Vector3(0.0, -1.0, 0.0)
	thruster_fx.spread = 22.0
	thruster_fx.initial_velocity_min = 4.0
	thruster_fx.initial_velocity_max = 9.0
	thruster_fx.scale_amount_min = 0.22
	thruster_fx.scale_amount_max = 0.45
	var m := SphereMesh.new()
	m.radius = 0.2
	m.height = 0.4
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(0.45, 0.95, 1.0)
	pm.emission_enabled = true
	pm.emission = Color(0.3, 0.92, 1.0)
	pm.emission_energy_multiplier = 4.5
	m.material = pm
	thruster_fx.mesh = m
	add_child(thruster_fx)

func set_open_t(t: float) -> void:
	if titan:
		titan.set_assembly(t)

func set_thrusters(active: bool) -> void:
	if thruster_light:
		thruster_light.light_energy = 4.5 if active else 0.4
	if thruster_fx:
		thruster_fx.emitting = active
