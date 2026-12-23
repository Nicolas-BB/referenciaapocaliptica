class_name LampFailure
extends Node
## What happens to a lamp outside (W84-A): it works, it fails now and then like the one of the
## hall (X115-A), or it is out for good. It goes in the lamp, and only for the looks: each PC runs
## its own failures.

enum State { LIT, FAULTY, OUT }

@export var state := State.LIT
@export var light: Light3D
@export var panel: MeshInstance3D
@export var halo: MeshInstance3D  ## The light in the air around it (W86-A), if it has one.

var _wait := 0.0  # s until the next failure; below zero, the failure is happening
var _material: StandardMaterial3D
var _halo_material: ShaderMaterial
var _full_light := 0.0
var _full_panel := 0.0


func _ready() -> void:
	set_process(false)
	if state == State.LIT:
		return
	_material = panel.get_active_material(0).duplicate()
	panel.material_override = _material
	if halo != null:
		_halo_material = halo.get_active_material(0).duplicate()
		halo.material_override = _halo_material
	_full_light = light.light_energy
	_full_panel = _material.emission_energy_multiplier
	if state == State.OUT:
		_material.albedo_color = _material.albedo_color.darkened(0.8)
		_show(0.0)
		return
	Options.changed.connect(_apply_options)
	_apply_options()


## With the flashing lights off in the options, the lamp stays lit (X115-A).
func _apply_options() -> void:
	_wait = _next_wait()
	_show(1.0)
	set_process(Options.flashing)


func _process(delta: float) -> void:
	_wait -= delta
	if -_wait >= LampRules.failure_seconds():
		_wait = _next_wait()
	_show(LampRules.light(-_wait))


func _show(amount: float) -> void:
	light.light_energy = _full_light * amount
	light.visible = amount > 0.0
	_material.emission_energy_multiplier = _full_panel * amount
	if halo != null:
		halo.visible = amount > 0.0
		_halo_material.set_shader_parameter(&"strength", amount)


func _next_wait() -> float:
	return randf_range(LampRules.MIN_WAIT, LampRules.MAX_WAIT)
