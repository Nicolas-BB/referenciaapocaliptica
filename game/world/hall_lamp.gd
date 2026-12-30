class_name HallLamp
extends Node3D
## A ceiling lamp that still works, weak (X116-A). A faulty one fails now and then (X115-A).
## Each PC runs its own failures: they are only for the looks.

@export var faulty := false

## True while the internet is back (N284-A): even a faulty one stays lit.
var repaired := false:
	set = _set_repaired

var _wait := 0.0  # s until the next failure; below zero, the failure is happening

@onready var _light: SpotLight3D = $Light
@onready var _panel: StandardMaterial3D = ($Panel as MeshInstance3D).material_override
@onready var _full_light := _light.light_energy
@onready var _full_panel := _panel.emission_energy_multiplier


func _ready() -> void:
	Options.changed.connect(_apply_options)
	_apply_options()


## With the flashing lights off in the options, the lamp stays lit (X115-A).
func _apply_options() -> void:
	_wait = _next_wait()
	_show(1.0)
	set_process(faulty and Options.flashing and not repaired)


func _set_repaired(value: bool) -> void:
	repaired = value
	if is_node_ready():
		_apply_options()


func _process(delta: float) -> void:
	_wait -= delta
	if -_wait >= LampRules.failure_seconds():
		_wait = _next_wait()
	_show(LampRules.light(-_wait))


func _show(light: float) -> void:
	_light.light_energy = _full_light * light
	_panel.emission_energy_multiplier = _full_panel * light


func _next_wait() -> float:
	return randf_range(LampRules.MIN_WAIT, LampRules.MAX_WAIT)
