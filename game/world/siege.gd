class_name Siege
extends Node3D
## The siege that calls Fabiano (RF-34, N298-A): with the [KeepsakeBox] full and everybody on their
## feet inside the fence, a tap on E closes it with electricity, and the zombies come out of the
## ground in there until the time is over (N354-A, N355-A). It knows nothing of the map: the origin
## is on the ground, in the middle of the circle. It ends with lightning and the [FabianoGhost] in
## the middle (N357-A), whose place he takes in the flesh: the [BossFight] goes on inside the same
## fence (RF-35), and with none in the map it just opens.
## On the server: the phase and the seconds left, which the Synchronizer sends to every PC. The
## [Horde] listens to the signals, holds its wave and sends the zombies.
## On every PC: the wall, its picture and sounds, the seconds on the screen and, for its player, the
## text and the tap on E.

signal begun  ## Server only, like the ones below.
## The time is over, or Fabiano fell: the zombies inside die, and who was out comes back.
signal won
signal passed  ## Fabiano lost a phase: who was out comes back (N368-A).
signal ended  ## The fence is open again, after winning or with nobody left inside.

const GROUP := &"sieges"
const REQUEST_WAIT := 0.5  # s between two requests, while the answer of the server comes
const REQUEST_SLACK := 0.5  # m the server adds to the distance
const WALL_LAYERS := 24  # physics layers 4 and 5: it stops everybody, and the shots go through
const WALL_HEIGHT := 5.0  # m
const WALL_WIDTH := 0.2  # m
const SOUND_RANGE := 60.0  # m
const SOUND_UNIT := 15.0  # m with the full volume
const HUM_RANGE := 9.0  # m from the closest point of the fence
const HUM_UNIT := 2.0  # m

## The box with the things of Fabiano, which starts it.
@export var box: KeepsakeBox
## The fight that comes after it, in the same place, or none.
@export var fight: BossFight
@export var radius := 15.0  # m

## Set by the server only.
var phase := SiegeRules.Phase.OFF:
	set = _set_phase
## Whole seconds left in the fight.
var seconds := 0

var _left := 0.0  # s of the fight; server only, like the ones below
var _ending := 0.0  # s since the end of the fight
var _struck := 0
var _request_wait := 0.0

@onready var _wall: StaticBody3D = $Wall
@onready var _ring: ElectricRing = $Ring
@onready var _bolt: TowerBolt = $Bolt
@onready var _start_sound: AudioStreamPlayer3D = $Start
@onready var _hum: AudioStreamPlayer3D = $Hum
@onready var _clock: Control = $Hud/Clock
@onready var _seconds_label: Label = $Hud/Clock/Seconds
@onready var _prompt: KeyPrompt = $Hud/Prompt


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	($Hud/Clock/Title as Label).text = SiegeRules.TITLE
	_start_sound.max_distance = SOUND_RANGE
	_start_sound.unit_size = SOUND_UNIT
	_hum.max_distance = HUM_RANGE
	_hum.unit_size = HUM_UNIT
	_prompt.visible = false
	_ring.build(radius)
	_build_wall()
	_show_phase()
	if fight != null:
		fight.passed.connect(passed.emit)
		fight.fell.connect(_finish)


## The siege going on in the map of [param tree], or null.
static func running(tree: SceneTree) -> Siege:
	for siege: Siege in tree.get_nodes_in_group(GROUP):
		if siege.is_closed():
			return siege
	return null


## True while the fence is closed.
func is_closed() -> bool:
	return phase != SiegeRules.Phase.OFF and phase != SiegeRules.Phase.DONE


## True when [param point], on the map, is inside the fence.
func has(point: Vector3, edge := 0.0) -> bool:
	return SiegeRules.is_inside(to_local(point), radius, edge)


## Server only: where the player of the slot [param slot] comes back (N356-A).
func comeback_place(slot: int) -> Transform3D:
	var place := global_transform * SiegeRules.comeback(slot)
	var map := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(map) > 0:
		var free := NavigationServer3D.map_get_closest_point(map, place.origin)
		place.origin = Vector3(free.x, place.origin.y, free.z)
	return place


## Server only, when the match ends: it may be done again in the next one.
func clear() -> void:
	phase = SiegeRules.Phase.OFF
	seconds = 0
	if fight != null:
		fight.stop()


func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		if phase == SiegeRules.Phase.FIGHT:
			_fight(delta)
		elif phase == SiegeRules.Phase.ENDING:
			_end(delta)
		elif phase == SiegeRules.Phase.BOSS and not SiegeRules.is_held(_standing(), radius):
			_give_up()
	_offer(delta)


## Server only. Who came into the match in the middle of it is outside, so with nobody left inside
## the match may go on: the fence opens, and the group may try again.
func _fight(delta: float) -> void:
	_left -= delta
	if not SiegeRules.is_held(_standing(), radius):
		_give_up()
	elif _left <= 0.0:
		seconds = 0
		_ending = 0.0
		_struck = 0
		phase = SiegeRules.Phase.ENDING
		won.emit()
	else:
		seconds = ceili(_left)


func _give_up() -> void:
	clear()
	ended.emit()


