class_name PaperBlast
extends MultiMeshInstance3D
## The sheets of paper that fly out of a zombie overloaded by the Deadline (X217-A): they spread
## up to the reach of the blast, spinning, and shrink away. All of them are one drawing for the
## video card, for the weak PCs, and each PC draws its own.

const TIME := 1.6  # s until all of them are gone
const SHEETS := 36
const SIZE := Vector2(0.21, 0.3)  # m: A4
const COLOR := Color(0.72, 0.72, 0.69)  # any lighter, and the flashlight burns them out
const DRAG := 2.5  # per second: they leave fast and float at the end
const FALL := 1.2  # m/s, floating down
const SHRINK := 0.3  # the last share of TIME, when they shrink

var _time := 0.0
var _ways: Array[Vector3] = []  # where each one ends, from the middle, without the fall
var _axes: Array[Vector3] = []
var _spins: Array[float] = []  # radians per second


func _ready() -> void:
	var sheet := QuadMesh.new()
	sheet.size = SIZE
	var material := StandardMaterial3D.new()
	material.albedo_color = COLOR
	material.roughness = 1.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED  # paper shows on both sides
	sheet.material = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = sheet
	multimesh.instance_count = SHEETS
	var reach := DeadlineRules.BLAST_RADIUS
	custom_aabb = AABB(Vector3.ONE * -reach, Vector3.ONE * reach * 2.0)
	for index in SHEETS:
		var way := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
		way.y = randf_range(-0.2, 0.7)
		_ways.append(way.normalized() * randf_range(0.3, 1.0) * reach)
		_axes.append(Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized())
		_spins.append(randf_range(4.0, 12.0))
	_place()


func _process(delta: float) -> void:
	_time += delta
	if _time >= TIME:
		queue_free()
		return
	_place()


func _place() -> void:
	var travel := 1.0 - exp(-DRAG * _time)
	var size := clampf((1.0 - _time / TIME) / SHRINK, 0.0, 1.0)
	for index in SHEETS:
		var turn := Basis(_axes[index], _spins[index] * _time + index)
		var place := _ways[index] * travel + Vector3.DOWN * FALL * travel * _time
		multimesh.set_instance_transform(index, Transform3D(turn.scaled(Vector3.ONE * size), place))
