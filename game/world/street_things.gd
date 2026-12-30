class_name StreetThings
extends StaticBody3D
## The things on a street of the city (W119-A), each one a scene that uses this script with its own
## [member thing]: only for the looks, but the ones with a shape stop people and shots. Their paint
## rusts like the one of the bus. The origin is on the ground; the front is +Z.

enum Thing { BIN, PHONE, NEWS_STAND, TRESTLE, CONES, SOFA, RUBBLE, GOAL, TABLE, POPCORN }

# The alpha of a color is how much the part rusts.
const DARK := Color(0.09, 0.1, 0.11, 0.0)
const STEEL := Color(0.52, 0.54, 0.56, 0.6)
const GREEN := Color(0.12, 0.36, 0.22, 0.6)
const ORANGE := Color(0.86, 0.33, 0.06, 0.1)
const WHITE := Color(0.84, 0.84, 0.8, 0.25)
const RED := Color(0.7, 0.1, 0.07, 0.3)
const YELLOW := Color(0.86, 0.66, 0.12, 0.3)
const BLUE := Color(0.13, 0.27, 0.5, 0.5)
const WOOD := Color(0.42, 0.3, 0.19, 0.0)
const CLOTH := Color(0.4, 0.22, 0.17, 0.35)
const BRICK := Color(0.5, 0.26, 0.17, 0.0)
const CEMENT := Color(0.45, 0.44, 0.41, 0.0)
const PAPER := Color(0.72, 0.7, 0.62, 0.0)
const BAG := Color(0.07, 0.07, 0.09, 0.0)
const INK := Color(0.05, 0.05, 0.06)

const COVERS: Array[Color] = [
	Color(0.6, 0.2, 0.16, 0.0),
	Color(0.2, 0.38, 0.52, 0.0),
	Color(0.7, 0.58, 0.24, 0.0),
	Color(0.3, 0.46, 0.3, 0.0),
	Color(0.66, 0.64, 0.6, 0.0),
]
## The last papers that arrived.
const HEADLINES: Array[String] = ["TOQUE DE\nRECOLHER", "HOSPITAIS\nLOTADOS", "ELES NÃO\nPARAM"]

@export var thing := Thing.BIN


func _ready() -> void:
	var tool := SolidTool.new()
	match thing:
		Thing.BIN:
			_add_bin(tool)
		Thing.PHONE:
			_add_phone(tool)
		Thing.NEWS_STAND:
			_add_news_stand(tool)
		Thing.TRESTLE:
			_add_trestle(tool)
		Thing.CONES:
			_add_cones(tool)
		Thing.SOFA:
			_add_sofa(tool)
		Thing.RUBBLE:
			_add_rubble(tool)
		Thing.GOAL:
			_add_goal(tool)
		Thing.TABLE:
			_add_table(tool)
		Thing.POPCORN:
			_add_popcorn_cart(tool)
	var picture := MeshInstance3D.new()
	picture.mesh = tool.commit(BusLook.paint())
	if thing in [Thing.CONES, Thing.GOAL, Thing.RUBBLE]:  # too small for a shadow that is worth it
		picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(picture)


func _add_text(text: String, at: Vector3, size: float, color := INK) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 64
	label.pixel_size = size / 64.0
	label.line_spacing = -14.0
	label.outline_size = 0
	label.modulate = color
	label.shaded = true
	label.double_sided = false
	label.position = at
	label.visibility_range_end = 40.0
	add_child(label)


## Two of them on a post, full, with a bag left beside.
func _add_bin(tool: SolidTool) -> void:
	tool.add_rod(Vector3.ZERO, Vector3.UP * 1.15, Vector2.ONE * 0.08, STEEL, 8)
	for side: float in [-1.0, 1.0]:
		var foot := Vector3(side * 0.27, 0.42, 0.02)
		tool.add_rod(foot, foot + Vector3.UP * 0.6, Vector2(0.32, 0.42), GREEN, 12)
		tool.add_rod(
			foot + Vector3.UP * 0.58, foot + Vector3.UP * 0.63, Vector2.ONE * 0.45, DARK, 12
		)
		var paper := foot + Vector3(side * 0.05, 0.68, 0.03)
		tool.add_ball(paper, Vector3(0.3, 0.2, 0.28), PAPER.darkened(0.2 + side * 0.15), 6)
	tool.add_ball(Vector3(0.42, 0.2, 0.18), Vector3(0.5, 0.46, 0.46), BAG, 8)
	tool.add_rod(Vector3(0.42, 0.4, 0.18), Vector3(0.45, 0.54, 0.16), Vector2(0.1, 0.16), BAG, 6)


