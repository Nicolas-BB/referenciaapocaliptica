class_name Antenna
extends StaticBody3D
## The tall antenna of the Central de Dados (W118-A), built by code, with a red light on top that
## blinks slowly, like the one of the [PowerTower] but not together with it. Only for the looks;
## its feet stop people. The origin is on the ground, in the middle.

const HEIGHT := 22.0  # m
const LEVELS := 11
const HALF := Vector2(0.95, 0.3)  # m from the middle to each leg, on the ground and on top
const TIP := 3.0  # m of the thin rod over it
const PHASE := 1.0  # s after the light of the tower
const RED := Color(0.62, 0.14, 0.1, 0.5)  # the alpha is how much it rusts
const WHITE := Color(0.78, 0.78, 0.76, 0.5)
const DISH := Color(0.8, 0.82, 0.82, 0.25)
const DARK := Color(0.12, 0.13, 0.14, 0.0)

var _time := 0.0

@onready var _bulb: MeshInstance3D = $Bulb
@onready var _halo: MeshInstance3D = $Halo


func _ready() -> void:
	var tool := SolidTool.new()
	for level in LEVELS:
		var low := _corners(level)
		var high := _corners(level + 1)
		var color := RED if level % 4 < 2 else WHITE
		for corner in 4:
			var next := (corner + 1) % 4
			tool.add_rod(low[corner], high[corner], Vector2.ONE * 0.1, color, 4, false)
			tool.add_rod(low[corner], high[next], Vector2.ONE * 0.05, color, 3, false)
			tool.add_rod(high[corner], high[next], Vector2.ONE * 0.05, color, 3, false)
	var top := Vector3.UP * HEIGHT
	tool.add_rod(top, top + Vector3.UP * TIP, Vector2(0.12, 0.05), WHITE, 5)
	for foot in _corners(0):
		tool.add_box(foot + Vector3.UP * 0.12, Vector3(0.4, 0.3, 0.4), DARK)
	_add_dish(tool, 12.5, 0.4, 1.5)
	_add_dish(tool, 15.5, 2.6, 1.1)
	_add_dish(tool, 18.0, 4.4, 0.9)
	for index in 3:  # the long boxes of the phones
		var out := Vector3.RIGHT.rotated(Vector3.UP, index * TAU / 3.0)
		var middle := Vector3.UP * 20.6 + out * 0.75
		tool.add_box(middle, Vector3(0.14, 1.6, 0.3), DISH, Basis(Vector3.UP, index * TAU / 3.0))
		tool.add_rod(Vector3.UP * 20.6, middle, Vector2.ONE * 0.06, DARK, 4)
	var picture := MeshInstance3D.new()
	picture.mesh = tool.commit(BusLook.paint())
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(picture)


func _process(delta: float) -> void:
	_time += delta
	# With the flashing lights off in the options, it stays lit, like the lamps (X115-A).
	var light := TowerRules.light(_time + PHASE) if Options.flashing else 1.0
	_bulb.visible = light > 0.3
	(_halo.mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("strength", light)


## The four legs at one level, going round.
static func _corners(level: int) -> Array[Vector3]:
	var part := level / float(LEVELS)
	var out := lerpf(HALF.x, HALF.y, part)
	var up := HEIGHT * part
	return [
		Vector3(-out, up, -out),
		Vector3(out, up, -out),
		Vector3(out, up, out),
		Vector3(-out, up, out)
	]


## A round dish at [param height] m, turned to [param angle], [param wide] m wide.
static func _add_dish(tool: SolidTool, height: float, angle: float, wide: float) -> void:
	var out := Vector3.BACK.rotated(Vector3.UP, angle)
	var back := Vector3.UP * height + out * 0.75
	tool.add_rod(Vector3.UP * height, back, Vector2.ONE * 0.1, DARK, 5)
	tool.add_rod(back, back + out * 0.16, Vector2(wide * 0.45, wide), DISH, 16)
	tool.add_rod(back + out * 0.16, back + out * 0.36, Vector2(wide, wide), DISH, 16)
