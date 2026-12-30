class_name SiteThings
extends StaticBody3D
## The things in the yard of the Central de Dados (W118-A), each one a scene that uses this script
## with its own [member thing]: only for the looks, but they stop people and shots. Their paint
## rusts like the one of the bus. The origin is on the ground; the front is +Z.

enum Thing { COOLER, GENERATOR, BOOTH, GATE_ARM, CAMERA }

# The alpha of a color is how much the part rusts.
const PALE := Color(0.74, 0.77, 0.78, 0.55)
const STEEL := Color(0.5, 0.52, 0.55, 0.6)
const DARK := Color(0.09, 0.1, 0.11, 0.0)
const YELLOW := Color(0.76, 0.66, 0.24, 0.4)
const WHITE := Color(0.85, 0.86, 0.85, 0.5)
const BLUE := Color(0.08, 0.2, 0.42, 0.4)
const RED := Color(0.72, 0.1, 0.08, 0.3)
const FOAM := Color(0.16, 0.17, 0.18, 0.0)  # around the cold pipes
# What shines by itself.
const WARM := Color(0.86, 0.68, 0.4)
const GREEN := Color(0.3, 1.0, 0.5)
const LED := Color(1.0, 0.12, 0.08)

const PIPE_HEIGHT := 2.85  # m: people walk under the pipes

@export var thing := Thing.COOLER
## Of a cooler: m of pipe from its back to the wall it cools.
@export var pipe := 0.0
@export var lit: Material


func _ready() -> void:
	var tool := SolidTool.new()
	var glow := SolidTool.new()
	match thing:
		Thing.COOLER:
			_add_cooler(tool)
			if pipe > 0.0:
				_add_pipes(tool)
			glow.add_box(Vector3(1.18, 1.75, 1.0), Vector3(0.07, 0.04, 0.02), GREEN)
		Thing.GENERATOR:
			_add_generator(tool, glow)
		Thing.BOOTH:
			_add_booth(tool, glow)
		Thing.GATE_ARM:
			_add_gate_arm(tool)
			glow.add_box(Vector3(0, 1.0, 0.17), Vector3(0.06, 0.06, 0.02), GREEN)
		Thing.CAMERA:
			_add_camera(tool, glow)
	var picture := MeshInstance3D.new()
	picture.mesh = glow.commit(lit, tool.commit(BusLook.paint()))
	if thing in [Thing.GATE_ARM, Thing.CAMERA]:  # too thin for a shadow that is worth it
		picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(picture)


## A big one, with two fans on top and fins all around.
func _add_cooler(tool: SolidTool) -> void:
	for side: float in [-1.0, 1.0]:
		tool.add_box(Vector3(0, 0.07, side * 0.75), Vector3(3.0, 0.14, 0.2), DARK)
	tool.add_box(Vector3(0, 1.1, 0), Vector3(2.8, 1.92, 1.84), DARK)
	for x: float in [-1.45, 0.75, 1.45]:
		for z: float in [-0.95, 0.95]:
			tool.add_box(Vector3(x, 1.12, z), Vector3(0.1, 1.96, 0.1), PALE)
	for side: float in [-1.0, 1.0]:
		tool.add_box(Vector3(0, 0.2, side * 0.95), Vector3(3.0, 0.14, 0.08), PALE)
		tool.add_box(Vector3(1.1, 1.15, side * 0.95), Vector3(0.62, 1.8, 0.06), PALE)
		for index in 15:
			var row := Vector3(-0.35, 0.36 + index * 0.115, side * 0.95)
			var tilt := Basis(Vector3.RIGHT, side * 0.5)
			tool.add_box(row, Vector3(2.12, 0.02, 0.09), STEEL, tilt)
		tool.add_box(Vector3(side * 1.45, 1.12, 0), Vector3(0.05, 1.9, 1.8), PALE)
	tool.add_box(Vector3(0, 2.12, 0), Vector3(3.04, 0.1, 2.04), PALE)
	for x: float in [-0.74, 0.74]:
		var foot := Vector3(x, 2.17, 0)
		tool.add_rod(foot, foot + Vector3.UP * 0.14, Vector2(1.36, 1.28), STEEL, 18)
		tool.add_rod(foot, foot + Vector3.UP * 0.145, Vector2(1.16, 1.16), DARK, 18)
		for blade in 4:
			var turn := Basis(Vector3.UP, blade * PI / 2.0 + x) * Basis(Vector3.RIGHT, 0.12)
			var middle := foot + Vector3.UP * 0.16 + turn * Vector3(0.3, 0, 0)
			tool.add_box(middle, Vector3(0.48, 0.01, 0.18), PALE, turn)
		tool.add_rod(
			foot + Vector3.UP * 0.14, foot + Vector3.UP * 0.2, Vector2.ONE * 0.18, STEEL, 10
		)
	tool.add_box(Vector3(1.1, 1.5, 0.99), Vector3(0.4, 0.3, 0.02), DARK)
	tool.add_box(Vector3(0.9, 0.95, 1.0), Vector3(0.03, 0.2, 0.04), DARK)


