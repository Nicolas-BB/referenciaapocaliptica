class_name FireTrap
extends Trap
## The trap of the gas station (N258-A): the ground around the pumps burns, and so does every zombie
## that walks on it. The flames are drawn all at once, with no texture file, and their light changes
## slowly: it never blinks.

const FLAMES_SHADER := preload("res://game/world/flames.gdshader")
const FLAMES_PER_M2 := 0.75
const FLAME_SIZE := Vector2(1.3, 1.7)  # m: the card of one flame
const GROW_TIME := 0.5  # s to light up, and to go out
const LIGHT_ENERGY := 5.0
const LIGHT_PERIOD := 1.6  # s of its slow swing

var _burn_wait := 0.0  # server only: s until the next damage
var _flames: MultiMeshInstance3D
var _power := 0.0  # 0 is out, 1 is the whole fire
var _time := 0.0

@onready var _glow: OmniLight3D = $Area/Glow
@onready var _sound: AudioStreamPlayer3D = $Area/Sound


func _ready() -> void:
	var count := roundi(area_size.x * area_size.z * FLAMES_PER_M2)
	_flames = _make_flames(Vector2(area_size.x, area_size.z), count)
	area.add_child(_flames)
	_sound.max_distance = WorldSoundRules.RANGE * 1.5
	_sound.unit_size = WorldSoundRules.UNIT_SIZE
	super()
	_show_power()


## Some flames, for the menu to prepare the video card.
static func sample() -> Node3D:
	return _make_flames(Vector2.ONE, 3)


func _process(delta: float) -> void:
	var goal := 1.0 if state == TrapRules.State.WORKING else 0.0
	if goal == 0.0 and _power == 0.0:
		return
	_time += delta
	_power = move_toward(_power, goal, delta / GROW_TIME)
	_show_power()


func _work(delta: float) -> void:
	_burn_wait -= delta
	if _burn_wait > 0.0:
		return
	_burn_wait = TrapRules.FIRE_INTERVAL
	for zombie in _zombies_inside():
		zombie.take_damage(TrapRules.fire_damage(zombie.full_health))  # nobody earns (N260-A)


func _show_work(on: bool) -> void:
	if on and not Network.dedicated:
		_sound.play()
	else:
		_sound.stop()


func _show_power() -> void:
	_flames.visible = _power > 0.0
	_glow.visible = _power > 0.0
	var material := _flames.material_override as ShaderMaterial
	material.set_shader_parameter("power", _power)
	_glow.light_energy = LIGHT_ENERGY * _power * (1.0 + 0.15 * sin(TAU * _time / LIGHT_PERIOD))


## [param count] flames spread over [param size], along X and Z, the same on every PC.
static func _make_flames(size: Vector2, count: int) -> MultiMeshInstance3D:
	var card := QuadMesh.new()
	card.size = FLAME_SIZE
	card.center_offset = Vector3(0.0, FLAME_SIZE.y / 2.0, 0.0)
	var all := MultiMesh.new()
	all.transform_format = MultiMesh.TRANSFORM_3D
	all.use_custom_data = true
	all.mesh = card
	all.instance_count = count
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	for index in count:
		var place := Vector3(rng.randf() - 0.5, 0.0, rng.randf() - 0.5) * Vector3(size.x, 0, size.y)
		var scale := rng.randf_range(0.6, 1.25)
		all.set_instance_transform(index, Transform3D(Basis.from_scale(Vector3.ONE * scale), place))
		all.set_instance_custom_data(index, Color(rng.randf(), 0.0, 0.0))
	var material := ShaderMaterial.new()
	material.shader = FLAMES_SHADER
	var flames := MultiMeshInstance3D.new()
	flames.multimesh = all
	flames.material_override = material
	flames.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return flames
