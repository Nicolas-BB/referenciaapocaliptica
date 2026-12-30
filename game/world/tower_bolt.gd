class_name TowerBolt
extends MeshInstance3D
## The lightning that comes down the tower at the end of the [Siege] (N357-A), to the ground in the
## middle, where the group sees it. Each one has another shape, and its light rises only once (see
## [constant StormRules.FLASH]). With the flashing lights off, there is none on this PC. The origin
## is on the ground, where it hits.

const TOP := 95.0  # m: up in the clouds
const STEPS := 40
const SWAY := 1.3  # m to each side
const THICK := 0.22  # m, of the main one
const BRANCHES := 7
const BRANCH_STEPS := 6
const COLOR := Color(0.75, 0.86, 1.0)

var _time := INF
var _material := StandardMaterial3D.new()


func _ready() -> void:
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material.disable_fog = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visible = false
	set_process(false)


func strike() -> void:
	if Network.dedicated or not Options.flashing:
		return
	mesh = _draw_bolt()
	_time = 0.0
	set_process(true)


func _process(delta: float) -> void:
	_time += delta
	visible = _time < StormRules.flash_seconds()
	set_process(visible)
	_material.albedo_color = Color(COLOR, StormRules.light(_time))


func _draw_bolt() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points := _path(Vector3.ZERO, Vector3(randf_range(-8, 8), TOP, randf_range(-8, 8)), STEPS)
	_add_path(tool, points, THICK)
	for _index in BRANCHES:
		var from := points[randi_range(3, STEPS - 2)]
		var way := Vector3(randf_range(-1, 1), randf_range(-0.6, 0.1), randf_range(-1, 1))
		_add_path(tool, _path(from, from + way * 7.0, BRANCH_STEPS), THICK * 0.4)
	tool.set_material(_material)
	return tool.commit()


func _path(from: Vector3, to: Vector3, steps: int) -> PackedVector3Array:
	var points := PackedVector3Array()
	var sway := SWAY * minf(1.0, steps / float(STEPS) * 2.0)  # a branch bends less
	for step in steps + 1:
		var bent := Vector3(randf_range(-1, 1), randf_range(-0.4, 0.4), randf_range(-1, 1)) * sway
		var free := 0.0 if step == 0 else 1.0
		points.append(from.lerp(to, step / float(steps)) + bent * free)
	return points


## Two crossed ribbons, to be seen from every side.
func _add_path(tool: SurfaceTool, points: PackedVector3Array, thick: float) -> void:
	for side: Vector3 in [Vector3.RIGHT * thick / 2.0, Vector3.BACK * thick / 2.0]:
		for index in points.size() - 1:
			var from := points[index]
			var to := points[index + 1]
			for point: Vector3 in [
				from - side, from + side, to - side, from + side, to + side, to - side
			]:
				tool.add_vertex(point)