## Two pipes with foam around, that go up behind it and over the way to the wall.
func _add_pipes(tool: SolidTool) -> void:
	for index in 2:
		var x := 0.95 + index * 0.24
		var high := PIPE_HEIGHT + index * 0.02
		var corners: Array[Vector3] = [
			Vector3(x, 0.8, -0.95),
			Vector3(x, 0.8, -1.25),
			Vector3(x, high, -1.25),
			Vector3(x, high, -0.95 - pipe),
		]
		for corner in 3:
			tool.add_rod(corners[corner], corners[corner + 1], Vector2.ONE * 0.15, FOAM, 8)
		for corner: Vector3 in [corners[1], corners[2]]:
			tool.add_ball(corner, Vector3.ONE * 0.16, FOAM, 8)
	var wall := Vector3(1.07, PIPE_HEIGHT, -0.97 - pipe)
	tool.add_box(wall, Vector3(0.6, 0.36, 0.08), STEEL)


## In a yellow box, with doors, vents and a chimney.
func _add_generator(tool: SolidTool, glow: SolidTool) -> void:
	tool.add_box(Vector3(0, 0.16, 0), Vector3(3.1, 0.32, 1.9), DARK)
	tool.add_box(Vector3(0, 1.3, 0), Vector3(3.0, 1.96, 1.9), YELLOW)
	tool.add_box(Vector3(0, 2.32, 0), Vector3(3.1, 0.12, 2.0), YELLOW.darkened(0.15))
	for side: float in [-1.0, 1.0]:
		var wall := side * 0.955
		for x: float in [-1.0, 0.0, 1.0]:  # the gaps of the doors
			tool.add_box(Vector3(x, 1.25, wall), Vector3(0.02, 1.7, 0.015), DARK)
		for x: float in [-0.85, 0.15]:
			tool.add_box(Vector3(x, 1.15, wall), Vector3(0.05, 0.22, 0.05), STEEL)
		for index in 8:
			var row := Vector3(-0.5, 0.6 + index * 0.08, wall)
			tool.add_box(row, Vector3(0.7, 0.035, 0.02), DARK)
		for index in 12:  # the end where the air comes in
			var row := Vector3(side * 1.505, 0.6 + index * 0.12, 0)
			tool.add_box(row, Vector3(0.02, 0.05, 1.5), DARK)
	tool.add_box(Vector3(0.5, 1.75, 0.965), Vector3(0.72, 0.42, 0.015), WHITE)
	tool.add_box(Vector3(1.24, 1.45, 0.965), Vector3(0.38, 0.5, 0.03), DARK)
	glow.add_box(Vector3(1.24, 1.56, 0.985), Vector3(0.24, 0.12, 0.01), Color(0.16, 0.5, 0.42))
	for index in 3:
		var color: Color = [GREEN, WARM, LED][index]
		var at := Vector3(1.14 + index * 0.1, 1.36, 0.985)
		glow.add_box(at, Vector3(0.04, 0.04, 0.01), color)
	tool.add_rod(Vector3(-0.9, 2.3, 0.3), Vector3(-0.9, 3.0, 0.3), Vector2.ONE * 0.2, STEEL, 12)
	tool.add_rod(Vector3(-0.9, 3.0, 0.3), Vector3(-0.72, 3.2, 0.3), Vector2.ONE * 0.2, STEEL, 12)
	tool.add_rod(Vector3(0.3, 2.38, 0), Vector3(1.2, 2.38, 0), Vector2.ONE * 0.36, STEEL, 12)


