class_name UpgradeMachine
extends Node3D
## The machine that upgrades the guns (PES-62, RF-29): the 3D printer "Oficina" (X257). It
## knows nothing of the map: any map, or the bus, may have it, as many times as it wants. The
## origin of the node is on the floor, against the wall, and the machine faces +Z.
## On the server: the state, the gun inside, who paid and the clock; the Synchronizer node sends
## them to every PC when they change, and to who joins later. The Upgrader of each player finds
## the machine by its group.
## On every PC: the gun on the plate, the printing head going from side to side over it, and the
## sounds.

const GROUP := &"upgrade_machines"
const HEAD_REACH := 0.32  # m the head goes to each side
const HEAD_PERIOD := 0.75  # s to go and come back

## The gun inside, already with its new number. Set by the server only.
var weapon: int = WeaponRules.Weapon.PISTOL
## The peer that paid, and the only one who may take the gun back. Set by the server only.
var buyer := 0
## Set by the server only.
var state := UpgradeRules.State.IDLE:
	set = _set_state

var _left := 0.0  # server only: s to the end of the work, or of the wait for the owner
var _time := 0.0  # s since the state changed, on this PC

## The gun on the plate of each [enum WeaponRules.Weapon], in the order of the enum.
@onready var _models: Array[Node3D] = [
	$Guns/Pistol,
	$Guns/Daily,
	$Guns/Sprint,
	$Guns/Deploy,
	$Guns/Deadline,
	$Guns/Revolver,
	$Guns/Smg,
	$Guns/Rifle,
	$Guns/DoubleBarrel,
	$Guns/Sniper,
	$Guns/Heavy,
	$Guns/Crossbow,
	$Guns/Launcher,
]
@onready var _head: Node3D = $Head
@onready var _light: OmniLight3D = $Light
@onready var _work_sound: AudioStreamPlayer3D = $WorkSound
@onready var _ready_sound: AudioStreamPlayer3D = $ReadySound
@onready var _front: Marker3D = $Front  # where a gun nobody took falls, thrown out of the machine


func _ready() -> void:
	for sound: AudioStreamPlayer3D in [_work_sound, _ready_sound]:
		sound.max_distance = WorldSoundRules.RANGE
		sound.unit_size = WorldSoundRules.UNIT_SIZE
	_show()


## Server only: [param peer_id] paid to upgrade [param gun], which is now inside.
func start(peer_id: int, gun: int) -> void:
	weapon = WeaponRules.upgrade(gun)
	buyer = peer_id
	_left = UpgradeRules.WORK_TIME
	state = UpgradeRules.State.WORKING


## Server only: free again, when the gun was taken or at a new match.
func clear() -> void:
	_left = 0.0
	buyer = 0
	state = UpgradeRules.State.IDLE


func _physics_process(delta: float) -> void:
	_time += delta
	if multiplayer.is_server() and state != UpgradeRules.State.IDLE:
		_left -= delta
		if _left <= 0.0:
			if state == UpgradeRules.State.WORKING:
				_left = UpgradeRules.TAKE_TIME
				state = UpgradeRules.State.READY
			else:
				_throw_out()
	_show()


## Server only: the owner did not come, or left the match. The gun falls in front of the machine,
## and anybody may pick it up (N198-A), so that nobody blocks the machine.
func _throw_out() -> void:
	var drops := get_tree().get_first_node_in_group(Drops.GROUP) as Drops
	if drops != null:
		drops.drop(weapon, WeaponRules.magazine(weapon), WeaponRules.max_reserve(weapon), _front)
	clear()


func _set_state(value: UpgradeRules.State) -> void:
	if value == state:
		return
	var before := state
	state = value
	_time = 0.0
	if not is_node_ready():
		return
	_work_sound.stop()
	if state == UpgradeRules.State.WORKING:
		_work_sound.play()
	elif state == UpgradeRules.State.READY and before == UpgradeRules.State.WORKING:
		_ready_sound.play()


func _show() -> void:
	var working := state == UpgradeRules.State.WORKING
	var swing := sin(TAU * _time / HEAD_PERIOD) if working else 0.0
	_head.position.x = swing * HEAD_REACH
	_light.visible = state != UpgradeRules.State.IDLE
	for index in _models.size():
		var inside := state != UpgradeRules.State.IDLE and index == WeaponRules.base(weapon)
		_models[index].visible = inside
		if inside:
			UpgradeGlow.show_on(_models[index], state == UpgradeRules.State.READY)