## A public phone under its round hood, off the hook.
func _add_phone(tool: SolidTool) -> void:
	tool.add_box(Vector3.UP * 0.03, Vector3(0.36, 0.06, 0.36), STEEL)
	tool.add_rod(Vector3.ZERO, Vector3(0, 1.55, 0), Vector2.ONE * 0.1, STEEL, 8)
	_add_hood(tool, Vector3(0, 1.62, 0.22))
	tool.add_box(Vector3(0, 1.38, 0.14), Vector3(0.24, 0.38, 0.16), BLUE)
	tool.add_box(Vector3(-0.02, 1.47, 0.225), Vector3(0.14, 0.05, 0.01), DARK)
	for index in 9:
		var key := Vector3(-0.05 + (index % 3) * 0.045, 1.38 - floorf(index / 3.0) * 0.04, 0.225)
		tool.add_box(key, Vector3(0.03, 0.026, 0.012), STEEL)
	tool.add_box(Vector3(0.1, 1.42, 0.23), Vector3(0.03, 0.2, 0.03), DARK)
	# The receiver hangs from its wire.
	tool.add_rod(Vector3(0.05, 1.2, 0.2), Vector3(0.09, 0.74, 0.25), Vector2.ONE * 0.015, STEEL, 4)
	var hung := Basis(Vector3.BACK, 0.25)
	tool.add_box(Vector3(0.1, 0.64, 0.25), Vector3(0.045, 0.2, 0.05), DARK, hung)
	for end: float in [-0.09, 0.09]:
		var middle := Vector3(0.1, 0.64, 0.25) + hung * Vector3(-0.025, end, 0)
		tool.add_box(middle, Vector3(0.07, 0.05, 0.06), DARK, hung)


## Half of a big egg, open to the front and below.
func _add_hood(tool: SolidTool, middle: Vector3) -> void:
	const RINGS := 6
	const SIDES := 12
	const HALF := Vector3(0.46, 0.6, 0.5)
	for shell: Array in [[1.0, YELLOW, false], [0.93, YELLOW.darkened(0.35), true]]:
		for ring in RINGS:
			for side in SIDES:
				var corners: Array[Vector3] = []
				for corner: Vector2i in [
					Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)
				]:
					var up := lerpf(-0.7, PI / 2.0, (ring + corner.y) / float(RINGS))
					var turn := PI + (side + corner.x) * PI / SIDES
					# It goes round the back, and a little to the front on the sides.
					var out := Vector3(
						cos(up) * cos(turn), sin(up), cos(up) * sin(turn) * 1.0 + 0.25
					)
					corners.append(middle + out * HALF * shell[0])
				if ring == RINGS - 1:
					corners.pop_back()  # the tip has three corners
				var center := (corners[0] + corners[1] + corners[2]) / 3.0
				var inside := 2.0 * center - middle if shell[2] else middle
				tool.add_face(corners, inside, shell[1])


## Closed, with the last papers on its wall. 2.6 m wide and 1.3 m deep.
func _add_news_stand(tool: SolidTool) -> void:
	tool.add_box(Vector3(0, 0.05, 0), Vector3(2.6, 0.1, 1.3), STEEL)
	tool.add_box(Vector3(0, 1.2, 0), Vector3(2.5, 2.2, 1.2), GREEN)
	tool.add_box(Vector3(0, 2.4, 0.1), Vector3(2.8, 0.1, 1.6), GREEN.darkened(0.3))
	tool.add_box(Vector3(0, 2.62, 0.6), Vector3(2.5, 0.4, 0.08), YELLOW)
	_add_text("REVISTAS E JORNAIS", Vector3(0, 2.62, 0.65), 0.21)
	for index in 15:  # the door that rolls down
		var row := Vector3(-0.35, 0.22 + index * 0.13, 0.61)
		var tilt := Basis(Vector3.RIGHT, 0.35)
		tool.add_box(row, Vector3(1.6, 0.125, 0.03), STEEL, tilt)
	for x: float in [-1.18, 0.48]:
		tool.add_box(Vector3(x, 1.15, 0.63), Vector3(0.07, 2.1, 0.08), DARK)
	tool.add_box(Vector3(-0.35, 2.14, 0.64), Vector3(1.7, 0.14, 0.14), DARK)
	# The magazines behind the glass, and what the papers say.
	for index in 12:
		var spot := Vector3(0.62 + (index % 3) * 0.2, 0.42 + floorf(index / 3.0) * 0.27, 0.61)
		tool.add_box(spot, Vector3(0.17, 0.23, 0.02), COVERS[(index * 7) % 5])
	for index in HEADLINES.size():
		var spot := Vector3(-0.9 + index * 0.55, 1.2 + (index % 2) * 0.12, 0.655)
		var lean := Basis(Vector3.BACK, (index - 1) * 0.06)
		tool.add_box(spot, Vector3(0.46, 0.6, 0.01), PAPER, lean)
		tool.add_box(spot + Vector3(0, -0.17, 0.004), Vector3(0.36, 0.16, 0.01), CEMENT, lean)
		_add_text(HEADLINES[index], spot + Vector3(0, 0.1, 0.012), 0.08)
	for side: float in [-1.0, 1.0]:
		tool.add_box(Vector3(side * 1.26, 1.3, 0), Vector3(0.02, 1.5, 0.9), GREEN.darkened(0.25))
	for index in 4:  # the papers that nobody took in
		var turn := Basis(Vector3.UP, index * 0.2)
		tool.add_box(Vector3(0.9, 0.14 + index * 0.05, 0.8), Vector3(0.4, 0.05, 0.3), PAPER, turn)


