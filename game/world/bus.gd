class_name Bus
extends StaticBody3D
## The bus that goes round the city (PES-48), old and rusty (see [BusLook]), with a sign at the
## front that says where it goes. Its place depends only on its [BusTrip]: every PC moves its own
## bus, and the Synchronizer node sends the trip of the server four times a second, so all of them
## show it in the same place. The parent of the node is in the middle of the lap, on the ground.
##
## Nobody drives it (X231-A). It leaves when a player inside taps E at the panel at the front
## (N205-A), or when somebody calls it from a [BusStop] (N206-A); the server decides.
##
## It moves before the players and the zombies (see process_physics_priority) and takes along the
## ones inside (K19-Ok, N218-A), and also what lies on its floor: the guns (N219-A) and the
## power-ups. The players on its way are pushed by its walls, with no damage (N90-A); the zombies
## die, and nobody earns for it (N212-A). Standing, it is part of the navigation map.

const GROUP := &"buses"
const CARGO_GROUP := &"bus_cargo"  # what lies on its floor, on every PC
const CARGO_PLACE := &"bus_place"  # where each one lies, inside the bus: a metadata of its node
const REQUEST_WAIT := 0.5  # s between two requests, while the answer of the server comes
const REQUEST_SLACK := 0.5  # m the server adds to the distance: it knows the owner's position
const ENGINE_IDLE_DB := -10.0
const ENGINE_FULL_DB := 0.0
const ENGINE_FULL_PITCH := 1.6  # standing, it is 1
const OUT_OF_TOWN := -2  # what the sign shows, in the place of a stop
const BLOCKERS := 8  # physics layer 4: only the players bump into it
const DOORS: Array[float] = [-2.2, 3.5]  # m along the bus: the middle of each one
const DOOR := Vector3(0.06, 2.0, 1.6)  # m

## The boxes the players, the zombies and the shots hit: the middle and the size. How it looks is in
## [BusLook], with the same openings. The windows have bars and no glass, and the shots go through
## them; the right side has two openings of 1.6 m with no door, one at the front and one at the
## back (W44-A). The floor is low enough to walk in.
const BOXES := [
	[Vector3(0, 0.04, 0), Vector3(3, 0.08, 9)],
	[Vector3(0, 2.65, 0), Vector3(3, 0.1, 9)],
	# Over the windows and the doors.
	[Vector3(-1.45, 2.35, 0), Vector3(0.1, 0.5, 9)],
	[Vector3(1.45, 2.35, 0), Vector3(0.1, 0.5, 9)],
	[Vector3(0, 2.35, -4.45), Vector3(2.8, 0.5, 0.1)],
	[Vector3(0, 2.35, 4.45), Vector3(2.8, 0.5, 0.1)],
	# Under the windows.
	[Vector3(-1.45, 0.475, 0), Vector3(0.1, 0.95, 9)],
	[Vector3(0, 0.575, -4.45), Vector3(2.8, 1.15, 0.1)],
	[Vector3(0, 0.575, 4.45), Vector3(2.8, 1.15, 0.1)],
	[Vector3(1.45, 0.475, -3.75), Vector3(0.1, 0.95, 1.5)],
	[Vector3(1.45, 0.475, 0.65), Vector3(0.1, 0.95, 4.1)],
	[Vector3(1.45, 0.475, 4.4), Vector3(0.1, 0.95, 0.2)],
	# Between the windows: the corners, the left side and the sides of the doors.
	[Vector3(-1.45, 1.525, -4.45), Vector3(0.1, 1.15, 0.1)],
	[Vector3(-1.45, 1.525, -2.65), Vector3(0.1, 1.15, 0.1)],
	[Vector3(-1.45, 1.525, -0.95), Vector3(0.1, 1.15, 0.1)],
	[Vector3(-1.45, 1.525, 0.75), Vector3(0.1, 1.15, 0.1)],
	[Vector3(-1.45, 1.525, 2.45), Vector3(0.1, 1.15, 0.1)],
	[Vector3(-1.45, 1.525, 4.3), Vector3(0.1, 1.15, 0.4)],
	[Vector3(1.45, 1.525, -4.45), Vector3(0.1, 1.15, 0.1)],
	[Vector3(1.45, 1.525, -3.05), Vector3(0.1, 1.15, 0.1)],
	[Vector3(1.45, 1.525, -1.35), Vector3(0.1, 1.15, 0.1)],
	[Vector3(1.45, 1.525, 0.65), Vector3(0.1, 1.15, 0.1)],
	[Vector3(1.45, 1.525, 2.65), Vector3(0.1, 1.15, 0.1)],
	[Vector3(1.45, 1.525, 4.4), Vector3(0.1, 1.15, 0.2)],
]

