class_name MysteryBox
extends Node3D
## The mystery box (RF-26, F17-Ok): pay for a draw between the guns of the wall, the Deploy and
## the Deadline, which only come from here (G38-A), then take the gun that waits over the box
## (N35-B, K9-B).
## An old trunk (X281-A). The origin of the node is on the floor, against the wall, and the box
## faces +Z.
## On the server: the state, the gun drawn, who paid and the clock; the Synchronizer node sends
## them to every PC when they change (L16-Ok). The Gun of each player finds the box by its group,
## for the text, the purchase and the taking, which the server decides (L15-A).
## On every PC: the lid, open while the box is in use, the guns over it, taking turns in the draw
## and blinking at the end, and a roulette in 3D while the draw goes on, slower in its last second
## (X167-B, N119-A).

const GROUP := &"mystery_boxes"
const LID_ANGLE := -1.35  # rad
const LID_TIME := 0.4  # s
const GAP_HEIGHT := 0.655  # m of the light inside, by the gap of the closed lid
const OPEN_GAP_HEIGHT := 0.48  # deep in the open box

## The gun of the draw (N38-B). Set by the server only.
var prize: int = WeaponRules.Weapon.DAILY
## The peer that paid for the draw, for the text (H18-Ok). Set by the server only.
var buyer := 0
## Set by the server only.
var state := BoxRules.State.IDLE:
	set = _set_state

var _left := 0.0  # server only: s to the end of the draw, or of the wait for a taker
var _time := 0.0  # s since the state changed, on this PC: the clock of the animation
var _lid_move: Tween

## The gun over the box of each [enum WeaponRules.Weapon] the box draws.
@onready var _models: Dictionary[int, Node3D] = {
	WeaponRules.Weapon.DAILY: $Daily,
	WeaponRules.Weapon.SPRINT: $Sprint,
	WeaponRules.Weapon.DEPLOY: $Deploy,
	WeaponRules.Weapon.DEADLINE: $Deadline,
}
@onready var _roll: AudioStreamPlayer3D = $Roll
@onready var _lid: Node3D = $Lid
@onready var _gap: Node3D = $Gap


func _ready() -> void:
	_roll.max_distance = WorldSoundRules.RANGE
	_roll.unit_size = WorldSoundRules.UNIT_SIZE
	_move_lid()
	_show()


## Server only: [param peer_id] paid; the draw of [param weapon] starts (K10-A).
func start(peer_id: int, weapon: int) -> void:
	prize = weapon
	buyer = peer_id
	_left = BoxRules.ROLL_TIME
	state = BoxRules.State.ROLLING


## Server only: free again, when the gun was taken, the time ran out (K12-A) or at a new match.
func clear() -> void:
	_left = 0.0
	buyer = 0
	state = BoxRules.State.IDLE


func _physics_process(delta: float) -> void:
	_time += delta
	if multiplayer.is_server() and state != BoxRules.State.IDLE:
		_left -= delta
		if _left <= 0.0:
			if state == BoxRules.State.ROLLING:
				_left = BoxRules.TAKE_TIME
				state = BoxRules.State.READY
			else:
				clear()  # nobody took it: the gun goes, with the money (K12-A)
	_show()


func _set_state(value: BoxRules.State) -> void:
	if value == state:
		return
	state = value
	_time = 0.0
	if not is_node_ready():
		return
	if state == BoxRules.State.ROLLING:
		_roll.pitch_scale = 1.0
		_roll.play()
	else:
		_roll.stop()
	_move_lid()


## The lid is open from the draw until the gun is taken or goes, and the light sinks into the box.
func _move_lid() -> void:
	if _lid_move != null:
		_lid_move.kill()
	var closed := state == BoxRules.State.IDLE
	var height := GAP_HEIGHT if closed else OPEN_GAP_HEIGHT
	_lid_move = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC)
	_lid_move.tween_property(_lid, "rotation:x", 0.0 if closed else LID_ANGLE, LID_TIME)
	_lid_move.tween_property(_gap, "position:y", height, LID_TIME)


## In the draw, the guns take turns and stop on the prize; then the prize waits over the box,
## blinking at the end (H17-Ok, H19-Ok). Free, the box shows no gun.
func _show() -> void:
	var shown := -1
	if state == BoxRules.State.ROLLING:
		shown = BoxRules.shown_weapon(_time, prize)
		_roll.pitch_scale = WorldSoundRules.roll_pitch(_time)
	elif state == BoxRules.State.READY and BoxRules.shows_waiting_gun(BoxRules.TAKE_TIME - _time):
		shown = prize
	for weapon in _models:
		_models[weapon].visible = weapon == shown
