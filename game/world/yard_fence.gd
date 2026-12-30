class_name YardFence
extends Node3D
## A tall wire fence with barbed wire on top (W118-A), built by code around a yard. It is open
## between one run and the next. As in [WireFence], the wire stops the players, the zombies walk
## around it and the shots go through. The points are (x, z), in the space of the node, whose
## origin is on the ground.

const HEIGHT := 2.4  # m
const BAY := 2.6  # m between two posts, more or less
const ARM := Vector2(0.28, 0.32)  # m of the arms of the barbed wire, outwards and up
const BARBED := 3  # wires
const STEEL := Color(0.5, 0.52, 0.54, 0.45)  # the alpha is how much it rusts
const LIGHT_STEEL := Color(0.62, 0.64, 0.66, 0.3)

## The pieces that stand: from and to, one pair after the other.
@export var runs: PackedVector2Array = []
## The pieces lying on the ground, inside the yard: from and to.
@export var fallen: PackedVector2Array = []
## The sliding gate, open beside its place: from and to.
@export var leaf: PackedVector2Array = []
@export var wire: Material


func _ready() -> void:
	var middle := Vector3.ZERO
	for point in runs:
		middle += _on_ground(point) / runs.size()
	for index in range(0, runs.size() - 1, 2):
		_add_run(_on_ground(runs[index]), _on_ground(runs[index + 1]), middle)
	for index in range(0, fallen.size() - 1, 2):
		_add_fallen(_on_ground(fallen[index]), _on_ground(fallen[index + 1]), middle)
	if leaf.size() == 2:
		_add_leaf(_on_ground(leaf[0]), _on_ground(leaf[1]))


static func _on_ground(point: Vector2) -> Vector3:
	return Vector3(point.x, 0.0, point.y)


## The way out of the yard, across the line between two points.
static func _outwards(from: Vector3, to: Vector3, middle: Vector3) -> Vector3:
	var out := from.direction_to(to).cross(Vector3.UP)
	return out if out.dot(from - middle) > 0.0 else -out


func _add_run(from: Vector3, to: Vector3, middle: Vector3) -> void:
	var tool := SolidTool.new()
	var up := Vector3.UP * HEIGHT
	var arm := _outwards(from, to, middle) * ARM.x + Vector3.UP * ARM.y
	var count := maxi(1, roundi(from.distance_to(to) / BAY))
	for index in count + 1:
		var foot := from.lerp(to, index / float(count))
		tool.add_rod(foot, foot + up, Vector2.ONE * 0.075, STEEL, 6)
		tool.add_rod(foot + up, foot + up + arm, Vector2(0.05, 0.035), STEEL, 4)
	tool.add_rod(from + up, to + up, Vector2.ONE * 0.045, STEEL, 5, false)
	for index in BARBED:
		var high := up + arm * (index + 1) / BARBED
		tool.add_rod(from + high, to + high, Vector2.ONE * 0.018, LIGHT_STEEL, 3, false)
	_show(tool, func(sheet: SurfaceTool) -> void: WireFence.add_panel(sheet, from, to, up))
	add_child(WireFence.make_body(from, to, HEIGHT))


## Only for the looks: people walk over it.
func _add_fallen(from: Vector3, to: Vector3, middle: Vector3) -> void:
	var tool := SolidTool.new()
	var over := -_outwards(from, to, middle) * HEIGHT * 0.97 + Vector3.UP * 0.14
	var lift := Vector3.UP * 0.05
	for foot: Vector3 in [from, to]:
		tool.add_rod(foot + lift, foot + over, Vector2.ONE * 0.06, STEEL, 6)
	tool.add_rod(from + over, to + over, Vector2.ONE * 0.045, STEEL, 5)
	_show(tool, func(sheet: SurfaceTool) -> void: WireFence.add_panel(sheet, from, to, over))


func _add_leaf(from: Vector3, to: Vector3) -> void:
	var tool := SolidTool.new()
	var low := Vector3.UP * 0.12
	var high := Vector3.UP * (HEIGHT - 0.1)
	for height: Vector3 in [low, (low + high) / 2.0, high]:
		tool.add_rod(from + height, to + height, Vector2.ONE * 0.06, LIGHT_STEEL, 6)
	for index in 4:
		var foot := from.lerp(to, index / 3.0)
		tool.add_rod(foot + low, foot + high, Vector2.ONE * 0.06, LIGHT_STEEL, 6)
	for foot: Vector3 in [from.lerp(to, 0.12), from.lerp(to, 0.88)]:
		var across := from.direction_to(to).cross(Vector3.UP) * 0.03
		var axle := foot + Vector3.UP * 0.07
		tool.add_rod(axle - across, axle + across, Vector2.ONE * 0.14, STEEL, 10)
	_show(tool, func(sheet: SurfaceTool) -> void: WireFence.add_panel(sheet, from, to, high))


## The bars in [param tool] and the sheet of wire that [param add_sheet] builds, in one picture.
func _show(tool: SolidTool, add_sheet: Callable) -> void:
	var sheet := SurfaceTool.new()
	sheet.begin(Mesh.PRIMITIVE_TRIANGLES)
	add_sheet.call(sheet)
	sheet.set_material(wire)
	var picture := MeshInstance3D.new()
	picture.mesh = sheet.commit(tool.commit(BusLook.paint()))
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(picture)