## The trip this PC moves its bus by. On the server it is the real one; on the others, always near
## the one of the server.
var trip := BusTrip.new()
## What takes it out of the lap, from the moment it is asked for, or null: the trip waits.
var charter: Escape = null
## The trip of the server, sent as one value (see [method BusTrip.pack]). Between two messages it
## goes on here.
var server_trip: Vector3:
	get:
		return trip.pack() if multiplayer.is_server() else _server_trip.pack()
	set(value):
		_server_trip.unpack(value)

var _server_trip := BusTrip.new()
var _step := Transform3D.IDENTITY  # how it moved in the last physics frame
var _step_time := 1.0  # s that frame took
var _solid := false  # true while it stands and is part of the navigation map
var _was_waiting := false
var _was_moving := false
var _sign_stop := -1  # the stop on the sign
var _rolled := 0.0  # m along the lap, at the last turn of the wheels
var _request_wait := 0.0

@onready var _prompt: KeyPrompt = $Hud/Prompt
@onready var _horn: AudioStreamPlayer3D = $Horn
@onready var _chime: AudioStreamPlayer3D = $Chime
@onready var _engine: AudioStreamPlayer3D = $Engine
@onready var _bang: AudioStreamPlayer3D = $Bang
@onready var _sign: BusSign = $Look/Sign
@onready var _inside_sign: BusSign = $Look/InsideSign
@onready var _doors: StaticBody3D = $Doors
@onready var _axles: Array[MeshInstance3D] = [$Look/FrontAxle, $Look/BackAxle]


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	_build()
	transform = BusRoute.pose(trip.distance())
	_prompt.hide()
	(_engine.stream as AudioStreamOggVorbis).loop = true
	_set_solid(true)


func _physics_process(delta: float) -> void:
	_advance(delta)
	var before := global_transform
	var chartered := charter != null and charter.drives()
	transform = charter.pose() if chartered else BusRoute.pose(trip.distance())
	_step = global_transform * before.affine_inverse()
	_step_time = delta
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		player.ride_along(_step)
	for zombie: Zombie in get_tree().get_nodes_in_group(Zombie.GROUP):
		zombie.ride_along(_step)
	for item: Node3D in get_tree().get_nodes_in_group(CARGO_GROUP):
		_take_along(item)
	if multiplayer.is_server():
		_run_over()
	_follow_changes()
	_roll_wheels()
	_write_sign()
	_show_prompt(delta)


## m/s of the bus at [param point], which is moving with it: in the corners, the back and the
## front go different ways.
func velocity_at(point: Vector3) -> Vector3:
	return (point - _step.affine_inverse() * point) / _step_time


## True on its way, in the lap or out of it.
func is_moving() -> bool:
	return trip.is_moving() or (charter != null and charter.is_moving())


## The light of the button of the stop [param number] (H54-A).
func light(number: int) -> BusTrip.Light:
	return trip.light(number) if charter == null else BusTrip.Light.AWAY


func honk() -> void:
	_horn.play()


## The two doors closed or open: closed, nobody gets out. The shots still go through.
func close_doors(closed: bool) -> void:
	_doors.visible = closed
	_doors.set_deferred("collision_layer", BLOCKERS if closed else 0)


## Server only: somebody called it from the stop [param number]. It goes there straight, taking
## whoever is inside (N206-A). It answers only when it stands with nothing to do.
func call_to(number: int) -> void:
	var legs := trip.legs_to(number)
	if charter == null and trip.legs == 0 and legs > 0:
		trip.start(legs, BusRules.CALL_WAIT)


## Server only: back to the first stop, at a new match.
func reset() -> void:
	trip.stand(0)


