class_name Corn
extends Node3D
## The corn that covers the open ground (W64-A, W76-A). Where it grows is in [CornRules]. The
## field is divided in square patches, and all of them draw the same few plants, turned; the
## shader hides the ones that fall on the road or on a clearing. Far patches draw simpler plants.
##
## The plants bend and rustle around the players and the zombies (N249-A), on every PC, only from
## where they already are: nothing goes through the network, and nobody bumps into the corn.
## The origin of the node is on the ground, in the middle of the city.

const GROUP := &"corn"
const SHADER := preload("res://game/world/corn.gdshader")
const RUSTLE := preload("res://assets/sounds/corn_rustle.ogg")
const PATCH := 12.0  # m
const SPACES: Array[float] = [0.55, 1.0, 2.0]  # m between two plants, from close by to afar
const ENDS: Array[float] = [20.0, 52.0, 150.0]  # m from the camera where each kind ends
const DEEP := 10.0  # m of corn all around the camera: from there, nobody sees the far plants
const BODIES := 16  # the shader moves the plants around this many, the nearest ones
const BODY_RANGE := 30.0  # m from the camera
const BEND := 0.55  # m at the top of the plants
const SHAKE := 0.13  # m
const VOICES := 5  # how many rustle at once, the nearest ones
const SMOOTH := 8.0  # 1/s: how fast the speed of a body follows what this PC sees
const JUMP := 3.0  # m in one frame: it was put somewhere else, and did not walk

var _bounds: Rect2
var _cells: PackedByteArray
var _whole: PackedByteArray  # with none of it laid down
var _picture_of_cells: ImageTexture  # what the shader reads
var _close: ShaderMaterial  # of the whole plants, the only ones that bend around the bodies
var _places := {}  # body -> where it was in the last frame
var _speeds := {}  # body -> m/s seen by this PC
var _voices: Array[AudioStreamPlayer3D] = []
var _far := Node3D.new()  # the plants seen from afar
var _kinds: Array[MultiMesh] = []  # the plants of a patch, from close by to afar


## Before entering the tree: [param bounds] is the field, as (x, z).
func grow(bounds: Rect2) -> void:
	_bounds = bounds
	_cells = CornRules.grid(bounds)
	_whole = _cells


## The corn within [param reach] m of each of the [param points], in the space of the city, goes
## down for good: the bus went over it (RF-36).
func lay_down(points: PackedVector2Array, reach: float) -> void:
	for point in points:
		CornRules.clear_circle(_cells, _bounds, point, reach)
	_show_cells()


## All of it is back, at a new match.
func stand_up() -> void:
	if _cells != _whole:
		_cells = _whole
		_show_cells()


func _show_cells() -> void:
	if _picture_of_cells != null:
		_picture_of_cells.update(_image_of_cells())


func _image_of_cells() -> Image:
	var size := CornRules.grid_size(_bounds)
	return Image.create_from_data(size.x, size.y, false, Image.FORMAT_L8, _cells)


func _enter_tree() -> void:
	add_to_group(GROUP)


## True when there are plants between two points of the map, lower than their tops.
func hides(from: Vector3, to: Vector3) -> bool:
	var steps := ceili(from.distance_to(to) / CornRules.CELL)
	for step in steps + 1:
		var point := to_local(from.lerp(to, step / float(maxi(1, steps))))
		var low := point.y < CornPlant.HEIGHT * 0.8
		if low and CornRules.grows_at(_cells, _bounds, Vector2(point.x, point.z)):
			return true
	return false


func _ready() -> void:
	var sound := RUSTLE as AudioStreamOggVorbis
	sound.loop = true
	for index in VOICES:
		var voice := AudioStreamPlayer3D.new()
		voice.stream = sound
		voice.bus = &"Effects"
		voice.max_distance = CornRules.RUSTLE_RANGE
		voice.unit_size = 4.0
		voice.pitch_scale = 0.92 + 0.05 * index
		add_child(voice)
		_voices.append(voice)
	add_child(_far)
	_plant()
	Options.changed.connect(_apply_options)
	_apply_options()