## A board of the police on two feet, to close a street. 2 m wide.
func _add_trestle(tool: SolidTool) -> void:
	for side: float in [-0.85, 0.85]:
		for lean: float in [-1.0, 1.0]:
			tool.add_rod(
				Vector3(side, 0, lean * 0.3), Vector3(side, 1.05, 0), Vector2.ONE * 0.06, STEEL, 6
			)
		tool.add_box(Vector3(side, 0.3, 0), Vector3(0.04, 0.05, 0.4), STEEL)
	for row: float in [0.95, 0.5]:
		for index in 8:
			var x := -0.875 + index * 0.25
			var color := RED if index % 2 == 0 else WHITE
			tool.add_box(Vector3(x, row, 0.03), Vector3(0.25, 0.26, 0.05), color)
	tool.add_box(Vector3(0, 0.95, 0.06), Vector3(1.0, 0.24, 0.02), WHITE)
	_add_text("POLÍCIA", Vector3(0, 0.95, 0.075), 0.22)
	tool.add_rod(Vector3(0.85, 1.05, 0), Vector3(0.85, 1.2, 0), Vector2.ONE * 0.13, ORANGE, 8)


## Three of them, one lying down.
func _add_cones(tool: SolidTool) -> void:
	_add_cone(tool, Transform3D(Basis.IDENTITY, Vector3(-0.8, 0, 0)))
	_add_cone(tool, Transform3D(Basis.IDENTITY, Vector3(0.7, 0, -0.35)))
	var lying := Basis(Vector3.UP, 0.7) * Basis(Vector3.RIGHT, PI / 2.0 - 0.28)
	_add_cone(tool, Transform3D(lying, Vector3(0.1, 0.16, 0.5)))


static func _add_cone(tool: SolidTool, place: Transform3D) -> void:
	tool.add_box(place * (Vector3.UP * 0.02), Vector3(0.36, 0.04, 0.36), DARK, place.basis)
	for part: Array in [
		[0.04, 0.24, 0.27, ORANGE], [0.24, 0.38, 0.2, WHITE], [0.38, 0.68, 0.15, ORANGE]
	]:
		var top: float = lerpf(0.28, 0.05, part[1] / 0.68)
		var low: float = lerpf(0.28, 0.05, part[0] / 0.68)
		tool.add_rod(
			place * (Vector3.UP * part[0]),
			place * (Vector3.UP * part[1]),
			Vector2(low, top),
			part[3],
			10
		)


## An old one, that somebody left in the lot. 1.9 m wide.
func _add_sofa(tool: SolidTool) -> void:
	tool.add_box(Vector3(0, 0.24, 0), Vector3(1.9, 0.26, 0.8), CLOTH.darkened(0.2))
	var back := Basis(Vector3.RIGHT, -0.18)
	tool.add_box(Vector3(0, 0.62, -0.34), Vector3(1.9, 0.62, 0.2), CLOTH, back)
	for side: float in [-1.0, 1.0]:
		tool.add_box(Vector3(side * 0.88, 0.44, 0), Vector3(0.2, 0.5, 0.82), CLOTH)
		var soft := Basis(Vector3.BACK, side * 0.05) * Basis(Vector3.UP, side * 0.06)
		tool.add_box(
			Vector3(side * 0.39, 0.43, 0.06), Vector3(0.74, 0.16, 0.64), CLOTH.lightened(0.08), soft
		)
	tool.add_ball(Vector3(0.45, 0.5, 0.12), Vector3(0.3, 0.08, 0.26), PAPER.darkened(0.3), 7)


