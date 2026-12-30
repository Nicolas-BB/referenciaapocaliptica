class_name MysteryBox
extends Node3D
## The mystery box (RF-26, F17-Ok): pay for a draw between the guns of the wall and the ones that
## only come from here (G38-A, G48-A), then take the gun that waits over the box (N35-B, K9-B).
## An old trunk (X281-A). It faces the +Z of its spot, which is on the floor, against the wall.
## On the server: the state, the gun drawn, who paid and the clock; the Synchronizer node sends
## them to every PC when they change (L16-Ok). The Gun of each player finds the box by its group,
## for the text, the purchase and the taking, which the server decides (L15-A).
## On every PC: the lid, open while the box is in use, the guns over it, taking turns in the draw
## and blinking at the end, and a roulette in 3D while the draw goes on, slower in its last second
## (X167-B, N119-A).
## Now and then it is empty (RF-76, N315-A): the money comes back, the box sinks into the floor and
## comes out in another spot. The spots are the markers of the group [constant SPOTS], which any
## piece of the map may have; with none, or only one, the box always gives a gun and stays.

const GROUP := &"mystery_boxes"
const SPOTS := &"box_spots"
const LID_ROOM := 0.25  # m from the wall to the box, for the open lid
const LID_ANGLE := -1.35  # rad
const LID_TIME := 0.4  # s
const GAP_HEIGHT := 0.655  # m of the light inside, by the gap of the closed lid
const OPEN_GAP_HEIGHT := 0.48  # deep in the open box

## The gun of the draw (N38-B), or [constant BoxRules.NOTHING]. Set by the server only.
var prize: int = WeaponRules.Weapon.DAILY
## The peer that paid for the draw, for the text (H18-Ok). Set by the server only.
var buyer := 0
## Where it stands on the map. Set by the server only.
var home: Transform3D:
	set = _set_home
## Set by the server only.
var state := BoxRules.State.IDLE:
	set = _set_state

var _left := 0.0  # server only: s to the end of the draw, or of the wait for a taker
var _time := 0.0  # s since the state changed, on this PC: the clock of the animation
var _lid_open := false
var _lid_move: Tween
var _rise_left := 0.0  # s until it is out of the floor, in a new spot, on this PC
var _spot := -1  # server only: which one of the spots, or -1 where the map put it
var _draws := 0  # server only: how many in this spot
var _payer: Wallet = null  # server only
var _paid := 0  # server only

## The gun over the box of each [enum WeaponRules.Weapon] the box draws.
@onready var _models: Dictionary[int, Node3D] = {
	WeaponRules.Weapon.DAILY: $Daily,
	WeaponRules.Weapon.SPRINT: $Sprint,
	WeaponRules.Weapon.DEPLOY: $Deploy,
	WeaponRules.Weapon.DEADLINE: $Deadline,
	WeaponRules.Weapon.REVOLVER: $Revolver,
	WeaponRules.Weapon.SMG: $Smg,
	WeaponRules.Weapon.RIFLE: $Rifle,
	WeaponRules.Weapon.DOUBLE_BARREL: $DoubleBarrel,
	WeaponRules.Weapon.SNIPER: $Sniper,
	WeaponRules.Weapon.HEAVY: $Heavy,
	WeaponRules.Weapon.CROSSBOW: $Crossbow,
	WeaponRules.Weapon.LAUNCHER: $Launcher,
}
@onready var _roll: AudioStreamPlayer3D = $Roll
@onready var _lid: Node3D = $Lid
@onready var _gap: Node3D = $Gap


func _ready() -> void:
	_roll.max_distance = WorldSoundRules.RANGE
	_roll.unit_size = WorldSoundRules.UNIT_SIZE
	if home == Transform3D.IDENTITY:  # nothing came from the server yet
		home = global_transform
	_rise_left = 0.0
	_stand()
	_show()


## Server only: the player with [param wallet] paid [param paid] and the draw starts (K10-A): it
## gives [param weapon], unless the box is empty this time (N315-A).
func start(peer_id: int, weapon: int, wallet: Wallet, paid: int) -> void:
	var empty := BoxRules.is_empty(_draws, randf(), _spots().size())
	_draws += 1
	prize = BoxRules.NOTHING if empty else weapon
	buyer = peer_id
	_payer = wallet
	_paid = paid
	_left = BoxRules.ROLL_TIME
	state = BoxRules.State.ROLLING


## Server only: free again, when the gun was taken or the time ran out (K12-A).
func clear() -> void:
	_left = 0.0
	buyer = 0
	_payer = null
	state = BoxRules.State.IDLE


