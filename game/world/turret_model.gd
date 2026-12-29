class_name TurretModel
extends Node3D
## How the [Turret] looks (X293-A): a small gun on a metal tripod, with a light on top. Also the
## see-through one that shows where it goes (K28-A).

const LEG_ANGLE := 0.44  # rad, open
const LEG_FOLDED := 0.06
const HEAD_LOW := 0.72  # m, folded
const HEAD_HIGH := 1.32  # m, open: the height of the shots
const GUN_FOLDED := -1.1  # rad: it hangs down
const KICK := 0.06  # m back at each shot
const KICK_RETURN := 0.6  # m/s
const READY_COLOR := Color(0.2, 1.0, 0.4)
const ENDING_COLOR := Color(1.0, 0.15, 0.1)

var _opened := 1.0

@onready var _legs: Array[Node3D] = [$Leg1/Tilt, $Leg2/Tilt, $Leg3/Tilt]
@onready var _hub: Node3D = $Hub
@onready var _head: Node3D = $Head
@onready var _gun: Node3D = $Head/Gun
@onready var _barrel: Node3D = $Head/Gun/Barrel
@onready var _flash: Node3D = $Head/Gun/Barrel/Flash
@onready var _light: StandardMaterial3D = ($Head/Lamp as MeshInstance3D).material_override


func _ready() -> void:
	_flash.hide()
	show_open(1.0)
	show_ending(false)


func _process(delta: float) -> void:
	_barrel.position.z = move_toward(_barrel.position.z, 0.0, KICK_RETURN * delta)


## [param share] goes from 0, folded on the floor, to 1, ready.
func show_open(share: float) -> void:
	_opened = smoothstep(0.0, 1.0, share)
	for leg in _legs:
		leg.rotation.x = lerpf(LEG_FOLDED, LEG_ANGLE, _opened)
	var height := lerpf(HEAD_LOW, HEAD_HIGH, _opened)
	_head.position.y = height
	_hub.position.y = height - 0.27
	for leg: Node3D in [$Leg1, $Leg2, $Leg3]:
		leg.position.y = height - 0.32
		leg.scale = Vector3.ONE * (height - 0.32) / (HEAD_HIGH - 0.32)


## [param aim]: up or down, and to the side, in radians.
func look(aim: Vector2) -> void:
	_head.rotation.y = aim.y
	_gun.rotation.x = lerpf(GUN_FOLDED, aim.x, _opened)


func show_ending(ending: bool) -> void:
	_light.albedo_color = ENDING_COLOR if ending else READY_COLOR


func show_flash(value: bool) -> void:
	_flash.visible = value


func kick() -> void:
	_barrel.position.z = KICK


## Where the bullets leave it, in the world.
func mouth() -> Vector3:
	return _flash.global_position
