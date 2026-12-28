class_name Mist
extends Node3D
## The low mist on the ground of the stops (W86-A), only for the looks, on each PC. All the puffs of
## a stop are drawn at once. None goes where the bus stops nor under a roof. The origin of the node
## is on the ground, in the middle of the city.

const SHADER := preload("res://game/world/mist.gdshader")
const PUFFS := 34  # tried at each stop; the ones under a roof are left out
const SEED := 86
const WIDTH := Vector2(6.0, 10.0)  # m, from the smallest to the largest
const HEIGHT := Vector2(0.8, 1.5)  # m
const BUS_LANE := 7.0  # m to each side of the middle of the bus: half of it, a puff and its drift
const FAR := 70.0  # m
const CLOUDS := 64  # pixels of the picture of the clouds

static var _material: ShaderMaterial = null

var _waiting := 3  # frames: the roofs only stop a ray after the map is ready


func _physics_process(_delta: float) -> void:
	_waiting -= 1
	if _waiting > 0:
		return
	set_physics_process(false)
	for stop in BusRoute.STOPS.size():
		_cover(BusRoute.stop_pose(stop), places(stop))


## Where the puffs of the stop [param stop] may be, in the space of the bus standing there.
static func places(stop: int) -> Array[Vector3]:
	var random := RandomNumberGenerator.new()
	random.seed = SEED + stop
	var area := CornRules.clearing(stop)
	var found: Array[Vector3] = []
	for index in PUFFS:
		var x := random.randf_range(area.position.x, area.end.x)
		var z := random.randf_range(area.position.y, area.end.y)
		if absf(x) > BUS_LANE:
			found.append(Vector3(x, 0.0, z))
	return found


## One puff alone, for the menu to draw before the match (see [MenuBackdrop]).
static func sample() -> MeshInstance3D:
	var picture := MeshInstance3D.new()
	picture.mesh = _puff()
	return picture


func _cover(bus: Transform3D, spots: Array[Vector3]) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = SEED
	var free: Array[Transform3D] = []
	for spot in spots:
		var size := random.randf()
		var width := lerpf(WIDTH.x, WIDTH.y, size)
		var place := bus * spot
		if _is_free(global_transform * place, width / 2.0):
			var scaled := Vector3(width, lerpf(HEIGHT.x, HEIGHT.y, size), 1.0)
			free.append(Transform3D(Basis.from_scale(scaled), place))
	var puffs := MultiMesh.new()
	puffs.transform_format = MultiMesh.TRANSFORM_3D
	puffs.mesh = _puff()
	puffs.instance_count = free.size()
	for index in free.size():
		puffs.set_instance_transform(index, free[index])
	var picture := MultiMeshInstance3D.new()
	picture.multimesh = puffs
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	picture.visibility_range_end = FAR
	picture.extra_cull_margin = WIDTH.y
	add_child(picture)


## True when neither the middle of a puff nor its sides, with the drift, are under a roof.
func _is_free(point: Vector3, half: float) -> bool:
	var reach := half + 1.6
	for side: Vector3 in [Vector3.ZERO, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		if OpenArea.is_covered(get_world_3d(), point + side * reach):
			return false
	return true


## A square of 1 m standing on the ground.
static func _puff() -> QuadMesh:
	if _material == null:
		var noise := FastNoiseLite.new()
		noise.frequency = 0.05
		_material = ShaderMaterial.new()
		_material.shader = SHADER
		var image := noise.get_seamless_image(CLOUDS, CLOUDS)
		image.generate_mipmaps()
		_material.set_shader_parameter(&"clouds", ImageTexture.create_from_image(image))
	return puff_of(_material)


## The same square, of another [param material] that uses [constant SHADER].
static func puff_of(material: ShaderMaterial) -> QuadMesh:
	var quad := QuadMesh.new()
	quad.center_offset = Vector3.UP * 0.5
	quad.material = material
	return quad


## A copy of the material of the mist, for something else to have its own color and strength.
static func new_material() -> ShaderMaterial:
	_puff()  # makes the first one, with its picture
	return _material.duplicate() as ShaderMaterial