## On every PC: a zombie got hold of the window by the door [param door] (X233-A).
func bang(door: int) -> void:
	_bang.position.z = BoardingRules.WINDOWS[door]
	_bang.play()


## Server only: the places, inside the bus, of whoever stands in it, but [param zombie].
func bodies_inside(zombie: Zombie = null) -> Array[Vector3]:
	var bodies: Array[Vector3] = []
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		if player.riding and player.health.is_standing():
			bodies.append(player.place)
	for other: Zombie in get_tree().get_nodes_in_group(Zombie.GROUP):
		if other != zombie and other.riding and other.is_alive():
			bodies.append(other.place)
	return bodies


## Server only: the bus of [param tree] when [param point] of the map is inside it, or null.
static func around(tree: SceneTree, point: Vector3) -> Bus:
	var bus := tree.get_first_node_in_group(GROUP) as Bus
	return bus if bus != null and BusRules.is_inside(bus.to_local(point)) else null


## Server only: what every PC needs to know about something that falls at [param point] of the map,
## for [method put_down]: if it is in the bus, and where, on the map or in the bus.
static func landing(tree: SceneTree, point: Vector3) -> Dictionary:
	var bus := around(tree, point)
	return {"riding": bus != null, "place": bus.to_local(point) if bus else point}


## On every PC: [param item], not in the tree yet, lies where [method landing] said. In the bus, it
## goes along with it (N219-A).
static func put_down(tree: SceneTree, item: Node3D, where: Dictionary) -> void:
	item.position = where.place
	var bus := tree.get_first_node_in_group(GROUP) as Bus
	if where.riding and bus != null:
		item.set_meta(CARGO_PLACE, where.place)
		item.add_to_group(CARGO_GROUP)
		bus._take_along(item)


func _take_along(item: Node3D) -> void:
	item.transform = global_transform.translated_local(item.get_meta(CARGO_PLACE))


func _advance(delta: float) -> void:
	trip.advance(delta)
	if not multiplayer.is_server():
		_server_trip.advance(delta)
		trip.follow(_server_trip, delta)


## On every PC: the horn when it is told to leave, the chime at the departure, the engine by the
## speed, and the navigation map when it stops and when it leaves.
func _follow_changes() -> void:
	if trip.is_waiting() and not _was_waiting:
		_horn.play()
	if is_moving() and not _was_moving:
		_chime.play()
	_was_waiting = trip.is_waiting()
	_was_moving = is_moving()
	_set_solid(not _was_moving)
	var pace := clampf(velocity_at(global_position).length() / BusRules.SPEED, 0.0, 1.0)
	_engine.volume_db = lerpf(ENGINE_IDLE_DB, ENGINE_FULL_DB, pace)
	_engine.pitch_scale = lerpf(1.0, ENGINE_FULL_PITCH, pace)


func _roll_wheels() -> void:
	var gone := charter.way() if charter != null and charter.drives() else trip.distance()
	var way := gone - _rolled
	_rolled = gone
	for axle in _axles:
		axle.rotate_x(-way / BusLook.WHEEL_RADIUS)


## The signs say where it goes; standing, where it would go next. The one inside is what tells the
## next stop to the ones in the bus (H52-A), in the place of the voice of the GPS (X232-A).
func _write_sign() -> void:
	if charter != null and charter.drives():
		if _sign_stop != OUT_OF_TOWN:
			_sign_stop = OUT_OF_TOWN
			_sign.write(EscapeRules.SIGN)
			_inside_sign.write(EscapeRules.INSIDE_SIGN)
		return
	if trip.next_stop() == _sign_stop:
		return
	var title := BusStop.titles(get_tree())[trip.next_stop()]
	if title.is_empty():
		return  # the stop is not in the tree yet
	_sign_stop = trip.next_stop()
	_sign.write("DESTINO: %s" % title.to_upper())
	_inside_sign.write("PRÓXIMA PARADA: %s" % title.to_upper())


func _set_solid(value: bool) -> void:
	if value == _solid:
		return
	_solid = value
	if _solid:
		add_to_group(WalkMap.SOURCE_GROUP)
	else:
		remove_from_group(WalkMap.SOURCE_GROUP)
	WalkMap.rebuild_at(get_tree(), global_position, BusRules.LENGTH / 2.0 + 1.0)


