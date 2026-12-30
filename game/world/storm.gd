class_name Storm
extends Node
## The weather of the map (X114-A, RF-62). The [Horde] draws the rain of each wave on the server,
## and the Synchronizer node tells every PC, the ones that join later included. In the rain, a
## lightning now and then lights the map, and its thunder comes a bit later. With no rain, there is
## only a thunder from far away (W92-A). The server draws the moment, the delay and the thunder
## and tells every PC, so everyone sees and hears the same (N98-A, N122-A).
## It knows nothing of the office: any map with a moon can have one. The others find it by its
## group; a map with no storm is simply dry.

const GROUP := &"storms"
const LIGHTNING_COLOR := Color(0.8, 0.88, 1.0)
const LIGHTNING_ENERGY := 1.6  # of the light that takes the place of the moon
## With the shadows off the light goes through the walls, so it is weaker, not to flood the rooms
## with no window.
const LIGHTNING_ENERGY_NO_SHADOWS := 0.5
const LIGHTNING_PARAMETER := &"lightning"
const RAIN_PARAMETER := &"rain"
const THUNDERS: Array[AudioStream] = [
	preload("res://assets/sounds/thunder_1.ogg"),
	preload("res://assets/sounds/thunder_2.ogg"),
	preload("res://assets/sounds/thunder_3.ogg"),
]  # X174-A

## The light of the sky, which turns into the lightning for an instant.
@export var moon: DirectionalLight3D
## What shows the sky outside: its shader has the "lightning" and the "rain" parameters (0 to 1).
@export var sky: MeshInstance3D
## True while it rains. Sent by the server when it changes. Behind the main menu it always rains
## (X251-A).
@export var raining := true

## How much it rains on this PC, from 0 to 1: it comes and goes little by little (W91-A).
var amount := 0.0

var _wait := 0.0  # server only: s until the next lightning or thunder
var _time := INF  # s since the last lightning, on this PC
var _thunder_wait := 0.0  # s until the thunder of the last lightning; 0 when it has come

@onready var _thunder: AudioStreamPlayer3D = $Thunder
@onready var _moon_color := moon.light_color
@onready var _moon_energy := moon.light_energy
@onready var _sky_material: ShaderMaterial = sky.get_active_material(0)
@onready var _full_rain: float = _sky_material.get_shader_parameter(RAIN_PARAMETER)


func _enter_tree() -> void:
	add_to_group(GROUP)


func _exit_tree() -> void:
	# The material stays loaded for the next match.
	_sky_material.set_shader_parameter(RAIN_PARAMETER, _full_rain)


func _ready() -> void:
	amount = 1.0 if raining else 0.0
	_wait = StormRules.wait(raining, randf())
	_show(0.0)
	_show_rain()


## How much it rains in the map of [param tree], from 0 to 1.
static func rain_in(tree: SceneTree) -> float:
	var storm := tree.get_first_node_in_group(GROUP) as Storm
	return storm.amount if storm != null else 0.0


## Server only: it starts or stops raining.
func set_raining(value: bool) -> void:
	if value == raining:
		return
	raining = value
	_wait = StormRules.wait(raining, randf())


## Server only: a lightning now, in the rain or not, with its thunder [param thunder_delay] s later
## (N357-A). The next one of the weather waits its whole time again, not to come together with it.
func strike(thunder_delay: float) -> void:
	_wait = StormRules.wait(raining, randf())
	_strike.rpc(thunder_delay, randi_range(0, THUNDERS.size() - 1))


func _process(delta: float) -> void:
	if multiplayer.is_server():
		_wait -= delta
		if _wait <= 0.0:
			_wait = StormRules.wait(raining, randf())
			var thunder := randi_range(0, THUNDERS.size() - 1)
			if raining:
				_strike.rpc(StormRules.thunder_delay(randf()), thunder)
			else:
				_rumble.rpc(thunder)
	var target := 1.0 if raining else 0.0
	if amount != target:
		amount = move_toward(amount, target, delta / StormRules.RAIN_FADE)
		_show_rain()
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
	_thunder.volume_db = 0.0


## A thunder from so far away that its lightning does not show (W92-A).
@rpc("authority", "call_local", "reliable")
func _rumble(thunder: int) -> void:
	_thunder.stream = THUNDERS[thunder]
	_thunder.volume_db = StormRules.DRY_THUNDER_DB
	_thunder.play()


func _show(light: float) -> void:
	var strongest := LIGHTNING_ENERGY if Options.shadows else LIGHTNING_ENERGY_NO_SHADOWS
	moon.light_color = _moon_color.lerp(LIGHTNING_COLOR, light)
	moon.light_energy = lerpf(_moon_energy, strongest, light)
	_sky_material.set_shader_parameter(LIGHTNING_PARAMETER, light)


func _show_rain() -> void:
	_sky_material.set_shader_parameter(RAIN_PARAMETER, _full_rain * amount)
