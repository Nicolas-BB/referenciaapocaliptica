class_name Bus
extends StaticBody3D
## The bus that goes round the map (PES-49), for now made of boxes. Its place depends only on
## the clock (see [BusRules]): every PC moves its own bus, and the Synchronizer node sends the
## clock of the server four times a second, so all of them show it in the same place.
##
## It moves before the players (see process_physics_priority) and takes along the ones inside
## (K19-Ok). The others on its way are pushed by its walls, with no damage (N90-A).

const GROUP := &"buses"

const BODY_COLOR := Color(0.95, 0.7, 0.1)
const ROOF_COLOR := Color(0.9, 0.9, 0.88)
const FLOOR_COLOR := Color(0.2, 0.2, 0.22)
## The boxes of the bus: the middle, the size and the color. The windows have no glass, and the
## right side has two openings of 1.6 m with no door, one at the front and one at the back
## (W44-A). The floor is low enough to walk in.
const PARTS := [
	[Vector3(0, 0.04, 0), Vector3(3, 0.08, 9), FLOOR_COLOR],
	[Vector3(0, 2.65, 0), Vector3(3, 0.1, 9), ROOF_COLOR],
	# Over the windows and the doors.
	[Vector3(-1.45, 2.35, 0), Vector3(0.1, 0.5, 9), BODY_COLOR],
	[Vector3(1.45, 2.35, 0), Vector3(0.1, 0.5, 9), BODY_COLOR],
	[Vector3(0, 2.35, -4.45), Vector3(2.8, 0.5, 0.1), BODY_COLOR],
	[Vector3(0, 2.35, 4.45), Vector3(2.8, 0.5, 0.1), BODY_COLOR],
	# Under the windows.
	[Vector3(-1.45, 0.475, 0), Vector3(0.1, 0.95, 9), BODY_COLOR],
	[Vector3(0, 0.475, -4.45), Vector3(2.8, 0.95, 0.1), BODY_COLOR],
	[Vector3(0, 0.475, 4.45), Vector3(2.8, 0.95, 0.1), BODY_COLOR],
	[Vector3(1.45, 0.475, -4.25), Vector3(0.1, 0.95, 0.5), BODY_COLOR],
	[Vector3(1.45, 0.475, -0.4), Vector3(0.1, 0.95, 4), BODY_COLOR],
	[Vector3(1.45, 0.475, 3.85), Vector3(0.1, 0.95, 1.3), BODY_COLOR],
	# Between the windows: the corners, the left side and the sides of the doors.
	[Vector3(-1.45, 1.525, -4.45), Vector3(0.1, 1.15, 0.1), BODY_COLOR],
	[Vector3(-1.45, 1.525, -1.5), Vector3(0.1, 1.15, 0.1), BODY_COLOR],
	[Vector3(-1.45, 1.525, 1.5), Vector3(0.1, 1.15, 0.1), BODY_COLOR],
	[Vector3(-1.45, 1.525, 4.45), Vector3(0.1, 1.15, 0.1), BODY_COLOR],
	[Vector3(1.45, 1.525, -4.45), Vector3(0.1, 1.15, 0.1), BODY_COLOR],
	[Vector3(1.45, 1.525, -4.05), Vector3(0.1, 1.15, 0.1), BODY_COLOR],
	[Vector3(1.45, 1.525, -2.35), Vector3(0.1, 1.15, 0.1), BODY_COLOR],
	[Vector3(1.45, 1.525, 1.55), Vector3(0.1, 1.15, 0.1), BODY_COLOR],
	[Vector3(1.45, 1.525, 3.25), Vector3(0.1, 1.15, 0.1), BODY_COLOR],
	[Vector3(1.45, 1.525, 4.45), Vector3(0.1, 1.15, 0.1), BODY_COLOR],
]

## The clock of the server, in s. The server sends it; between two messages it goes on here.
var server_clock := 0.0
## The clock this PC moves its bus by, always near the one of the server.
var clock := 0.0

var _step := Transform3D.IDENTITY  # how it moved in the last physics frame
var _step_time := 1.0  # s that frame took


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	for part: Array in PARTS:
		_add_box(part[0], part[1], part[2])
	global_transform = BusRules.pose(BusRules.distance(clock))


func _physics_process(delta: float) -> void:
	_advance(delta)
	var before := global_transform
	global_transform = BusRules.pose(BusRules.distance(clock))
	_step = global_transform * before.affine_inverse()
	_step_time = delta
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		player.ride_along(_step)


## m/s of the bus at [param point], which is moving with it: in the corners, the back and the
## front go different ways.
func velocity_at(point: Vector3) -> Vector3:
	return (point - _step.affine_inverse() * point) / _step_time


func _advance(delta: float) -> void:
	clock = fposmod(clock + delta, BusRules.LAP_TIME)
	if multiplayer.is_server():
		server_clock = clock
		return
	server_clock = fposmod(server_clock + delta, BusRules.LAP_TIME)
	clock = BusRules.follow_clock(clock, server_clock, delta)


func _add_box(middle: Vector3, size: Vector3, color: Color) -> void:
	var box := BoxShape3D.new()
	box.size = size
	var shape := CollisionShape3D.new()
	shape.shape = box
	shape.position = middle
	add_child(shape)
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.position = middle
	add_child(visual)
