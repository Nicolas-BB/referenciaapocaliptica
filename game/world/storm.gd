class_name Storm
extends Node
## The storm outside (X114-A): now and then, a lightning lights the map through the openings,
## and its thunder comes a bit later, from far away. The server draws the moment, the delay and
## the thunder and tells every PC, so everyone sees and hears the same (N98-A, N122-A).
## It knows nothing of the office: any map with a moon can have it, the street of the bus too.

const LIGHTNING_COLOR := Color(0.8, 0.88, 1.0)
const LIGHTNING_ENERGY := 1.6  # of the light that takes the place of the moon
## With the shadows off the light goes through the walls, so it is weaker, not to flood the rooms
## with no window.
const LIGHTNING_ENERGY_NO_SHADOWS := 0.5
const LIGHTNING_PARAMETER := &"lightning"
const THUNDERS: Array[AudioStream] = [
	preload("res://assets/sounds/thunder_1.ogg"),
	preload("res://assets/sounds/thunder_2.ogg"),
	preload("res://assets/sounds/thunder_3.ogg"),
]  # X174-A

## The light of the sky, which turns into the lightning for an instant.
@export var moon: DirectionalLight3D
## What shows the sky outside: its shader has the "lightning" parameter (0 to 1).
@export var sky: MeshInstance3D

var _wait := 0.0  # server only: s until the next lightning
var _time := INF  # s since the last lightning, on this PC
var _thunder_wait := 0.0  # s until the thunder of the last lightning; 0 when it has come

@onready var _thunder: AudioStreamPlayer3D = $Thunder
@onready var _moon_color := moon.light_color
@onready var _moon_energy := moon.light_energy
@onready var _sky_material: ShaderMaterial = sky.get_active_material(0)


func _ready() -> void:
	_wait = _next_wait()
	_show(0.0)


func _process(delta: float) -> void:
	if multiplayer.is_server():
		_wait -= delta
		if _wait <= 0.0:
			_wait = _next_wait()
			_strike.rpc(StormRules.thunder_delay(randf()), randi_range(0, THUNDERS.size() - 1))
	if _thunder_wait > 0.0:
		_thunder_wait -= delta
		if _thunder_wait <= 0.0:
			_thunder.play()  # with the flashing lights off too (N123-A)
	if _time < StormRules.flash_seconds():
		_time += delta
		# Each PC may turn it off, and the others still see it (X114-A)
		_show(StormRules.light(_time) if Options.flashing else 0.0)


@rpc("authority", "call_local", "reliable")
func _strike(thunder_delay: float, thunder: int) -> void:
	_time = 0.0
	_thunder_wait = thunder_delay
	_thunder.stream = THUNDERS[thunder]


func _show(light: float) -> void:
	var strongest := LIGHTNING_ENERGY if Options.shadows else LIGHTNING_ENERGY_NO_SHADOWS
	moon.light_color = _moon_color.lerp(LIGHTNING_COLOR, light)
	moon.light_energy = lerpf(_moon_energy, strongest, light)
	_sky_material.set_shader_parameter(LIGHTNING_PARAMETER, light)


func _next_wait() -> float:
	return randf_range(StormRules.MIN_WAIT, StormRules.MAX_WAIT)
