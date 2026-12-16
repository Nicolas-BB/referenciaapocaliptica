class_name Flashlight
extends SpotLight3D
## The flashlight of a player (RF-54). The owner turns it on and off with F (N92-A), also while
## down (N95-A), and it follows her camera. Every PC shows the light of everyone, but only the
## own one casts shadows, because shadows are heavy (N93-A, RNF-01).
## It belongs to the owner, like the rest of the player: the Synchronizer of the player sends
## "pitch" every frame, with the place and the turn, and "on" when it changes.

const OWN_PLACE := Vector3(-0.2, -0.15, 0.0)  # m from the camera: aside, for the shadows to show
const OTHERS_FORWARD := 0.35  # m in front of the body, so it does not light its own body

var on := true
## How far up she looks, in radians. The owner reads it from the camera; the others, from here.
var pitch: float:
	get:
		return _camera.rotation.x if _is_mine else _shown_pitch
	set(value):
		_shown_pitch = value

var _is_mine := false
var _shown_pitch := 0.0

@onready var _player: Player = get_parent()
@onready var _camera: Camera3D = _player.get_node("Camera3D")


func _ready() -> void:
	_is_mine = is_multiplayer_authority()
	spot_range = FlashlightRules.light_range(_is_mine)
	Options.changed.connect(_apply_options)
	_apply_options()
	set_process_unhandled_input(_is_mine)


func _apply_options() -> void:
	shadow_enabled = _is_mine and Options.shadows  # X111-A


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("toggle_flashlight") or not Player.controls_enabled:
		return
	if _player.health.state != DownRules.State.SPECTATOR:
		on = not on


func _process(_delta: float) -> void:
	visible = FlashlightRules.is_lit(on, _player.health.state)
	if not visible:
		return
	if _is_mine:
		global_transform = _camera.global_transform.translated_local(OWN_PLACE)
		return
	var height := FlashlightRules.height(_player.crouched, _player.health.state)
	rotation = Vector3(pitch, 0.0, 0.0)
	position = Vector3(0.0, height, 0.0) - basis.z * OTHERS_FORWARD
