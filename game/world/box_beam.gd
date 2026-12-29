class_name BoxBeam
extends MeshInstance3D
## The beam of light in the sky over the mystery box, to find it from anywhere on the map (W112-A).
## It starts over the roofs, so it is not seen from inside. Like the power tower, from afar its
## picture is brought closer and shrunk, because the camera does not see that far. All of it is
## local on each PC.

@export var box: Node3D

@onready var _paint: ShaderMaterial = get_active_material(0)


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var eye := camera.global_position
	var place := box.global_position
	var size := TowerRules.nearer(Vector2(eye.x - place.x, eye.z - place.z).length(), camera.far)
	global_transform = Transform3D(Basis.from_scale(Vector3.ONE * size), eye + (place - eye) * size)
	var fog := get_tree().get_first_node_in_group(Fog.GROUP) as Fog
	var fogged := fog.shown if fog != null else 0.0
	_paint.set_shader_parameter(&"strength", lerpf(1.0, BoxRules.BEAM_FOG_LIGHT, fogged))