## A light PC draws half of the plants (X316-Ok). The corn hides the players just the same.
func _apply_options() -> void:
	for plants in _kinds:
		plants.visible_instance_count = (
			-1 if Options.details else ceili(plants.instance_count / 2.0)
		)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		_hush(0)
		return
	_move_plants(_bodies(delta))
	_far.visible = not _is_deep(to_local(get_viewport().get_camera_3d().global_position))


## True when the camera at [param local] is lower than the plants, with corn all around it.
func _is_deep(local: Vector3) -> bool:
	if local.y > CornPlant.HEIGHT * 0.8:
		return false
	for side in 8:
		var out := Vector2.RIGHT.rotated(side * TAU / 8.0) * DEEP
		if not CornRules.grows_at(_cells, _bounds, Vector2(local.x, local.z) + out):
			return false
	return true


## One plant alone, for the menu to draw before the match (see [MenuBackdrop]).
static func sample() -> MultiMeshInstance3D:
	var image := Image.create(1, 1, false, Image.FORMAT_L8)
	image.fill(Color.WHITE)
	var everywhere := Vector4(-1000.0, -1000.0, 2000.0, 2000.0)
	var plant := CornPlant.whole()
	plant.surface_set_material(0, material(ImageTexture.create_from_image(image), everywhere))
	var patch := MultiMesh.new()
	patch.transform_format = MultiMesh.TRANSFORM_3D
	patch.mesh = plant
	patch.instance_count = 1
	patch.set_instance_transform(0, Transform3D.IDENTITY)
	var picture := MultiMeshInstance3D.new()
	picture.multimesh = patch
	return picture


## The material of the plants, over the grid of the field.
static func material(cells: Texture2D, area: Vector4) -> ShaderMaterial:
	var made := ShaderMaterial.new()
	made.shader = SHADER
	made.set_shader_parameter("cells", cells)
	made.set_shader_parameter("area", area)
	return made


func _plant() -> void:
	var size := CornRules.grid_size(_bounds)
	_picture_of_cells = ImageTexture.create_from_image(_image_of_cells())
	var cells := _picture_of_cells
	var corner := global_transform * Vector3(_bounds.position.x, 0.0, _bounds.position.y)
	var area := Vector4(corner.x, corner.z, size.x * CornRules.CELL, size.y * CornRules.CELL)
	_close = material(cells, area)
	var still := material(cells, area)
	var plants: Array[ArrayMesh] = [CornPlant.whole(), CornPlant.clump(), CornPlant.hedge()]
	for kind in plants.size():
		plants[kind].surface_set_material(0, _close if kind == 0 else still)
		_kinds.append(_scatter(plants[kind], SPACES[kind], PATCH / 2.0 if kind == 0 else PATCH))
	var count := Vector2i((_bounds.size / PATCH).ceil())
	for row in count.y:
		for column in count.x:
			var part := Rect2(_bounds.position + Vector2(column, row) * PATCH, Vector2.ONE * PATCH)
			if CornRules.grows_in(_cells, _bounds, part):
				_add_patch(part, _kinds, (row * 7 + column * 3) % 4)


## One patch of plants, with [param size] m on each side and [param space] m from one plant to the
## next, more or less. Always the same ones, on every PC.
func _scatter(plant: ArrayMesh, space: float, size: float) -> MultiMesh:
	var random := RandomNumberGenerator.new()
	random.seed = 404
	var side := roundi(size / space)
	var patch := MultiMesh.new()
	patch.transform_format = MultiMesh.TRANSFORM_3D
	patch.mesh = plant
	patch.instance_count = side * side
	for index in side * side:
		var cell := Vector2(index % side, floori(index / float(side)))
		var place := (cell + Vector2(random.randf(), random.randf())) / side - Vector2.ONE * 0.5
		var turned := Basis(Vector3.UP, random.randf() * TAU)
		var tall := Vector3(1.0, random.randf_range(0.86, 1.1), 1.0)
		var at := Vector3(place.x, 0.0, place.y) * size
		var slot := CornRules.slot_of(index, side)
		patch.set_instance_transform(slot, Transform3D(turned.scaled(tall), at))
	return patch


