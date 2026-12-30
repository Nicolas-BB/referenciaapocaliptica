class_name Escape
extends Node3D
## The escape in the bus (RF-36): after Fabiano falls, it takes the [Bus] out of its lap, over the
## corn to the tower, waits there and leaves the city with everybody in. The ways and the times are
## in [EscapeRules]. The parent of this node is in the middle of the city, like the one of the bus.
##
## As with the trip of the bus, every PC moves it by itself, and the Synchronizer sends the stage,
## the stop it came from and the clock of the server four times a second. The server decides when it
## comes, when it leaves and when the match is won: the [GameOver] listens to [signal won].

signal won  ## Server only: the bus is out of the city.

const GROUP := &"escapes"
const TREAD_STEP := 1.0  # m between two circles of corn that go down

## The fight it comes after.
@export var fight: BossFight
@export var bus: Bus

var stage := EscapeRules.Stage.OFF
## The stop the bus came from.
var stop := 0
## s since the start of the stage.
var clock := 0.0
## The three values of the server in one, for them to arrive together.
var server_state: Vector3:
	get:
		return Vector3(stage, stop, clock) if multiplayer.is_server() else _server_state
	set(value):
		_server_state = value

var _server_state := Vector3.ZERO
var _full_time := 0.0  # server only: s with everybody in
var _trodden := {EscapeRules.Stage.COMING: 0.0, EscapeRules.Stage.LEAVING: 0.0}  # m with no corn

@onready var _line: Label = $Hud/Line
@onready var _black: ColorRect = $Hud/Black


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	if fight != null:
		fight.fell.connect(begin)
	_show()


## Server only: the bus comes to the tower.
func begin() -> void:
	if stage == EscapeRules.Stage.OFF and bus != null:
		_enter(EscapeRules.Stage.CALLED)


## Server only, when the match ends: the bus goes back to its lap.
func clear() -> void:
	_enter(EscapeRules.Stage.OFF)


## True when it says where the bus is, in the place of the trip.
func drives() -> bool:
	return stage >= EscapeRules.Stage.COMING


func is_moving() -> bool:
	return stage == EscapeRules.Stage.COMING or stage == EscapeRules.Stage.LEAVING


## m since the start of this way.
func way() -> float:
	return EscapeRules.way(stage, stop, clock)


func pose() -> Transform3D:
	return _route().pose(way())


func _route() -> TurnedWay:
	if stage >= EscapeRules.Stage.LEAVING:
		return EscapeRules.leaving()
	return EscapeRules.coming(stop)


## Before the bus, which moves by it: see process_physics_priority.
func _physics_process(delta: float) -> void:
	if stage != EscapeRules.Stage.OFF:
		clock += delta
		if stage == EscapeRules.Stage.COMING and clock >= EscapeRules.coming_time(stop):
			_enter(EscapeRules.Stage.WAITING)
	if multiplayer.is_server():
		_decide(delta)
	else:
		_follow(delta)
	_tread()
	_show()


## Server only.
func _decide(delta: float) -> void:
	match stage:
		EscapeRules.Stage.CALLED:
			if bus.trip.legs > 0:
				return  # it ends that trip first
			var stands_at := bus.trip.stop
			if clock >= EscapeRules.ARRIVES_AT - EscapeRules.coming_time(stands_at):
				stop = stands_at
				_enter(EscapeRules.Stage.COMING)
		EscapeRules.Stage.WAITING:
			_full_time = _full_time + delta if EscapeRules.may_leave(_riding()) else 0.0
			if _full_time >= EscapeRules.BOARD_TIME:
				_leave()
		EscapeRules.Stage.LEAVING:
			if way() >= EscapeRules.leaving().length:
				_enter(EscapeRules.Stage.OVER)
				won.emit()


## Server only: nobody gets hurt from here on, and the zombies in there stay behind.
func _leave() -> void:
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		player.health.frozen = true
	for zombie: Zombie in get_tree().get_nodes_in_group(Zombie.GROUP):
		if zombie.riding:
			zombie.queue_free()
	_enter(EscapeRules.Stage.LEAVING)


## On the other PCs: near the server little by little, or at once when it is far.
func _follow(delta: float) -> void:
	_server_state.z += delta
	var there := roundi(_server_state.x) as EscapeRules.Stage
	if there == stage:
		var gap := _server_state.z - clock
		var near := absf(gap) <= EscapeRules.CLOCK_JUMP
		clock += gap * minf(1.0, EscapeRules.CLOCK_RATE * delta) if near else gap
		return
	# This PC may get to the tower a moment before the server: that is no jump.
	if stage == EscapeRules.Stage.WAITING and there == EscapeRules.Stage.COMING:
		if clock <= EscapeRules.CLOCK_JUMP:
			return
	stop = roundi(_server_state.y)
	_enter(there, _server_state.z)


## On every PC.
func _enter(value: EscapeRules.Stage, at := 0.0) -> void:
	stage = value
	clock = at
	_full_time = 0.0
	if bus == null:
		return
	bus.charter = self if stage != EscapeRules.Stage.OFF else null
	bus.close_doors(stage >= EscapeRules.Stage.LEAVING)
	if is_moving():
		bus.honk()
	elif stage == EscapeRules.Stage.OFF:
		for corn: Corn in get_tree().get_nodes_in_group(Corn.GROUP):
			corn.stand_up()
		for part: EscapeRules.Stage in _trodden:
			_trodden[part] = 0.0


## The corn goes down where the bus goes by. Who comes into the match in the middle of it gets all
## of it at once.
func _tread() -> void:
	if not drives():
		return
	var points := PackedVector2Array()
	_tread_along(EscapeRules.Stage.COMING, EscapeRules.coming(stop), points)
	if stage >= EscapeRules.Stage.LEAVING:
		_tread_along(EscapeRules.Stage.LEAVING, EscapeRules.leaving(), points)
	if points.is_empty():
		return
	for corn: Corn in get_tree().get_nodes_in_group(Corn.GROUP):
		corn.lay_down(points, EscapeRules.TREAD)


func _tread_along(part: EscapeRules.Stage, route: TurnedWay, points: PackedVector2Array) -> void:
	var until := route.length if stage > part else way()
	until = minf(until + EscapeRules.TREAD_AHEAD, route.length + EscapeRules.TREAD_AHEAD)
	while _trodden[part] < until:
		var at := route.pose(_trodden[part])
		var over := maxf(0.0, _trodden[part] - route.length)  # the front, at the end of the way
		at = at.translated_local(Vector3.FORWARD * over)
		points.append(Vector2(at.origin.x, at.origin.z))
		_trodden[part] += TREAD_STEP


## Who is on their feet, and if each one is in the bus.
func _riding() -> Array[bool]:
	var found: Array[bool] = []
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		if player.health.is_standing():
			found.append(player.riding)
	return found


func _show() -> void:
	var text := ""
	if stage == EscapeRules.Stage.CALLED or stage == EscapeRules.Stage.COMING:
		text = EscapeRules.COMING_TEXT
	elif stage == EscapeRules.Stage.WAITING:
		var riding := _riding()
		text = EscapeRules.waiting_text(riding.count(true), riding.size())
	_line.text = text
	_line.visible = not text.is_empty() and not Network.dedicated
	var dark := 0.0
	if stage >= EscapeRules.Stage.LEAVING:
		dark = EscapeRules.fade(EscapeRules.leaving().length - way())
	_black.color.a = dark
	_black.visible = dark > 0.0 and not Network.dedicated
