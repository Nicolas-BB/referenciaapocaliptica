class_name GhostLook
extends RefCounted
## Turns a model into a see-through one, which shows where something goes before it is put there:
## green where it fits, red where it does not (K27-A, K28-A).

const FITS_COLOR := Color(0.25, 1.0, 0.45, 0.4)
const TAKEN_COLOR := Color(1.0, 0.2, 0.15, 0.4)

var _material := StandardMaterial3D.new()


func _init(model: Node3D) -> void:
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = _material
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func show_place(fits: bool) -> void:
	_material.albedo_color = FITS_COLOR if fits else TAKEN_COLOR
