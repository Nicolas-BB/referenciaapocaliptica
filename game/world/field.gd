class_name Field
extends Node3D
## The open ground around the road (W63-A), all of it built by code from two rectangles: the
## ground, the [Corn] on it, the fence at its end (see [FieldEdge]), the pieces of the navigation
## map and the places where the zombies come out of the ground. The regions of the city only lie on
## it, turned to any side.
## The origin of the node is on the ground, in the middle of the city.

const TILE := 32.0  # m: each tile of the picture only gets the light of 8 lamps
const PIECE := 56.0  # m of each piece of the navigation map
## m under the ground: the picture stays under the floors that lie on it, and never flickers.
const SUNK := 0.03
const LAYER_WORLD := 1

## Where it goes, (x, z) in m.
@export var bounds := Rect2(-200, -212, 338.6, 416)
## The place of the first stop, inside the bounds: the map that receives the city brings its own
## piece of the navigation map and its own places for the zombies to come out.
@export var first_stop := Rect2(100.6, -20, 38, 40)
@export var ground: Material
@export var wood: Material  # of the fence


func _ready() -> void:
	_build_ground()
	var edge := FieldEdge.new()
	edge.surround(bounds, wood, ground)
	add_child(edge)
	var corn := Corn.new()
	corn.grow(bounds)
	add_child(corn)
	for part in around(bounds, first_stop):
		_add_area(part)
		for piece in split(part, PIECE):
			_add_walk_map(piece)


## [param whole] without [param hole], which touches its east side: one rectangle to the west of
## the hole, one to the north and one to the south.
static func around(whole: Rect2, hole: Rect2) -> Array[Rect2]:
	var east := whole.end.x - hole.position.x
	return [
		Rect2(whole.position, Vector2(hole.position.x - whole.position.x, whole.size.y)),
		Rect2(hole.position.x, whole.position.y, east, hole.position.y - whole.position.y),
		Rect2(hole.position.x, hole.end.y, east, whole.end.y - hole.end.y),
	]


## [param whole] in equal pieces of [param side] m, or a little less, on each side.
static func split(whole: Rect2, side: float) -> Array[Rect2]:
	var count := Vector2i(ceili(whole.size.x / side), ceili(whole.size.y / side))
	var size := whole.size / Vector2(count)
	var pieces: Array[Rect2] = []
	for row in count.y:
		for column in count.x:
			pieces.append(Rect2(whole.position + size * Vector2(column, row), size))
	return pieces


func _build_ground() -> void:
	for tile in split(bounds, TILE):
		var plane := PlaneMesh.new()
		plane.size = tile.size
		var picture := MeshInstance3D.new()
		picture.mesh = plane
		picture.material_override = ground
		picture.position = _middle(tile, -SUNK)
		add_child(picture)
	_add_box(_middle(bounds, -0.5), Vector3(bounds.size.x, 1.0, bounds.size.y))


func _add_box(middle: Vector3, size: Vector3) -> void:
	var box := BoxShape3D.new()
	box.size = size
	var shape := CollisionShape3D.new()
	shape.shape = box
	var body := StaticBody3D.new()
	body.collision_layer = LAYER_WORLD
	body.collision_mask = 0
	body.position = middle
	body.add_to_group(WalkMap.SOURCE_GROUP)
	body.add_child(shape)
	add_child(body)


func _add_area(part: Rect2) -> void:
	var area := OpenArea.new()
	area.size = part.size
	area.position = _middle(part, 0.0)
	add_child(area)


func _add_walk_map(part: Rect2) -> void:
	var piece := WalkMap.new()
	piece.size = part.size
	piece.in_background = true
	piece.position = _middle(part, 0.0)
	add_child(piece)


func _middle(part: Rect2, height: float) -> Vector3:
	var middle := part.get_center()
	return Vector3(middle.x, height, middle.y)