## Server only: the lightning, the ghost in the middle, and then Fabiano, with one more lightning.
func _end(delta: float) -> void:
	if _struck < SiegeRules.strikes(_ending):
		_struck += 1
		_strike.rpc()
		for storm: Storm in get_tree().get_nodes_in_group(Storm.GROUP):
			storm.strike(SiegeRules.THUNDER_DELAY)
		if _struck == SiegeRules.STRIKES.size():
			for ghost: FabianoGhost in get_tree().get_nodes_in_group(FabianoGhost.GROUP):
				ghost.appear(global_position, SiegeRules.GHOST_STAYS)
	_ending += delta
	if _ending < SiegeRules.ENDING_TIME:
		return
	if fight == null:
		phase = SiegeRules.Phase.DONE
		ended.emit()
		return
	_strike.rpc()
	phase = SiegeRules.Phase.BOSS
	fight.begin(get_tree().get_node_count_in_group(Player.GROUP))


## Server only: Fabiano fell, and the fence opens. Nobody faces him again in this match.
func _finish() -> void:
	won.emit()
	phase = SiegeRules.Phase.DONE
	ended.emit()


@rpc("authority", "call_local", "reliable")
func _strike() -> void:
	_bolt.strike()


## The feet of the players standing, in the space of this node.
func _standing() -> Array[Vector3]:
	var found: Array[Vector3] = []
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		if player.health.is_standing():
			found.append(to_local(player.global_position))
	return found


## On the PC of each player: the text by the box and the tap on E. A colleague down comes first.
## The tap that puts the last thing in the box does not start it.
func _offer(delta: float) -> void:
	_request_wait -= delta
	_prompt.visible = false
	if not _is_ready():
		_request_wait = REQUEST_WAIT
		return
	var player := Player.mine(get_tree())
	if player == null or not Player.controls_enabled or player.revive_target != null:
		return
	if not _may_act(player):
		return
	var open := SiegeRules.may_start(_standing(), radius)
	var text := SiegeRules.START_TEXT if open else SiegeRules.WAITING_TEXT
	_prompt.show_prompt([Options.key_name("interact") if open else "", text])
	_prompt.visible = true
	if not open or _request_wait > 0.0 or not Input.is_action_just_pressed("interact"):
		return
	_request_wait = REQUEST_WAIT
	if multiplayer.is_server():
		_use(player)
	else:
		_request_use.rpc_id(1)


## Sent by the PC of a player to the server: "I start the siege".
@rpc("any_peer", "call_remote", "reliable")
func _request_use() -> void:
	if not multiplayer.is_server():
		return
	var player := Player.of_peer(get_tree(), multiplayer.get_remote_sender_id())
	if player != null:
		_use(player)


## Server only.
func _use(player: Player) -> void:
	if not _is_ready() or not _may_act(player, REQUEST_SLACK):
		return
	if not SiegeRules.may_start(_standing(), radius):
		return
	_left = SiegeRules.TIME
	seconds = ceili(_left)
	phase = SiegeRules.Phase.FIGHT
	begun.emit()


func _is_ready() -> bool:
	return phase == SiegeRules.Phase.OFF and box != null and KeepsakeRules.is_full(box.holders)


func _may_act(player: Player, slack := 0.0) -> bool:
	if not player.health.is_standing() or player.riding or player.has_hands_busy():
		return false
	var distance := box.global_position.distance_to(player.global_position)
	return distance <= KeepsakeRules.BOX_DISTANCE + slack


func _set_phase(value: SiegeRules.Phase) -> void:
	if value == phase:
		return
	phase = value
	if is_node_ready():
		_show_phase()


func _show_phase() -> void:
	_wall.set_deferred("collision_layer", WALL_LAYERS if is_closed() else 0)
	if Network.dedicated:
		return
	_ring.lit = is_closed()
	if phase == SiegeRules.Phase.FIGHT:
		_start_sound.play()
	if is_closed() and not _hum.playing:
		_hum.play()
	elif not is_closed():
		_hum.stop()


## One wall for each side of the picture. It is not in the group of the [WalkMap]: the zombies
## inside never need to go around it.
func _build_wall() -> void:
	for index in ElectricRing.SIDES:
		var from := ElectricRing.corner(index, radius)
		var to := ElectricRing.corner(index + 1, radius)
		var shape := BoxShape3D.new()
		shape.size = Vector3(WALL_WIDTH, WALL_HEIGHT, from.distance_to(to))
		var side := CollisionShape3D.new()
		side.shape = shape
		side.position = (from + to) / 2.0 + Vector3.UP * WALL_HEIGHT / 2.0
		side.basis = Basis.looking_at(from.direction_to(to))
		_wall.add_child(side)


func _process(_delta: float) -> void:
	_clock.visible = phase == SiegeRules.Phase.FIGHT and not Network.dedicated
	if _clock.visible:
		_seconds_label.text = str(seconds)
	if _hum.playing:
		_follow_ear()


## The hum comes from the closest point of the fence.
func _follow_ear() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var ear := to_local(camera.global_position)
	var way := Vector3(ear.x, 0.0, ear.z)
	if not way.is_zero_approx():
		_hum.position = way.normalized() * radius + Vector3.UP
