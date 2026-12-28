class_name BlockArt
extends MultiMeshInstance3D
## Many colored boxes, only for the looks, drawn all at once by the video card, to spare the weak
## PCs. Whoever uses it calls [method add] for each box and then [method build].

var _places: Array[Transform3D] = []
var _colors: Array[Color] = []


## A box with its middle at [param middle], turned by [param turn].
func add(middle: Vector3, size: Vector3, color: Color, turn := Basis.IDENTITY) -> void:
	_places.append(Transform3D(turn.scaled_local(size), middle))
	_colors.append(color)


func build() -> void:
	var box := BoxMesh.new()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.5
	box.material = material
	var all := MultiMesh.new()
	all.transform_format = MultiMesh.TRANSFORM_3D
	all.use_colors = true
	all.mesh = box
	all.instance_count = _places.size()
	for index in _places.size():
		all.set_instance_transform(index, _places[index])
		all.set_instance_color(index, _colors[index])
	multimesh = all
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