## Server only: a new match, with the box free in a spot drawn among all of them (W112-A).
func restart() -> void:
	_spot = -1
	_move()
	clear()


func _physics_process(delta: float) -> void:
	_time += delta
	if multiplayer.is_server() and state != BoxRules.State.IDLE:
		_left -= delta
		if _left <= 0.0:
			_end_state()
	if state == BoxRules.State.EMPTY or _rise_left > 0.0:
		_rise_left = maxf(0.0, _rise_left - delta)
		_stand()
		if _rise_left == 0.0 and state != BoxRules.State.EMPTY:
			_rebuild_walk_map(home.origin)
	_move_lid()
	_show()


## Server only: the time of the state ran out.
func _end_state() -> void:
	if state == BoxRules.State.ROLLING and prize != BoxRules.NOTHING:
		_left = BoxRules.TAKE_TIME
		state = BoxRules.State.READY
	elif state == BoxRules.State.ROLLING:
		if is_instance_valid(_payer):
			_payer.give_back(_paid)
		_left = BoxRules.EMPTY_TIME
		state = BoxRules.State.EMPTY
	elif state == BoxRules.State.EMPTY:
		_move()
		clear()
	else:
		clear()  # nobody took it: the gun goes, with the money (K12-A)


## Server only: to another spot, or, coming from none, to any of them.
func _move() -> void:
	_draws = 0
	var spots := _spots()
	if spots.is_empty():
		return
	_spot = BoxRules.next_spot(_spot, spots.size(), randf())
	var before := home.origin
	home = spots[_spot].global_transform
	_rebuild_walk_map(before)


func _spots() -> Array[Node]:
	return get_tree().get_nodes_in_group(SPOTS)


## Server only: the zombies go round the box where it is, and through where it was.
func _rebuild_walk_map(point: Vector3) -> void:
	if multiplayer.is_server():
		WalkMap.rebuild_at(get_tree(), point, 1.0)


func _set_home(value: Transform3D) -> void:
	if value.is_equal_approx(home):
		return
	home = value
	_rise_left = BoxRules.SINK_TIME
	if is_node_ready():
		_stand()


## At its spot, or still partly under the floor, going or coming.
func _stand() -> void:
	var depth := BoxRules.SINK_DEPTH * smoothstep(0.0, BoxRules.SINK_TIME, _rise_left)
	if state == BoxRules.State.EMPTY and _rise_left <= 0.0:
		depth = BoxRules.sunk(_time)
	global_transform = home.translated_local(Vector3(0.0, -depth, LID_ROOM))


func _set_state(value: BoxRules.State) -> void:
	if value == state:
		return
	if state == BoxRules.State.EMPTY:
		_rise_left = BoxRules.SINK_TIME  # out of the floor again, even in the same spot
	state = value
	_time = 0.0
	if not is_node_ready():
		return
	if state == BoxRules.State.ROLLING:
		_roll.pitch_scale = 1.0
		_roll.play()
	else:
		_roll.stop()


## The lid is open from the draw until the gun is taken or goes, and the light sinks into the box.
## Empty, it stays open to show it, and closes just before the box sinks, to not stick out.
func _move_lid() -> void:
	var open := state != BoxRules.State.IDLE
	if state == BoxRules.State.EMPTY:
		open = _time < BoxRules.EMPTY_TIME - BoxRules.SINK_TIME - LID_TIME
	if open == _lid_open:
		return
	_lid_open = open
	if _lid_move != null:
		_lid_move.kill()
	var height := OPEN_GAP_HEIGHT if open else GAP_HEIGHT
	_lid_move = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC)
	_lid_move.tween_property(_lid, "rotation:x", LID_ANGLE if open else 0.0, LID_TIME)
	_lid_move.tween_property(_gap, "position:y", height, LID_TIME)


## In the draw, the guns take turns and stop on the prize; then the prize waits over the box,
## blinking at the end (H17-Ok, H19-Ok). Free or empty, the box shows no gun.
func _show() -> void:
	var shown := BoxRules.NOTHING
	if state == BoxRules.State.ROLLING:
		shown = BoxRules.shown_weapon(_time, prize)
		_roll.pitch_scale = WorldSoundRules.roll_pitch(_time)
	elif state == BoxRules.State.READY and BoxRules.shows_waiting_gun(BoxRules.TAKE_TIME - _time):
		shown = prize
	for weapon in _models:
		_models[weapon].visible = weapon == shown
