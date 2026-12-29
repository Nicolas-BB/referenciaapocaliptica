class_name BarrierModel
extends Node3D
## How the [Barrier] looks (X292-A): two striped boards on metal feet, which bend, crack and hang
## as it is hit. Also the see-through one that shows where it goes (K27-A).

const FITS_COLOR := Color(0.25, 1.0, 0.45, 0.4)
const TAKEN_COLOR := Color(1.0, 0.2, 0.15, 0.4)
const TOP_TILT := 0.16  # rad, about to break
const LOW_TILT := -0.3
const LEG_TILT := 0.2

var _ghost: StandardMaterial3D

@onready var _top: MeshInstance3D = $Top
@onready var _low: MeshInstance3D = $Low
@onready var _right: Node3D = $Right
@onready var _paints: Array[ShaderMaterial] = [_top.material_override, _low.material_override]
@onready var _low_height := _low.position.y


## [param share] goes from 0, new, to 1, about to break.
func show_damage(share: float) -> void:
	for paint in _paints:
		paint.set_shader_parameter("damage", share)
	_top.rotation.z = TOP_TILT * share
	_low.rotation.z = LOW_TILT * share
	_low.position.y = _low_height - 0.12 * share
	_right.rotation.z = LEG_TILT * share


## Turns this one into the see-through one: green where it fits, red where it does not.
func show_place(fits: bool) -> void:
	if _ghost == null:
		_ghost = StandardMaterial3D.new()
		_ghost.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_ghost.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = _ghost
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ghost.albedo_color = FITS_COLOR if fits else TAKEN_COLOR
