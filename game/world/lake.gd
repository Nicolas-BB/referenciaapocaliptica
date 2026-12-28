class_name Lake
extends Node3D
## The lake by the road, like the one of the botanical garden of Ivaiporã (W107-A), with a deck and
## the swan boats. Nobody goes into the water, neither the players nor the zombies, but the shots
## fly over it. The origin is on the ground, in the middle of the place, with the front to +Z.

const HALF := Vector2(12.0, 8.0)  # m from the middle of the water to its edge, along X and Z
const MIDDLE := 2.0  # m from the origin to the middle of the water, along Z
const SHORE := 7.0  # m from the origin to the straight side, where the deck is
const POINTS := 48
const WATER_HEIGHT := 0.03  # m
const DECK_HALF := 9.2  # m
const DECK := 2.6  # m from the water to the other side of the deck
const PLANK := 0.3  # m
const RAIL := 1.0  # m over the ground
const POST_SPACE := 1.84  # m
const STONES := 0.55  # m between two stones of the edge
const SEED := 107

const BLOCKER_HEIGHT := 4.0  # m: nobody jumps over it
const LAYER_BLOCKERS := 8  # physics layer 4: the shots go through

const WOOD := Color(0.34, 0.2, 0.13)
const STONE := Color(0.36, 0.36, 0.34)

@export var water: Material


func _ready() -> void:
	var sheet := MeshInstance3D.new()
	sheet.mesh = Roadside.flat(outline(), water)
	sheet.position.y = WATER_HEIGHT
	add_child(sheet)
	_add_blocker()
	_add_hole()
	_add_deck()
	_add_stones()


## The edge of the water, (x, z).
static func outline() -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in POINTS:
		var out := Vector2.from_angle(index * TAU / POINTS) * HALF
		points.append(Vector2(out.x, minf(out.y + MIDDLE, SHORE)))
	return points


func _add_blocker() -> void:
	var corners := PackedVector3Array()
	for point in outline():
		corners.append(Vector3(point.x, -0.2, point.y))
		corners.append(Vector3(point.x, BLOCKER_HEIGHT, point.y))
	var prism := ConvexPolygonShape3D.new()
	prism.points = corners
	var shape := CollisionShape3D.new()
	shape.shape = prism
	var body := StaticBody3D.new()
	body.name = "Blocker"
	body.collision_layer = LAYER_BLOCKERS
	body.collision_mask = 0
	body.add_child(shape)
	add_child(body)


## Takes the water out of the navigation map: no zombie walks there or comes out of it. A solid
## would not do: the map would still have the ground under it.
func _add_hole() -> void:
	var corners := PackedVector3Array()
	for point in outline():
		corners.append(Vector3(point.x, 0, point.y))
	var hole := NavigationObstacle3D.new()
	hole.name = "Hole"
	hole.vertices = corners
	hole.height = BLOCKER_HEIGHT
	hole.position.y = -1.0  # from under the ground
	hole.avoidance_enabled = false
	hole.affect_navigation_mesh = true
	hole.add_to_group(WalkMap.SOURCE_GROUP)
	add_child(hole)


## It lies on the ground, for nobody to trip on it.
func _add_deck() -> void:
	var boxes := BlockArt.new()
	var planks := roundi(2.0 * DECK_HALF / PLANK)
	for index in planks:
		var x := -DECK_HALF + (index + 0.5) * PLANK
		var paint := WOOD.lightened(0.07 * (index * 7 % 3))
		var size := Vector3(PLANK - 0.03, 0.08, DECK)
		boxes.add(Vector3(x, 0.02, SHORE + DECK / 2.0 - 0.2), size, paint)
	var posts := roundi(2.0 * DECK_HALF / POST_SPACE)
	for index in posts + 1:
		var x := -DECK_HALF + index * POST_SPACE
		boxes.add(Vector3(x, RAIL / 2.0, SHORE - 0.1), Vector3(0.1, RAIL, 0.1), WOOD.darkened(0.3))
	for height: float in [0.35, 0.65, RAIL]:
		var size := Vector3(2.0 * DECK_HALF, 0.07, 0.06)
		boxes.add(Vector3(0, height, SHORE - 0.1), size, WOOD.darkened(0.3))
	boxes.build()
	add_child(boxes)


## All around the water, but at the deck.
func _add_stones() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = SEED
	var balls := BlockArt.new()
	var edge := outline()
	for index in edge.size():
		var from := edge[index]
		var to := edge[(index + 1) % edge.size()]
		if from.y >= SHORE and to.y >= SHORE:
			continue
		var count := maxi(1, roundi(from.distance_to(to) / STONES))
		for part in count:
			var place := from.lerp(to, part / float(count))
			var size := Vector3(0.8, 0.4, 0.6) * random.randf_range(0.7, 1.2)
			var turn := Basis(Vector3.UP, random.randf() * TAU)
			var paint := STONE.darkened(random.randf() * 0.35)
			balls.add(Vector3(place.x, 0.04, place.y), size, paint, turn)
	balls.build(BlockArt.ball())
	add_child(balls)
