class_name Kerb
extends Node3D
## The stones between the street and the sidewalk, with weeds growing by them (W114-A), only for
## the looks: nobody trips on it. It goes along Z, with the street at the side -X, and the origin
## is on the ground, in its middle. Without [member stones], only the weeds grow, such as at the
## back of a sidewalk.

const STONE := Vector3(0.16, 0.11, 0.98)  # m
const PAINT := Color(0.46, 0.45, 0.42)
const BLADES := 7  # in each weed
const GREEN := Color(0.38, 0.52, 0.22)
const DRY := Color(0.62, 0.56, 0.32)

@export var length := 40.0  # m
@export var stones := true
## Where a car goes in: from and to, in m along Z. There, the stones are lower.
@export var entrances: Array[Vector2] = []
## Where nothing grows: from and to, in m along Z.
@export var bare: Array[Vector2] = []
@export var weeds := 90
@export var tall := 0.32  # m of the tallest weed
@export var spread := 0.25  # m to each side of the stones where they grow
@export var random_seed := 1
@export var stone_material: Material


func _ready() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = random_seed
	if stones:
		_add_stones(random)
	_add_weeds(random)


func _add_stones(random: RandomNumberGenerator) -> void:
	var tool := SolidTool.new()
	for index in int(length):
		var along := index + 0.5 - length / 2.0
		var height := 0.03 if _is_in(entrances, along) else STONE.y
		var size := Vector3(STONE.x, height + 0.1, STONE.z)
		var turn := Basis(Vector3.UP, random.randf_range(-0.02, 0.02))
		var color := PAINT.darkened(random.randf() * 0.25)
		tool.add_box(Vector3(0, (height - 0.1) / 2.0, along), size, color, turn)
	_show(tool.commit(stone_material))


func _add_weeds(random: RandomNumberGenerator) -> void:
	var tool := SolidTool.new()
	for index in weeds:
		var along := random.randf_range(-length, length) / 2.0
		if _is_in(entrances, along) or _is_in(bare, along):
			continue
		var side := random.randf_range(0.6, 1.0) * spread * (1.0 if random.randf() < 0.5 else -1.0)
		var height := tall * random.randf_range(0.35, 1.0)
		var color := GREEN.lerp(DRY, random.randf())
		add_weed(tool, random, Vector3(side, 0, along), height, color)
	_show(tool.commit(StreetTree.paint()))


## One weed with its foot at [param foot], also for the road (see [RoadEdges]).
static func add_weed(
	tool: SolidTool,
	random: RandomNumberGenerator,
	foot: Vector3,
	height: float,
	color: Color,
	wide := 0.07,  # of each blade, for each m of height
) -> void:
	var dark := Color(color.darkened(0.45), 0.0)
	for index in BLADES:
		var out := Vector3.RIGHT.rotated(Vector3.UP, index * 2.4 + random.randf())
		var across := out.cross(Vector3.UP) * height * wide
		var top := height * random.randf_range(0.6, 1.0)
		var bend := foot + out * top * 0.25 + Vector3.UP * top * 0.65
		var tip := foot + out * top * random.randf_range(0.5, 0.9) + Vector3.UP * top
		tool.add_triangle(foot - across, foot + across, bend, Vector3.UP, dark)
		tool.add_triangle(bend - across, bend + across, tip, Vector3.UP, Color(color, 0.4))


func _show(mesh: ArrayMesh) -> void:
	var picture := MeshInstance3D.new()
	picture.mesh = mesh
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(picture)


static func _is_in(parts: Array[Vector2], along: float) -> bool:
	return parts.any(func(part: Vector2) -> bool: return along > part.x and along < part.y)
