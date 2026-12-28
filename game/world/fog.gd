class_name Fog
extends Node3D
## The fog of the city (RF-52, W66-A). Each PC shows its own, from where its camera is: the rules
## are in [FogRules], and nothing goes through the network. The server asks it where the 404 may
## hunt. A map with no fog simply has no node like this one: the others find it by its group.
## The origin of the node is on the ground, in the middle of the city.

const GROUP := &"fogs"
const DEPTH_PARAMETER := &"fog_depth"  # for the shaders that add light, see eyes.gdshader
const SKY_PARAMETER := &"sky_cover"  # for the sky, see night_sky.gdshader
const SMOOTH := 4.0  # 1/s: how fast the fog on the screen follows the place
const FAR := 150.0  # m the camera sees with no fog
const FAR_SLACK := 2.0  # m the camera sees after the fog has covered everything
const COVERED := 0.999  # as thick as this, the sky is the color of the fog
const RAIN_COVER := 0.6  # how much of the sky the rain hides, from 0 to 1

## Lighter than the night, for the bodies to show against it.
@export var color := Color(0.14, 0.165, 0.21)
@export var tunnel_color := Color(0.11, 0.065, 0.035)  # with its orange lamps
@export var far_color := Color(0.03, 0.04, 0.07)  # seen from afar, from a place with no fog
@export var gas_color := Color(0.42, 0.47, 0.53)  # inside the gas of a trap (N269-A)
## m over the origin: with the camera higher than this, in the office, there is no fog.
@export var height := 4.0

## How thick it is on this screen, from 0 to 1.
var shown := 0.0

var _sight := FogRules.NO_FOG
var _past_bus := 0.0  # from 0 to 1: how much the camera is in the bus
var _in_tunnel := 0.0  # from 0 to 1
var _rain := 0.0  # from 0 to 1
var _gas := 0.0  # from 0 to 1: how much the camera is in the gas of a trap
var _environment: Environment


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	_environment = get_viewport().find_world_3d().environment
	if _environment == null:
		set_process(false)
		return
	# Always on, even with nothing to show: turning it on in the middle of a match would stop the
	# game for a moment, while the video card gets ready.
	_environment.fog_enabled = true
	_environment.fog_mode = Environment.FOG_MODE_DEPTH
	_environment.fog_light_energy = 1.0
	_environment.fog_density = 1.0
	_environment.fog_depth_curve = 1.0
	_environment.fog_sky_affect = 0.0
	_show()


func _exit_tree() -> void:
	if _environment != null:
		RenderingServer.global_shader_parameter_set(SKY_PARAMETER, Vector4.ZERO)


## True when [param point], on the map, is where the 404 hunts.
func is_thick(point: Vector3) -> bool:
	return point.y < global_position.y + height and FogRules.is_thick(_flat(point))


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var eye := camera.global_position
	var upstairs := eye.y > global_position.y + height
	_rain = Storm.rain_in(get_tree())
	var sight := FogRules.NO_FOG if upstairs else FogRules.sight(_flat(eye), _rain)
	var thick := 0.0 if upstairs else FogRules.thickness(_flat(eye))
	var gas := GasTrap.gas_at(get_tree(), eye)
	sight = FogRules.sight_in_gas(sight, gas)
	var bus := get_tree().get_first_node_in_group(Bus.GROUP) as Bus
	var aboard := bus != null and BusRules.is_inside(bus.to_local(eye) + Vector3.DOWN)
	var share := 1.0 - exp(-SMOOTH * delta)
	# From one floor to the other, at once: there is nothing of the street to see in between.
	if upstairs or _sight >= FogRules.NO_FOG:
		share = 1.0
	_sight = lerpf(_sight, sight, share)
	shown = lerpf(shown, thick, share)
	if absf(shown - thick) < 0.001:
		shown = thick
	_gas = lerpf(_gas, gas, share)
	if absf(_gas - gas) < 0.001:
		_gas = gas
	_in_tunnel = lerpf(_in_tunnel, 0.0 if upstairs else FogRules.in_tunnel(_flat(eye)), share)
	_past_bus = lerpf(_past_bus, 1.0 if aboard else 0.0, share)
	_show()
	# With the sky covered too, nothing after the fog shows: the weak PCs do not draw it.
	var end := _environment.fog_depth_end + FAR_SLACK
	camera.far = minf(FAR, end) if maxf(shown, _gas) >= COVERED else FAR


func _show() -> void:
	var outside := FogRules.reach(_sight, false)
	var reach := outside.lerp(FogRules.reach(_sight, true), _past_bus)
	_environment.fog_depth_begin = reach.x
	_environment.fog_depth_end = reach.y
	var close := far_color.lerp(color, shown).lerp(tunnel_color, _in_tunnel)
	close = close.lerp(gas_color, _gas)
	_environment.fog_light_color = close
	# In the rain, the clouds hide part of the moon.
	var hidden := maxf(maxf(shown, _gas), RAIN_COVER * _rain)
	var cover := Vector4(close.r, close.g, close.b, hidden)
	RenderingServer.global_shader_parameter_set(SKY_PARAMETER, cover)
	RenderingServer.global_shader_parameter_set(DEPTH_PARAMETER, reach)


func _flat(point: Vector3) -> Vector2:
	var local := to_local(point)
	return Vector2(local.x, local.z)
