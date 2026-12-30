class_name PriceTotem
extends StaticBody3D
## The tall sign of the gas station (W115-A), lit from inside, with the name and the prices on both
## sides: they are Label3D nodes of the scene. The origin is on the ground, in the middle.

const SIZE := Vector3(2.5, 7.0, 0.44)  # m
const FACE := 0.02  # m the lit panels stick out
const RED := Color(0.78, 0.1, 0.09)
const YELLOW := Color(0.95, 0.68, 0.12)
const WHITE := Color(0.82, 0.81, 0.76)
const BLACK := Color(0.03, 0.03, 0.04)
const METAL := Color(0.3, 0.3, 0.33, 0.35)
## The lit panels: m from the ground to the bottom and to the top of each one.
const NAME := Vector2(5.0, 6.85)
const STRIPE := Vector2(4.78, 4.94)
const PRICES := Vector2(1.75, 4.72)
const SHOP := Vector2(0.95, 1.69)
const ROWS := 3  # fuels
const STAR := Vector3(0.0, 6.42, 0.0)
const STAR_SIZE := 0.33  # m from its middle to a point

@export var lit: Material


func _ready() -> void:
	var body := SolidTool.new()
	body.add_box(Vector3.UP * SIZE.y / 2.0, SIZE, METAL)
	body.add_box(Vector3.UP * 0.2, Vector3(3.0, 0.4, 0.9), Color(0.5, 0.49, 0.46, 0.1))
	var signs := SolidTool.new()
	_add_panel(signs, NAME, RED)
	_add_panel(signs, STRIPE, YELLOW)
	_add_panel(signs, PRICES, WHITE)
	_add_panel(signs, SHOP, RED)
	var row := (PRICES.y - PRICES.x) / ROWS
	for index in ROWS:
		var middle := Vector3(0.55, PRICES.x + (index + 0.5) * row, 0)
		for side: float in [-1.0, 1.0]:
			# The digits are on the right of whoever reads each side.
			var place := middle * Vector3(side, 1, 1)
			place.z = side * (SIZE.z / 2.0 + FACE)
			signs.add_box(place, Vector3(1.1, row - 0.16, FACE), BLACK)
	for side: float in [-1.0, 1.0]:
		_add_star(signs, STAR + Vector3(0, 0, side * (SIZE.z / 2.0 + FACE + 0.01)), side)
	_show(body.commit(BusLook.paint()))
	_show(signs.commit(lit))


func _add_panel(tool: SolidTool, rows: Vector2, color: Color) -> void:
	var size := Vector3(SIZE.x - 0.14, rows.y - rows.x, SIZE.z + 2.0 * FACE)
	tool.add_box(Vector3.UP * (rows.x + rows.y) / 2.0, size, color)


static func _add_star(tool: SolidTool, middle: Vector3, side: float) -> void:
	var points: Array[Vector3] = []
	for index in 10:
		var reach := STAR_SIZE if index % 2 == 0 else STAR_SIZE * 0.42
		var turn := index * TAU / 10.0
		points.append(middle + Vector3(sin(turn), cos(turn), 0) * reach)
	for index in 10:
		var next := points[(index + 1) % 10]
		var inside := middle + Vector3.FORWARD * side
		tool.add_face([middle, points[index], next], inside, Color(1, 0.95, 0.85))


func _show(mesh: ArrayMesh) -> void:
	var picture := MeshInstance3D.new()
	picture.mesh = mesh
	add_child(picture)
