class_name InternetLights
extends Node3D
## The lights of a map that come on when the internet is back, on every PC (N284-A). Its children
## are the new lights; the lists have what was already there: what glows, what goes out and the
## lamps that stop failing. It only follows the [InternetRack], so each map has its own.

const FADE_TIME := 1.5  # s to come on, slowly: no flash (RNF)

@export var rack: InternetRack
@export var glowing: Array[GeometryInstance3D]
@export var glow: StandardMaterial3D  ## What the glowing ones are made of, with the light on.
@export var put_out: Array[Node3D]
@export var lamps: Array[HallLamp]

var _energy: Array[float] = []
var _fade: Tween


func _ready() -> void:
	for light: Light3D in get_children():
		_energy.append(light.light_energy)
	rack.changed.connect(_show_state)
	_show_state()


func _show_state() -> void:
	var on := rack.solved
	if _fade != null:
		_fade.kill()
	visible = on
	for shape in glowing:
		shape.material_override = glow if on else null
	for node in put_out:
		node.visible = not on
	for lamp in lamps:
		lamp.repaired = on
	if not on:
		return
	_fade = create_tween().set_parallel()
	for index in get_child_count():
		var light := get_child(index) as Light3D
		light.light_energy = 0.0
		_fade.tween_property(light, "light_energy", _energy[index], FADE_TIME)
