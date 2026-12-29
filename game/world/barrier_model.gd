class_name BarrierModel
extends Node3D
## How the [Barrier] looks (X292-A): two striped boards on metal feet, which bend, crack and hang
## as it is hit. Also the see-through one that shows where it goes (K27-A), see [GhostLook].

const TOP_TILT := 0.16  # rad, about to break
const LOW_TILT := -0.3
const LEG_TILT := 0.2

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
