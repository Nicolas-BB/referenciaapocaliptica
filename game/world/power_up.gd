class_name PowerUp
extends Node3D
## A power-up on the floor (PES-33, F21-A): a lit cube floating and turning, with its color and
## its name over it (X27-Ok). The factory of the power-ups creates it on every PC, the ones that
## join later included (L19-A). The node stands where the zombie died; each PC turns it and
## makes it blink at the end (N55-B). On the server: the clock; when it runs out, the node goes,
## and the factory removes it from every PC.

const GROUP := &"power_ups_on_floor"
const HEIGHT := 1.0  # m over the floor (X27-Ok)
const SPIN_SPEED := 90.0  # degrees per second, as the guns on the floor

## The power-up, as [enum PowerUpRules.Kind].
var kind: int = PowerUpRules.Kind.FORMAT

var _time := 0.0  # s since it appeared on this PC: the clock of the blinking
var _left := PowerUpRules.LIFETIME  # server only: s until it goes

@onready var _spinner: Node3D = $Spinner
@onready var _cube: MeshInstance3D = $Spinner/Cube
@onready var _label: Label3D = $Spinner/Name


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED  # lit the same in any light
	material.albedo_color = PowerUpRules.COLORS[kind]
	_cube.material_override = material
	_label.text = PowerUpRules.kind_name(kind)
	_label.modulate = PowerUpRules.COLORS[kind]
	_show()


func _physics_process(delta: float) -> void:
	_time += delta
	if multiplayer.is_server():
		_left -= delta
		if _left <= 0.0:
			queue_free()
			return
	_show()


func _show() -> void:
	_spinner.position = Vector3.UP * HEIGHT
	_cube.rotation.y = deg_to_rad(SPIN_SPEED * _time)
	_spinner.visible = PowerUpRules.shows(PowerUpRules.LIFETIME - _time)