## Server only: the zombies on its way die, but not the ones inside or climbing in (N218-A). Nobody
## earns for it (N212-A), and the Estufado falls without bursting.
func _run_over() -> void:
	var speed := velocity_at(global_position).length()
	if speed < BusRules.RUN_OVER_SPEED:
		return
	for zombie: Zombie in get_tree().get_nodes_in_group(Zombie.GROUP):
		if zombie.riding or not zombie.is_alive():
			continue
		if BusRules.runs_over(to_local(zombie.global_position), speed):
			zombie.take_damage(zombie.health, false)


## The line at the panel, for the player of this PC, when she is inside.
func _show_prompt(delta: float) -> void:
	_request_wait -= delta
	var player := Player.mine(get_tree())
	var inside := player != null and player.riding
	var line := PackedStringArray()
	if inside and charter == null and Player.controls_enabled and _can_use_panel(player):
		line = trip.panel_prompt(Options.key_name("interact"), BusStop.titles(get_tree()))
	_prompt.visible = not line.is_empty()
	if line.is_empty():
		return
	_prompt.show_prompt(line)
	if _request_wait > 0.0 or not Input.is_action_just_pressed("interact"):
		return
	_request_wait = REQUEST_WAIT
	if multiplayer.is_server():
		_use_panel(trip.is_waiting())
	else:
		_request_panel.rpc_id(1, trip.is_waiting())


## Sent by the PC of a player to the server: "leave" or, with [param give_up], "do not leave".
@rpc("any_peer", "call_remote", "reliable")
func _request_panel(give_up: bool) -> void:
	if not multiplayer.is_server():
		return
	var player := Player.of_peer(get_tree(), multiplayer.get_remote_sender_id())
	if player != null and player.riding and _can_use_panel(player, REQUEST_SLACK):
		_use_panel(give_up)


## Server only: leaves to the next stop (N205-A), or gives it up before the departure (N207-A).
## Two players tapping together do not undo each other: each one says what she wants.
func _use_panel(give_up: bool) -> void:
	if charter != null:
		return
	if give_up and trip.is_waiting():
		trip.stand(trip.stop)
	elif not give_up and trip.legs == 0:
		trip.start(1, BusRules.DEPART_WAIT)


## Standing at the panel, with no colleague down within reach: she comes first (K7-A).
func _can_use_panel(player: Player, slack := 0.0) -> bool:
	return (
		player.health.is_standing()
		and player.revive_target == null
		and BusRules.can_use_panel(player.place, slack)
	)


## The collisions, and the meshes of how it looks.
func _build() -> void:
	for part: Array in BOXES:
		var box := BoxShape3D.new()
		box.size = part[1]
		var shape := CollisionShape3D.new()
		shape.shape = box
		shape.position = part[0]
		add_child(shape)
	var tool := SolidTool.new()
	for door in DOORS:
		var box := BoxShape3D.new()
		box.size = DOOR
		var shape := CollisionShape3D.new()
		shape.shape = box
		shape.position = Vector3(1.44, DOOR.y / 2.0 + 0.08, door)
		_doors.add_child(shape)
		# Two bars across and a sheet below: the way out still shows.
		tool.add_box(Vector3(1.44, 0.55, door), Vector3(0.04, 0.8, 1.56), BusLook.INSIDE)
		for height: float in [1.3, 1.75, 2.0]:
			tool.add_box(Vector3(1.44, height, door), Vector3(0.04, 0.05, 1.56), BusLook.STEEL)
		for side: float in [-0.76, 0.0, 0.76]:
			tool.add_box(Vector3(1.44, 1.1, door + side), Vector3(0.05, 1.9, 0.05), BusLook.STEEL)
	$Doors/Picture.mesh = tool.commit(BusLook.paint())
	$Look/Body.mesh = BusLook.body()
	$Look/Body.material_override = BusLook.paint()
	$Look/Lamps.mesh = BusLook.lamps()
	var axle := BusLook.axle()
	for index in _axles.size():
		_axles[index].mesh = axle
		_axles[index].material_override = BusLook.paint()
		_axles[index].position = Vector3(0, BusLook.WHEEL_RADIUS, BusLook.AXLES[index])
