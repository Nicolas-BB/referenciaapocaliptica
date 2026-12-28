class_name GasTrap
extends Trap
## The trap of the data center (N258-A): the gas against fires fills the building, and every zombie
## in it walks and hits slower (N267-A, N268-A). It does nothing to the players but hide the place
## (N269-A): the [Fog] of each PC asks how much gas there is at its camera.

const COLOR := Color(0.6, 0.66, 0.73)
const STRENGTH := 0.55  # of the puffs, from 0 to 1
const FILL_TIME := 1.5  # s to fill the place, and to clear it
const M2_PER_PUFF := 14.0  # few: each one covers much of the screen of the weak PCs
const PUFF_WIDTH := Vector2(3.5, 5.0)  # m, from the smallest to the largest
const PUFF_MARGIN := 4.2  # m from the walls: half a puff and its drift stay inside

var _gas := 0.0  # 0 is none, 1 is the whole place
var _material := Mist.new_material()
var _puffs: MultiMeshInstance3D

@onready var _sound: AudioStreamPlayer3D = $Area/Sound


func _ready() -> void:
	_material.set_shader_parameter(&"color", COLOR)
	_puffs = _make_puffs()
	area.add_child(_puffs)
	_sound.max_distance = WorldSoundRules.RANGE * 1.5
	_sound.unit_size = WorldSoundRules.UNIT_SIZE
	super()
	_show_gas()


## How much gas there is at [param point], from 0 to 1, on this PC.
static func gas_at(tree: SceneTree, point: Vector3) -> float:
	var most := 0.0
	for trap: Trap in tree.get_nodes_in_group(GROUP):
		var gas_trap := trap as GasTrap
		if gas_trap == null or gas_trap._gas == 0.0:
			continue
		if TrapRules.is_inside(gas_trap.area.to_local(point), gas_trap.area_size):
			most = maxf(most, gas_trap._gas)
	return most


func _process(delta: float) -> void:
	var goal := 1.0 if state == TrapRules.State.WORKING else 0.0
	if _gas == goal:
		return
	_gas = move_toward(_gas, goal, delta / FILL_TIME)
	_show_gas()


func _work(_delta: float) -> void:
	for zombie in _zombies_inside():
		zombie.slow_down()


func _show_work(on: bool) -> void:
	if on and not Network.dedicated:
		_sound.play()
	else:
		_sound.stop()


func _show_gas() -> void:
	_puffs.visible = _gas > 0.0
	_material.set_shader_parameter(&"strength", STRENGTH * _gas)


## The clouds that show the gas from outside, all drawn at once and the same on every PC.
func _make_puffs() -> MultiMeshInstance3D:
	var all := MultiMesh.new()
	all.transform_format = MultiMesh.TRANSFORM_3D
	all.mesh = Mist.puff_of(_material)
	all.instance_count = ceili(area_size.x * area_size.z / M2_PER_PUFF)
	var free := Vector2(area_size.x, area_size.z) - Vector2.ONE * PUFF_MARGIN * 2.0
	free = free.max(Vector2.ZERO)
	var random := RandomNumberGenerator.new()
	random.seed = 1
	for index in all.instance_count:
		var place := Vector3(random.randf() - 0.5, 0.0, random.randf() - 0.5)
		place *= Vector3(free.x, 0.0, free.y)
		var width := random.randf_range(PUFF_WIDTH.x, PUFF_WIDTH.y)
		var size := Vector3(width, area_size.y * random.randf_range(0.7, 0.95), 1.0)
		all.set_instance_transform(index, Transform3D(Basis.from_scale(size), place))
	var puffs := MultiMeshInstance3D.new()
	puffs.multimesh = all
	puffs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	puffs.extra_cull_margin = PUFF_WIDTH.y
	return puffs