## The plants of one patch, of the three kinds. The whole ones are the heaviest, so they go in four
## smaller pieces: the ones out of the screen are not drawn. They show up when the camera gets too
## close for the simpler ones.
func _add_patch(part: Rect2, kinds: Array[MultiMesh], quarter: int) -> void:
	var clump := _picture(kinds[1], part, quarter)
	clump.visibility_range_begin = ENDS[0]
	clump.visibility_range_end = ENDS[1]
	add_child(clump)  # never hidden: the whole plants below would show up from any distance
	var hedge := _picture(kinds[2], part, quarter)
	hedge.visibility_range_begin = ENDS[1]
	hedge.visibility_range_end = ENDS[2]
	_far.add_child(hedge)
	for index in 4:
		var corner := part.position + Vector2(index % 2, floori(index / 2.0)) * PATCH / 2.0
		var piece := Rect2(corner, part.size / 2.0)
		if CornRules.grows_in(_cells, _bounds, piece):
			var whole := _picture(kinds[0], piece, quarter + index)
			add_child(whole)
			whole.visibility_parent = whole.get_path_to(clump)


func _picture(plants: MultiMesh, part: Rect2, quarter: int) -> MultiMeshInstance3D:
	var middle := part.get_center()
	var patch := MultiMeshInstance3D.new()
	patch.multimesh = plants
	patch.position = Vector3(middle.x, 0.0, middle.y)
	patch.rotation.y = quarter * PI / 2.0
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return patch


## The players and the zombies in the corn, near the camera, the nearest ones first.
func _bodies(delta: float) -> Array[Node3D]:
	var camera := get_viewport().get_camera_3d().global_position
	var found: Array[Node3D] = []
	var places := {}
	var speeds := {}
	var all := get_tree().get_nodes_in_group(Player.GROUP)
	all.append_array(get_tree().get_nodes_in_group(Zombie.GROUP))
	for body: Node3D in all:
		var at := body.global_position
		if at.distance_to(camera) > BODY_RANGE:
			continue
		places[body] = at
		var moved: float = at.distance_to(_places.get(body, at))
		var now := moved / maxf(delta, 0.001) if moved < JUMP else 0.0
		speeds[body] = lerpf(_speeds.get(body, 0.0), now, minf(1.0, SMOOTH * delta))
		var local := to_local(at)
		if absf(local.y) < 1.5 and CornRules.grows_at(_cells, _bounds, Vector2(local.x, local.z)):
			found.append(body)
	_places = places
	_speeds = speeds
	found.sort_custom(
		func(a: Node3D, b: Node3D) -> bool:
			return places[a].distance_squared_to(camera) < places[b].distance_squared_to(camera)
	)
	return found


func _move_plants(found: Array[Node3D]) -> void:
	var values := PackedVector4Array()
	values.resize(BODIES)
	var rustling := 0
	for index in mini(found.size(), BODIES):
		var body := found[index]
		var amount := CornRules.shake(_speeds[body])
		var at := body.global_position
		values[index] = Vector4(at.x, at.z, BEND, SHAKE * amount)
		if amount > 0.0 and rustling < VOICES:
			_rustle(_voices[rustling], at, amount)
			rustling += 1
	_close.set_shader_parameter("bodies", values)
	_close.set_shader_parameter("body_count", mini(found.size(), BODIES))
	_hush(rustling)


func _rustle(voice: AudioStreamPlayer3D, at: Vector3, amount: float) -> void:
	voice.global_position = at + Vector3.UP
	voice.volume_db = CornRules.rustle_db(amount)
	if not voice.playing:
		voice.play(randf() * RUSTLE.get_length())


## Stops the voices from [param first] on.
func _hush(first: int) -> void:
	for index in range(first, VOICES):
		if _voices[index].playing:
			_voices[index].stop()