## The place of the guard, with the light on and nobody there.
func _add_booth(tool: SolidTool, glow: SolidTool) -> void:
	tool.add_box(Vector3(0, 0.06, 0), Vector3(2.4, 0.12, 2.4), STEEL)
	tool.add_box(Vector3(0, 0.56, 0), Vector3(2.2, 0.9, 2.2), WHITE)
	tool.add_box(Vector3(0, 0.86, 0), Vector3(2.23, 0.16, 2.23), BLUE)
	tool.add_box(Vector3(0, 2.22, 0), Vector3(2.2, 0.36, 2.2), WHITE)
	glow.add_box(Vector3(0, 1.53, 0), Vector3(2.08, 1.04, 2.08), WARM)
	for side: float in [-1.0, 1.0]:
		for other: float in [-1.0, 1.0]:
			tool.add_box(Vector3(side * 1.04, 1.53, other * 1.04), Vector3(0.12, 1.04, 0.12), WHITE)
		for angle: float in [0.0, PI / 2.0]:
			var turn := Basis(Vector3.UP, angle)
			var wall := turn * Vector3(0, 1.53, side * 1.045)
			tool.add_box(wall, Vector3(0.06, 1.04, 0.04), DARK, turn)
			for index in 5:  # blinds, half down
				var row := wall + Vector3.UP * (0.48 - index * 0.09)
				tool.add_box(row, Vector3(1.96, 0.035, 0.02), PALE.darkened(0.3), turn)
		# The back of a monitor, and a chair with nobody in it.
		tool.add_box(Vector3(0.45, 1.22, side * 1.043), Vector3(0.5, 0.32, 0.01), DARK)
		tool.add_box(Vector3(0.45, 1.04, side * 1.043), Vector3(0.1, 0.1, 0.01), DARK)
		tool.add_box(Vector3(-0.42, 1.2, side * 1.043), Vector3(0.42, 0.46, 0.01), DARK)
	# The door, on the side of the building.
	tool.add_box(Vector3(1.09, 1.08, 0.4), Vector3(0.06, 1.94, 0.86), BLUE)
	tool.add_box(Vector3(1.13, 1.05, 0.08), Vector3(0.05, 0.05, 0.14), STEEL)
	glow.add_box(Vector3(1.1, 1.55, 0.4), Vector3(0.06, 0.5, 0.5), WARM)
	tool.add_box(Vector3(0, 2.46, 0), Vector3(2.9, 0.14, 2.9), BLUE)
	tool.add_box(Vector3(0, 2.55, 0), Vector3(2.7, 0.06, 2.7), STEEL)
	tool.add_box(Vector3(0.5, 2.76, -0.5), Vector3(0.8, 0.36, 0.5), PALE)
	glow.add_box(Vector3(0, 2.375, 1.3), Vector3(1.4, 0.03, 0.1), Color(0.85, 0.9, 0.95))


## The arm of the car gate, up.
func _add_gate_arm(tool: SolidTool) -> void:
	tool.add_box(Vector3(0, 0.05, 0), Vector3(0.44, 0.1, 0.42), DARK)
	tool.add_box(Vector3(0, 0.6, 0), Vector3(0.34, 1.05, 0.32), YELLOW)
	tool.add_box(Vector3(0, 1.15, 0), Vector3(0.38, 0.06, 0.36), DARK)
	var turn := Basis(Vector3.BACK, 1.3)
	for index in 8:
		var color := RED if index % 2 == 0 else WHITE
		var middle := Vector3(0, 0.95, 0.2) + turn * Vector3(0.2 + index * 0.4, 0, 0)
		tool.add_box(middle, Vector3(0.4, 0.12, 0.05), color, turn)
	tool.add_box(Vector3(0, 0.95, 0.2) - turn.x * 0.25, Vector3(0.4, 0.26, 0.1), DARK, turn)


## Two cameras on a pole, one to each side of its front.
func _add_camera(tool: SolidTool, glow: SolidTool) -> void:
	tool.add_box(Vector3(0, 0.03, 0), Vector3(0.34, 0.06, 0.34), STEEL)
	tool.add_rod(Vector3.ZERO, Vector3.UP * 4.2, Vector2(0.14, 0.1), STEEL, 8)
	tool.add_box(Vector3(0, 1.5, 0.1), Vector3(0.26, 0.36, 0.14), PALE)
	for side: float in [-1.0, 1.0]:
		var turn := Basis(Vector3.UP, side * 0.75) * Basis(Vector3.RIGHT, 0.32)
		var middle := Vector3(0, 4.05, 0) + turn * Vector3(0, 0, 0.4)
		tool.add_rod(Vector3(0, 4.1, 0), middle, Vector2.ONE * 0.05, STEEL, 6)
		tool.add_box(middle, Vector3(0.16, 0.15, 0.4), WHITE, turn)
		tool.add_box(middle + turn * Vector3(0, 0.09, 0.05), Vector3(0.2, 0.02, 0.5), WHITE, turn)
		var front := middle + turn * Vector3(0, 0, 0.2)
		tool.add_rod(front, front + turn.z * 0.02, Vector2.ONE * 0.12, DARK, 10)
		glow.add_box(front + turn * Vector3(0.06, -0.05, 0.01), Vector3.ONE * 0.025, LED, turn)
