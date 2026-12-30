class_name ElectricRing
extends MeshInstance3D
## The electricity that closes the fence of the tower during the [Siege] (N299-A): a wall of thin
## blue arcs that crawl along it. It never flashes: it lights up and goes out little by little.
## Its corners are in the same places as the posts of the [WireFence].

const SHADER := preload("res://game/world/electric_ring.gdshader")
const SIDES := WireFence.PANELS
const HEIGHT := 2.6  # m
const FADE := 0.8  # s to light up, and to go out

var lit := false

var _power := 0.0
var _material := ShaderMaterial.new()


func _ready() -> void:
	_material.shader = SHADER
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visible = false


## One side of it alone, for the menu to draw before the match (see [MenuBackdrop]).
static func sample() -> MeshInstance3D:
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("power", 1.0)
	var picture := MeshInstance3D.new()
	picture.mesh = QuadMesh.new()
	picture.material_override = material
	return picture


static func corner(index: int, radius: float) -> Vector3:
	var out := Vector2.from_angle(index * TAU / SIDES) * radius
	return Vector3(out.x, 0.0, out.y)


func build(radius: float) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in SIDES:
		var from := corner(index, radius)
		var to := corner(index + 1, radius)
		var length := from.distance_to(to)
		var corners: Array[Vector3] = [
			from, to, from + Vector3.UP * HEIGHT, to + Vector3.UP * HEIGHT
		]
		var places: Array[Vector2] = [
			Vector2(index * length, 1.0),
			Vector2((index + 1) * length, 1.0),
			Vector2(index * length, 0.0),
			Vector2((index + 1) * length, 0.0),
		]
		for point: int in [0, 1, 2, 1, 3, 2]:
			tool.set_uv(places[point])
			tool.add_vertex(corners[point])
	tool.set_material(_material)
	mesh = tool.commit()


func _process(delta: float) -> void:
	_power = move_toward(_power, 1.0 if lit else 0.0, delta / FADE)
	visible = _power > 0.0
	if visible:
		_material.set_shader_parameter("power", _power)
