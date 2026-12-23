class_name FieldEdge
extends Node3D
## The end of the map (W65-A): a wooden fence with a bank of earth behind it, built by code around
## the [Field]. What stops the players is a wall that is not seen, at the fence: nobody jumps over
## it. The origin of the node is on the ground, in the middle of the city.

const PIECE := 32.0  # m of each mesh: it only gets the light of 8 lamps
const POST_SPACE := 3.2  # m
const POST := Vector3(0.14, 1.35, 0.14)  # m
const RAILS: Array[float] = [0.45, 0.8, 1.15]  # m over the ground
const RAIL_SIZE := Vector2(0.09, 0.04)  # m, height and width
## The side of the bank, (m from the fence outwards, m over the ground): too steep to climb.
const BANK: Array[Vector2] = [
	Vector2(0.7, -0.1), Vector2(2.0, 1.5), Vector2(4.0, 3.0), Vector2(7.0, 3.8), Vector2(12.0, 4.0)
]
const BANK_STEP := 4.0  # m between two rows of points
const BANK_ROUGH := 0.45  # m the points go up or down
const WALL_HEIGHT := 6.0  # m
const WALL_WIDTH := 1.0  # m

var _bounds: Rect2
var _wood: Material
var _earth: Material


## Before entering the tree: [param bounds] is the field, as (x, z).
func surround(bounds: Rect2, wood: Material, earth: Material) -> void:
	_bounds = bounds
	_wood = wood
	_earth = earth


func _ready() -> void:
	var middle := _bounds.get_center()
	for side in 4:
		var turn := Basis(Vector3.UP, side * PI / 2.0)
		var is_long := side % 2 == 0  # north and south go along X
		var length := _bounds.size.x if is_long else _bounds.size.y
		var away := (_bounds.size.y if is_long else _bounds.size.x) / 2.0
		var side_node := Node3D.new()
		# In the space of a side, the fence goes along X, and outwards is -Z.
		side_node.transform = Transform3D(
			turn, Vector3(middle.x, 0, middle.y) + turn * Vector3(0, 0, -away)
		)
		add_child(side_node)
		_build_side(side_node, length)


func _build_side(side: Node3D, length: float) -> void:
	_add_wall(side, length)
	var count := ceili(length / PIECE)
	var size := length / count
	for index in count:
		var from := -length / 2.0 + index * size
		_add_picture(side, _fence(from, size), _wood)
	var last := BANK[-1].x
	var whole := length + 2.0 * last  # over the corners
	count = ceili(whole / PIECE)
	for index in count:
		var from := -whole / 2.0 + index * whole / count
		_add_picture(side, _bank(from, whole / count), _earth)


func _add_picture(side: Node3D, mesh: ArrayMesh, material: Material) -> void:
	mesh.surface_set_material(0, material)
	var picture := MeshInstance3D.new()
	picture.mesh = mesh
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	side.add_child(picture)


func _add_wall(side: Node3D, length: float) -> void:
	var box := BoxShape3D.new()
	box.size = Vector3(length + 2.0 * WALL_WIDTH, WALL_HEIGHT, WALL_WIDTH)
	var shape := CollisionShape3D.new()
	shape.shape = box
	var body := StaticBody3D.new()
	body.collision_layer = Field.LAYER_WORLD
	body.collision_mask = 0
	body.position = Vector3(0, WALL_HEIGHT / 2.0, -WALL_WIDTH / 2.0)
	body.add_to_group(WalkMap.SOURCE_GROUP)
	body.add_child(shape)
	side.add_child(body)


func _fence(from: float, length: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var posts := roundi(length / POST_SPACE)
	for index in posts:
		var along := from + (index + 0.5) * length / posts
		_add_box(tool, Vector3(along, POST.y / 2.0, 0), POST)
	for height in RAILS:
		var size := Vector3(length, RAIL_SIZE.x, RAIL_SIZE.y)
		_add_box(tool, Vector3(from + length / 2.0, height, POST.z / 2.0), size)
	return tool.commit()


func _add_box(tool: SurfaceTool, middle: Vector3, size: Vector3) -> void:
	var box := BoxMesh.new()
	box.size = size
	tool.append_from(box, 0, Transform3D(Basis(), middle))


func _bank(from: float, length: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(0)
	var rows := ceili(length / BANK_STEP)
	for row in rows + 1:
		var along := from + length * row / rows
		for point in BANK:
			tool.add_vertex(_bank_point(along, point))
	for row in rows:
		for step in BANK.size() - 1:
			var first := row * BANK.size() + step
			var next := first + BANK.size()
			for index: int in [first, first + 1, next, next, first + 1, next + 1]:
				tool.add_index(index)
	tool.generate_normals()
	return tool.commit()


## A point of the bank, a bit higher or lower than its neighbours, always the same.
func _bank_point(along: float, point: Vector2) -> Vector3:
	var rough := sin(along * 0.37 + point.x) * sin(along * 0.13 + point.x * 2.0) * BANK_ROUGH
	return Vector3(along, point.y + rough * minf(1.0, maxf(0.0, point.y)), -point.x)