## What is left of a house: bricks, pieces of wall and boards.
func _add_rubble(tool: SolidTool) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 120
	tool.add_ball(Vector3(0, 0.02, 0), Vector3(2.6, 0.7, 1.9), CEMENT.darkened(0.3), 9)
	for index in 46:
		var away := Vector2.RIGHT.rotated(random.randf() * TAU) * sqrt(random.randf()) * 1.35
		var height := maxf(0.0, 0.32 - away.length() * 0.24) + random.randf() * 0.05
		var turn := Basis.from_euler(Vector3(random.randf(), random.randf() * TAU, random.randf()))
		var brick := index % 3 != 0
		var size := Vector3(0.22, 0.09, 0.12) if brick else Vector3(0.34, 0.12, 0.26)
		var color := (BRICK if brick else CEMENT).darkened(random.randf() * 0.4)
		tool.add_box(Vector3(away.x, height + 0.04, away.y * 0.75), size, color, turn)
	for index in 3:
		var turn := Basis(Vector3.UP, index * 1.3 + 0.4) * Basis(Vector3.BACK, 0.22)
		tool.add_box(Vector3(-0.2 + index * 0.3, 0.36, 0.1), Vector3(1.9, 0.04, 0.16), WOOD, turn)


## A table of a diner under its umbrella, left in the middle of a meal (W121-A). One of its three
## chairs fell. 1.8 m wide.
func _add_table(tool: SolidTool) -> void:
	tool.add_rod(Vector3.ZERO, Vector3.UP * 0.05, Vector2(0.56, 0.5), DARK, 12)
	tool.add_rod(Vector3.ZERO, Vector3.UP * 2.45, Vector2.ONE * 0.05, STEEL, 8)
	tool.add_rod(Vector3.UP * 0.72, Vector3.UP * 0.76, Vector2.ONE * 0.86, WHITE, 16)
	const PARTS := 8
	for part in PARTS:  # the cloth, with a hem that hangs
		var corners: Array[Vector3] = []
		for side: int in [part, part + 1]:
			corners.append(Vector3.RIGHT.rotated(Vector3.UP, side * TAU / PARTS) * 1.05)
		var top := Vector3.UP * 2.42
		var low := Vector3.UP * 2.08
		var color := RED if part % 2 == 0 else WHITE
		tool.add_face([top, corners[0] + low, corners[1] + low], Vector3.ZERO, color)
		tool.add_face(
			[top, corners[0] + low, corners[1] + low], Vector3.UP * 5.0, color.darkened(0.45)
		)
		var hem := Vector3.UP * (low.y - 0.14)
		tool.add_face(
			[corners[0] + low, corners[1] + low, corners[1] + hem, corners[0] + hem],
			Vector3.UP * low.y,
			color.darkened(0.1)
		)
	for turn: float in [0.4, 2.6]:
		var seat := Basis(Vector3.UP, turn)
		_add_chair(tool, Transform3D(seat, seat * Vector3(0, 0, 0.62)))
	var fallen := Basis(Vector3.UP, 4.4) * Basis(Vector3.RIGHT, PI / 2.0)
	_add_chair(tool, Transform3D(fallen, Vector3(-0.35, 0.2, -0.5)))
	tool.add_rod(Vector3(0.2, 0.76, 0.1), Vector3(0.2, 0.78, 0.1), Vector2.ONE * 0.24, PAPER, 12)
	tool.add_ball(Vector3(0.2, 0.8, 0.1), Vector3(0.12, 0.07, 0.11), WOOD, 7)
	tool.add_rod(Vector3(-0.2, 0.76, 0.16), Vector3(-0.2, 0.88, 0.16), Vector2(0.06, 0.08), RED, 8)
	tool.add_rod(Vector3(-0.1, 0.79, -0.2), Vector3(0.08, 0.79, -0.26), Vector2.ONE * 0.06, RED, 8)


