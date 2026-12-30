class_name StreetTree
extends StaticBody3D
## A big tree by the street (W114-A), built by code: its crown leans over the road, to +X, high
## enough for the bus. The shots, the players and the zombies only hit the trunk. Every tree of the
## same [member kind] shares one mesh. The origin is on the ground, in the middle of the trunk.

const KINDS := 2
const FORK := Vector3(0.35, 3.0, 0.0)  # m, where the trunk splits
const TRUNK := Vector2(0.62, 0.42)  # m wide, on the ground and at the fork
const BRANCHES := 9
const REACH := Vector2(2.9, 4.6)  # m of each branch to the side, the least and the most
const LEAN := 3.0  # m of the crown towards the road
const CLUMP := Vector2(2.7, 3.6)  # m wide
const LEAVES := 60  # in each clump
const LEAF := Vector2(0.74, 0.38)  # m, length and width: a few real leaves together
const LOWEST := 4.0  # m from the ground to the lowest leaf: over the bus

const BARK := Color(0.33, 0.27, 0.22)
const DARK := Color(0.19, 0.29, 0.15)
const LIGHT := Color(0.46, 0.6, 0.28)

static var _woods: Dictionary[int, ArrayMesh] = {}
static var _crowns: Dictionary[int, ArrayMesh] = {}
static var _paint: ShaderMaterial

@export_range(0, 1) var kind := 0
@export var bark: Material


func _ready() -> void:
	if not _woods.has(kind):
		_grow(kind, bark)
	var wood := MeshInstance3D.new()
	wood.mesh = _woods[kind]
	add_child(wood)
	var crown := MeshInstance3D.new()
	crown.mesh = _crowns[kind]
	crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(crown)


## The material of the leaves, also of the weeds (see [Kerb]).
static func paint() -> ShaderMaterial:
	if _paint == null:
		_paint = ShaderMaterial.new()
		_paint.shader = preload("res://game/world/leaves.gdshader")
	return _paint


## The lowest and the highest point of the leaves of a [param tree_kind], in m, once it grew.
static func crown_box(tree_kind: int) -> AABB:
	return _crowns[tree_kind].get_aabb()


## One leaf alone, for the menu to draw before the match (see [MenuBackdrop]).
static func sample() -> MeshInstance3D:
	var tool := SolidTool.new()
	tool.add_triangle(Vector3.ZERO, Vector3.RIGHT, Vector3.UP, Vector3.UP, DARK)
	var picture := MeshInstance3D.new()
	picture.mesh = tool.commit(paint())
	return picture


static func _grow(tree_kind: int, bark_material: Material) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 114 + tree_kind
	var wood := SolidTool.new()
	var leaves := SolidTool.new()
	var knee := Vector3(0.1, 1.5, 0.12)
	var middle := lerpf(TRUNK.x, TRUNK.y, 0.5)
	wood.add_rod(Vector3.DOWN * 0.1, knee, Vector2(TRUNK.x, middle), BARK, 9, false)
	wood.add_rod(knee, FORK, Vector2(middle, TRUNK.y), BARK, 9, false)
	for root in 4:
		var out := Vector3(0.62, 0, 0).rotated(Vector3.UP, root * TAU / 4.0 + 0.5)
		wood.add_rod(out, Vector3.UP * 0.55, Vector2(0.1, 0.42), BARK, 6, false)
	var heart := FORK + Vector3(LEAN, 3.2, 0)
	for index in BRANCHES:
		var turn := index * TAU / BRANCHES + random.randf_range(-0.25, 0.25)
		var away := random.randf_range(REACH.x, REACH.y)
		var tip := FORK + Vector3(cos(turn) * away + LEAN, 0, sin(turn) * away)
		tip.y = random.randf_range(5.7, 7.2)
		var bend := FORK.lerp(tip, 0.45) + Vector3.UP * 0.5
		wood.add_rod(FORK + Vector3.DOWN * 0.15, bend, Vector2(0.27, 0.17), BARK, 6, false)
		wood.add_rod(bend, tip, Vector2(0.17, 0.05), BARK, 5, false)
		_add_clump(leaves, random, tip, heart)
	for index in 5:
		var place := heart + Vector3(1.8, 1.0, 0).rotated(Vector3.UP, index * TAU / 5.0 + 0.7)
		_add_clump(leaves, random, place, heart)
	_woods[tree_kind] = wood.commit(bark_material)
	_crowns[tree_kind] = leaves.commit(paint())


## A round bunch of leaves, with a dark lump inside, so that nobody sees through it.
static func _add_clump(
	leaves: SolidTool, random: RandomNumberGenerator, middle: Vector3, heart: Vector3
) -> void:
	var size := random.randf_range(CLUMP.x, CLUMP.y)
	leaves.add_ball(middle, Vector3(size, size * 0.66, size) * 0.72, DARK.darkened(0.35), 6)
	for index in LEAVES:
		# Spread evenly over the ball.
		var up := 1.0 - 2.0 * (index + 0.5) / LEAVES
		var turn := index * 2.39996
		var out := Vector3(cos(turn), 0, sin(turn)) * sqrt(1.0 - up * up) + Vector3.UP * up
		var place := middle + out * Vector3(1, 0.72, 1) * size * random.randf_range(0.36, 0.55)
		if place.y < LOWEST + LEAF.x:
			continue
		var along := (out + _roll(random) * 0.9 + Vector3.DOWN * 0.35).normalized() * LEAF.x
		var across := along.cross(out + _roll(random) * 0.6).normalized() * LEAF.y / 2.0
		# The light sees a round crown, not each leaf.
		var normal := (out + (place - heart).normalized() + Vector3.UP * 0.4).normalized()
		var color := DARK.lerp(LIGHT, clampf(0.35 + 0.35 * up + random.randf() * 0.4, 0.0, 1.0))
		var bend := place + along * 0.45
		leaves.add_triangle(place, bend + across, bend - across, normal, color)
		leaves.add_triangle(bend - across, bend + across, place + along, normal, color)


static func _roll(random: RandomNumberGenerator) -> Vector3:
	return Vector3(random.randf_range(-1, 1), random.randf_range(-1, 1), random.randf_range(-1, 1))
