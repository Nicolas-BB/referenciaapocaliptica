class_name BlockArt
extends MultiMeshInstance3D
## Many colored boxes, only for the looks, drawn all at once by the video card, to spare the weak
## PCs. Whoever uses it calls [method add] for each box and then [method build].

const PLASTER := preload("res://assets/textures/plaster.webp")
const TILE := 0.4  # of the texture, for each m
const LIGHTER := 1.3  # the texture is a little dark

## True for the grain of the walls (RF-73); false for what moves or is smooth: the grain stays still
## in the world.
var grainy := true
var _places: Array[Transform3D] = []
var _colors: Array[Color] = []


## A box with its middle at [param middle], turned by [param turn].
func add(middle: Vector3, size: Vector3, color: Color, turn := Basis.IDENTITY) -> void:
	_places.append(Transform3D(turn.scaled_local(size), middle))
	_colors.append(color)


## Where each one is, its size included: a block of 1 m, moved by it.
func places() -> Array[Transform3D]:
	return _places


## Draws them all, as boxes or as another [param shape] that fills the same place.
func build(shape: PrimitiveMesh = BoxMesh.new()) -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.5
	if grainy:
		material.albedo_texture = PLASTER
		material.albedo_color = Color(LIGHTER, LIGHTER, LIGHTER)
		material.uv1_scale = Vector3.ONE * TILE
		material.uv1_triplanar = true
		material.uv1_world_triplanar = true
		material.roughness = 0.8
	shape.material = material
	var all := MultiMesh.new()
	all.transform_format = MultiMesh.TRANSFORM_3D
	all.use_colors = true
	all.mesh = shape
	all.instance_count = _places.size()
	for index in _places.size():
		all.set_instance_transform(index, _places[index])
		all.set_instance_color(index, _colors[index])
	multimesh = all
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## A ball 1 m wide, with few sides, for [method build].
static func ball() -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 10
	mesh.rings = 5
	return mesh


## A standing cylinder, 1 m wide and 1 m tall, for [method build].
static func rod() -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.5
	mesh.bottom_radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 14
	mesh.rings = 1
	return mesh
