class_name DroppedWeapon
extends Node3D
## A gun on the floor (PES-39, F18-Ok): the 3D gun lying down and turning slowly (H20-Ok).
## The factory of the drops creates it on every PC, the ones that join later included, with
## the gun, its ammo and the two ends of the throw (L17-Ok). The node stands where the gun
## lands, on the map or in the bus, which takes it along (N219-A); each PC draws the arc on its own
## (W15-A) and the blinking at the end (N42-A).
## On the server: the clock; when it runs out, the node goes, and the factory removes it from
## every PC. The Gun of each player finds it by its group, to pick it up (K13-Ok).

const GROUP := &"dropped_weapons"

## The gun, as [enum WeaponRules.Weapon], with the ammo it had (N43-A).
var weapon: int = WeaponRules.Weapon.PISTOL
var ammo := 0
var reserve := 0
## Where the throw started, seen from where it lands: the chest of the player who dropped it
## (W15-A).
var thrown_from := Vector3.ZERO

var _time := 0.0  # s since it appeared on this PC: the clock of the arc and of the blinking
var _left := DropRules.LIFETIME  # server only: s until it goes

@onready var _spinner: Node3D = $Spinner
@onready var _models: Array[Node3D] = [
	$Spinner/Pistol,
	$Spinner/Daily,
	$Spinner/Sprint,
	$Spinner/Deploy,
	$Spinner/Deadline,
	$Spinner/Revolver,
	$Spinner/Smg,
	$Spinner/Rifle,
	$Spinner/DoubleBarrel,
	$Spinner/Sniper,
	$Spinner/Heavy,
	$Spinner/Crossbow,
	$Spinner/Launcher,
]


func _ready() -> void:
	for index in _models.size():
		_models[index].visible = index == WeaponRules.base(weapon)
	UpgradeGlow.show_on(_models[WeaponRules.base(weapon)], WeaponRules.is_upgraded(weapon))
	_show()


func _physics_process(delta: float) -> void:
	_time += delta
	if multiplayer.is_server():
		_left -= delta
		if _left <= 0.0:
			queue_free()
			return
	_show()


## The arc from the chest to the floor, the turning, and the blinking at the end.
func _show() -> void:
	_spinner.position = DropRules.arc_position(thrown_from, Vector3.ZERO, _time)
	_spinner.rotation.y = deg_to_rad(DropRules.SPIN_SPEED * _time)
	_spinner.visible = DropRules.shows(DropRules.LIFETIME - _time)