## A folding one, with the table at its -Z.
static func _add_chair(tool: SolidTool, place: Transform3D) -> void:
	for side: float in [-0.19, 0.19]:
		for foot: float in [-0.17, 0.17]:
			var top := place * Vector3(side, 0.44, -foot)
			tool.add_rod(
				place * Vector3(side, 0.015, foot), top, Vector2.ONE * 0.026, STEEL, 5, false
			)
		tool.add_rod(
			place * Vector3(side, 0.44, 0.17),
			place * Vector3(side, 0.84, 0.23),
			Vector2.ONE * 0.026,
			STEEL,
			5
		)
	tool.add_box(place * Vector3(0, 0.45, 0), Vector3(0.4, 0.03, 0.38), YELLOW, place.basis)
	tool.add_box(place * Vector3(0, 0.74, 0.22), Vector3(0.4, 0.2, 0.025), YELLOW, place.basis)


## The cart of the popcorn seller, with its glass box still half full (W121-A). 1.3 m wide.
func _add_popcorn_cart(tool: SolidTool) -> void:
	tool.add_box(Vector3(0, 0.68, 0), Vector3(1.2, 0.5, 0.66), RED)
	tool.add_box(Vector3(0, 0.95, 0), Vector3(1.3, 0.05, 0.76), WHITE)
	_add_text("PIPOCA", Vector3(0, 0.68, 0.336), 0.32, Color(0.95, 0.85, 0.55))
	for side: float in [-1.0, 1.0]:
		var hub := Vector3(side * 0.64, 0.32, 0.05)
		var out := Vector3.RIGHT * 0.025
		tool.add_rod(hub - out, hub + out, Vector2.ONE * 0.64, DARK, 14)
		tool.add_rod(hub - out * 1.4, hub + out * 1.4, Vector2.ONE * 0.5, WOOD, 14)
		tool.add_rod(hub - out * 2.0, hub + out * 2.0, Vector2.ONE * 0.1, STEEL, 8)
		var hold := Vector3(side * 0.5, 0.82, -0.33)
		tool.add_rod(hold, hold + Vector3(0, 0.08, -0.42), Vector2.ONE * 0.045, WOOD, 6)
		for depth: float in [-0.3, 0.3]:  # the posts of the glass box
			var post := Vector3(side * 0.52, 0.97, depth)
			tool.add_box(post + Vector3.UP * 0.45, Vector3(0.04, 0.9, 0.04), WHITE)
	tool.add_rod(Vector3(0, 0.0, -0.24), Vector3(0, 0.45, -0.24), Vector2.ONE * 0.06, STEEL, 6)
	var random := RandomNumberGenerator.new()
	random.seed = 21
	tool.add_box(Vector3(0.12, 1.03, 0), Vector3(0.76, 0.12, 0.54), PAPER.darkened(0.15))
	for index in 46:
		var x := random.randf_range(-0.42, 0.48)
		var heap := maxf(0.0, 0.22 - absf(x - 0.15) * 0.4)
		var at := Vector3(x, 1.08 + heap * random.randf(), random.randf_range(-0.26, 0.26))
		tool.add_ball(at, Vector3.ONE * random.randf_range(0.06, 0.1), PAPER, 5)
	tool.add_rod(Vector3(-0.3, 1.4, 0), Vector3(-0.3, 1.58, 0), Vector2(0.2, 0.26), STEEL, 10)
	tool.add_rod(Vector3(-0.3, 1.58, 0), Vector3(-0.3, 1.88, 0), Vector2.ONE * 0.02, STEEL, 4)
	for index in 6:  # the roof, in stripes
		var x := -0.6 + index * 0.24
		var color := RED if index % 2 == 0 else WHITE
		for side: float in [-1.0, 1.0]:
			var lean := Basis(Vector3.RIGHT, side * 0.42)
			tool.add_box(Vector3(x, 1.97, side * 0.22), Vector3(0.24, 0.03, 0.52), color, lean)
	for index in 4:  # the paper bags
		var bag := Vector3(0.12 + index * 0.13, 1.04, 0.33)
		tool.add_box(bag, Vector3(0.1, 0.15, 0.05), WHITE if index % 2 == 0 else RED)


## The goal of the kids of the street, made of sticks. 3 m wide.
func _add_goal(tool: SolidTool) -> void:
	for side: float in [-1.5, 1.5]:
		var top := Vector3(side * 0.98, 2.0, 0)
		tool.add_rod(Vector3(side, -0.1, 0), top, Vector2(0.1, 0.08), WOOD.lightened(0.15), 6)
	tool.add_rod(Vector3(-1.62, 1.97, 0), Vector3(1.6, 2.03, 0), Vector2.ONE * 0.08, WOOD, 6)
