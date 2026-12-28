class_name LureTrap
extends Trap
## The trap of the shopping (N258-A): a song calls every zombie of the place to the Sound node, and
## they gather around it (N271-A). It does nothing to the "Vulto", which belongs to the fog
## (N273-A), nor to the zombies in the bus. Its light changes slowly: it never blinks.

const RINGS_SHADER := preload("res://game/world/sound_rings.gdshader")
const RINGS_SIZE := 13.0  # m from side to side
const RINGS_HEIGHT := 0.05  # m over the floor
const LIGHT_ENERGY := 3.0
const LIGHT_COLORS: Array[Color] = [Color(1.0, 0.35, 0.7), Color(1.0, 0.75, 0.3)]
const LIGHT_PERIOD := 5.0  # s from one color to the other and back
const GROW_TIME := 0.5  # s to light up, and to go out

var _power := 0.0  # 0 is off, 1 is the whole light
var _time := 0.0
var _rings: MeshInstance3D

@onready var _sound: AudioStreamPlayer3D = $Area/Sound
@onready var _glow: OmniLight3D = $Area/Sound/Glow


func _ready() -> void:
	_rings = _make_rings()
	_sound.add_child(_rings)
	_rings.global_position = Vector3(
		_sound.global_position.x, area.global_position.y + RINGS_HEIGHT, _sound.global_position.z
	)
	_sound.max_distance = WorldSoundRules.RANGE * 2.0
	_sound.unit_size = WorldSoundRules.UNIT_SIZE
	super()
	_show_power()


## The rings on the floor, for the menu to prepare the video card.
static func sample() -> Node3D:
	return _make_rings()


func _process(delta: float) -> void:
	var goal := 1.0 if state == TrapRules.State.WORKING else 0.0
	if goal == 0.0 and _power == 0.0:
		return
	_time += delta
	_power = move_toward(_power, goal, delta / GROW_TIME)
	_show_power()


func _work(_delta: float) -> void:
	for zombie in _zombies_inside():
		if not zombie.riding and not ZombieKinds.is_extra(zombie.kind):
			zombie.lure(_sound.global_position)


func _show_work(on: bool) -> void:
	if on and not Network.dedicated:
		_sound.play()
	else:
		_sound.stop()


func _show_power() -> void:
	_rings.visible = _power > 0.0
	_glow.visible = _power > 0.0
	(_rings.material_override as ShaderMaterial).set_shader_parameter(&"power", _power)
	_glow.light_energy = LIGHT_ENERGY * _power
	var share := 0.5 - 0.5 * cos(TAU * _time / LIGHT_PERIOD)
	_glow.light_color = LIGHT_COLORS[0].lerp(LIGHT_COLORS[1], share)


static func _make_rings() -> MeshInstance3D:
	var floor_plane := PlaneMesh.new()
	floor_plane.size = Vector2.ONE * RINGS_SIZE
	var material := ShaderMaterial.new()
	material.shader = RINGS_SHADER
	var rings := MeshInstance3D.new()
	rings.mesh = floor_plane
	rings.material_override = material
	rings.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return rings
