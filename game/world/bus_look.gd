class_name BusLook
extends RefCounted
## Builds how the bus looks: an old one, rusty, with a round front, a windshield in two parts, bars
## on the windows, a rack on the roof and big tires. It is all one mesh with one material (see
## bus_paint.gdshader), and the wheels are apart, to turn. Only the looks: what the players and the
## shots hit are the boxes of [Bus].
##
## The space is the one of the bus: the front is -Z, the doors are on the right, +X, and the ground
## is at 0. The walls follow a line around the bus, cut where a window or a door begins and ends.

enum Wall { SOLID, WINDOW, DOOR, WINDSHIELD }

# The alpha of a color is how much the part rusts.
const PAINT := Color(0.93, 0.8, 0.36, 1.0)
const INSIDE := Color(0.68, 0.66, 0.55, 0.7)
const ROOF := Color(0.93, 0.84, 0.5, 0.8)
const GLASS := Color(0.12, 0.15, 0.16, 0.0)
const DARK := Color(0.1, 0.1, 0.1, 0.0)
const RUBBER := Color(0.13, 0.13, 0.13, 0.0)
const STEEL := Color(0.42, 0.42, 0.42, 1.0)
const FLOOR := Color(0.32, 0.32, 0.33, 0.8)
const SHEET := Color(0.5, 0.58, 0.58, 0.6)
const PLATE := Color(0.85, 0.85, 0.8, 0.2)

const SIDE := 1.5  # m from the middle to the sides
const BACK := 4.5  # m
const FRONT_START := -3.9  # m: from here on, the front bends
const FRONT_DEPTH := 0.95  # m
const FRONT_SHAPE := 3.2  # 2 is round, more is squarer
const FRONT_PARTS := 24
const BACK_CORNER := 0.18  # m
const THICK := 0.09  # m of the walls

const SKIRT := 0.3  # m: the bottom of the body
const SILL := 0.95  # m: the bottom of the side windows
const WINDSHIELD := 1.15  # m: the bottom of the windshield and of the back window
const LINTEL := 2.08  # m: the top of the windows
const EAVES := 2.4  # m: where the roof begins
const ROOF_RISE := 0.42  # m
const ROOF_RINGS := 5
const CEILING := 2.42  # m
const FLOOR_TOP := 0.08  # m

## Where each wall of the right side ends, going from the back to the front, and what it is.
const RIGHT := [
	[4.3, Wall.SOLID],
	[2.7, Wall.DOOR],
	[2.6, Wall.SOLID],
	[0.7, Wall.WINDOW],
	[0.6, Wall.SOLID],
	[-1.3, Wall.WINDOW],
	[-1.4, Wall.SOLID],
	[-3.0, Wall.DOOR],
	[-3.1, Wall.SOLID],
	[-3.85, Wall.WINDOW],
	[FRONT_START, Wall.SOLID],
]
## The same for the left side, from the front to the back.
const LEFT := [
	[-3.85, Wall.SOLID],
	[-2.7, Wall.WINDOW],
	[-2.6, Wall.SOLID],
	[-1.0, Wall.WINDOW],
	[-0.9, Wall.SOLID],
	[0.7, Wall.WINDOW],
	[0.8, Wall.SOLID],
	[2.4, Wall.WINDOW],
	[2.5, Wall.SOLID],
	[4.1, Wall.WINDOW],
	[BACK - BACK_CORNER, Wall.SOLID],
]
const AXLES: Array[float] = [-3.6, 1.85]  # m along the bus
const WHEEL_RADIUS := 0.5  # m
const WHEEL_IN := 1.46  # m to the side: inside the wall, for it not to show from inside the bus
const WHEEL_OUT := 1.68
const BAR := 0.011  # m: the radius of the bars of the windows
const ROD := 0.022  # m: the radius of the rods of the rack

static var _paint: ShaderMaterial = null

var _tool := SurfaceTool.new()
var _line := PackedVector2Array()  # x and z of the points around the bus, closed
var _kinds: Array[Wall] = []  # what is between each point and the next one
var _out := PackedVector2Array()  # the way out of the bus at each point


## The whole bus but the wheels.
static func body() -> ArrayMesh:
	var look := BusLook.new()
	look._tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	look._draw_line()
	look._build_walls()
	look._build_roof()
	look._build_floor()
	look._build_arches()
	look._build_front()
	look._build_bars()
	look._build_rack()
	look._build_extras()
	return look._tool.commit()


## The two wheels of an axle, around its middle.
static func axle() -> ArrayMesh:
	var look := BusLook.new()
	look._tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.0, 1.0]:
		look._build_wheel(side)
	return look._tool.commit()


## The lamps of the front and of the rack, all of them always on.
static func lamps() -> ArrayMesh:
	var look := BusLook.new()
	look._tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x: float in [-1.02, 1.02]:
		look._disc(Vector3(x, 0.74, look._front(x) - 0.05), Vector3.FORWARD, 0.12, Color.WHITE)
	for x: float in [-0.75, -0.25, 0.25, 0.75]:
		look._disc(Vector3(x, 3.05, -3.78), Vector3.FORWARD, 0.09, Color.WHITE)
	return look._tool.commit()


static func paint() -> ShaderMaterial:
	if _paint == null:
		var noise := FastNoiseLite.new()
		noise.seed = 672
		noise.frequency = 0.02
		var picture := NoiseTexture2D.new()
		picture.width = 256
		picture.height = 256
		picture.seamless = true
		picture.generate_mipmaps = true
		picture.noise = noise
		_paint = ShaderMaterial.new()
		_paint.shader = preload("res://game/world/bus_paint.gdshader")
		_paint.set_shader_parameter("noise", picture)
	return _paint


## The line around the bus: the right side, the front, the left side and the back.
func _draw_line() -> void:
	_add(Vector2(SIDE, BACK - BACK_CORNER), Wall.SOLID)
	for wall: Array in RIGHT:
		_kinds[-1] = wall[1]
		_add(Vector2(SIDE, wall[0]), Wall.SOLID)
	for part in range(1, FRONT_PARTS):
		_add(_front_point(PI * part / FRONT_PARTS), Wall.SOLID)
	_add(Vector2(-SIDE, FRONT_START), Wall.SOLID)
	for index in range(RIGHT.size(), _line.size() - 1):
		var middle := (_line[index] + _line[index + 1]) / 2.0
		if absf(middle.x) < 1.3 and absf(middle.x) > 0.06:
			_kinds[index] = Wall.WINDSHIELD
	for wall: Array in LEFT:
		_kinds[-1] = wall[1]
		_add(Vector2(-SIDE, wall[0]), Wall.SOLID)
	_add_corner(Vector2(-SIDE + BACK_CORNER, BACK - BACK_CORNER), PI)
	for part: Array in [[-1.05, Wall.SOLID], [1.05, Wall.WINDSHIELD]]:
		_kinds[-1] = part[1]
		_add(Vector2(part[0], BACK), Wall.SOLID)
	_add(Vector2(SIDE - BACK_CORNER, BACK), Wall.SOLID)
	_add_corner(Vector2(SIDE - BACK_CORNER, BACK - BACK_CORNER), PI / 2.0)
	for index in _line.size():
		var before := _line[index] - _line[index - 1]
		var after := _line[(index + 1) % _line.size()] - _line[index]
		if before.is_zero_approx():
			before = after
		if after.is_zero_approx():
			after = before
		var along := (before.normalized() + after.normalized()).normalized()
		_out.append(Vector2(-along.y, along.x))


func _add(point: Vector2, kind: Wall) -> void:
	_line.append(point)
	_kinds.append(kind)


## A round corner of the back, a quarter of a turn from [param angle] back.
func _add_corner(middle: Vector2, angle: float) -> void:
	for part in range(1, 4):
		var now := angle - PI / 2.0 * part / 4.0
		_add(middle + Vector2(cos(now), sin(now)) * BACK_CORNER, Wall.SOLID)
	if angle > 2.0:
		_add(middle + Vector2(0, BACK_CORNER), Wall.SOLID)


func _front_point(angle: float) -> Vector2:
	var across := signf(cos(angle)) * pow(absf(cos(angle)), 2.0 / FRONT_SHAPE)
	return Vector2(SIDE * across, FRONT_START - FRONT_DEPTH * pow(sin(angle), 2.0 / FRONT_SHAPE))


## The front of the bus, [param x] m from its middle.
func _front(x: float) -> float:
	var left := 1.0 - pow(minf(absf(x) / SIDE, 1.0), FRONT_SHAPE)
	return FRONT_START - FRONT_DEPTH * pow(left, 1.0 / FRONT_SHAPE)


func _build_walls() -> void:
	for index in _line.size():
		match _kinds[index]:
			Wall.SOLID:
				_wall(index, SKIRT, EAVES)
			Wall.WINDOW:
				_wall(index, SKIRT, SILL)
				_wall(index, LINTEL, EAVES)
			Wall.WINDSHIELD:
				_wall(index, SKIRT, WINDSHIELD)
				_wall(index, LINTEL, EAVES)
			Wall.DOOR:
				_wall(index, LINTEL, EAVES)
				_strip(index, 0.0, FLOOR_TOP, 0.0, DARK)
		if _kinds[index] != Wall.DOOR:  # the dark under the body
			_strip(index, 0.02, SKIRT, -0.12, DARK)


## A piece of wall, from the point [param index] to the next one: out, in and its four edges.
func _wall(index: int, bottom: float, top: float) -> void:
	_strip(index, bottom, top, 0.0, PAINT)
	var inside_bottom := FLOOR_TOP if bottom == SKIRT else bottom
	_strip(index, inside_bottom, top, -THICK, INSIDE, true)
	var next := (index + 1) % _line.size()
	for height: float in [bottom, top]:
		var up := Vector3.UP if height == top else Vector3.DOWN
		_quad(
			[
				_at(index, height, 0.0),
				_at(next, height, 0.0),
				_at(next, height, -THICK),
				_at(index, height, -THICK),
			],
			up,
			PAINT
		)
	var along := (_at(next, 0.0, 0.0) - _at(index, 0.0, 0.0)).normalized()
	for end: int in [index, next]:
		_quad(
			[
				_at(end, bottom, 0.0),
				_at(end, top, 0.0),
				_at(end, top, -THICK),
				_at(end, bottom, -THICK),
			],
			along if end == next else -along,
			PAINT
		)


## A band along the wall, [param offset] m out of it.
func _strip(
	index: int, bottom: float, top: float, offset: float, color: Color, inwards := false
) -> void:
	var next := (index + 1) % _line.size()
	var way := -1.0 if inwards else 1.0
	var from := Vector3(_out[index].x, 0, _out[index].y) * way
	var to := Vector3(_out[next].x, 0, _out[next].y) * way
	_smooth_quad(
		[
			_at(index, bottom, offset),
			_at(next, bottom, offset),
			_at(next, top, offset),
			_at(index, top, offset),
		],
		[from, to, to, from],
		color
	)


func _at(index: int, height: float, offset: float) -> Vector3:
	var point := _line[index] + _out[index] * offset
	return Vector3(point.x, height, point.y)


## The roof goes up and in, round, with dark skylights on its shoulders over the windows.
func _build_roof() -> void:
	for index in _line.size():
		var next := (index + 1) % _line.size()
		var long := _line[index].distance_to(_line[next]) > 0.6
		for ring in ROOF_RINGS:
			var at_side := long and absf(_out[index].x) > 0.9
			var color := GLASS if at_side and ring in [1, 2] else ROOF
			_smooth_quad(
				[
					_roof(index, ring),
					_roof(next, ring),
					_roof(next, ring + 1),
					_roof(index, ring + 1),
				],
				[
					_roof_way(index, ring),
					_roof_way(next, ring),
					_roof_way(next, ring + 1),
					_roof_way(index, ring + 1),
				],
				color
			)
		var top := Vector3(0, EAVES + ROOF_RISE + 0.03, 0)
		_triangle(_roof(index, ROOF_RINGS), _roof(next, ROOF_RINGS), top, Vector3.UP, ROOF)


func _roof(index: int, ring: int) -> Vector3:
	var angle := PI / 2.0 * ring / ROOF_RINGS
	var shrink := 0.5 * (1.0 - cos(angle))
	var point := _line[index]
	return Vector3(
		point.x * (1.0 - shrink), EAVES + ROOF_RISE * sin(angle), point.y * (1.0 - shrink * 0.2)
	)


func _roof_way(index: int, ring: int) -> Vector3:
	var angle := PI / 2.0 * ring / ROOF_RINGS
	var out := Vector3(_out[index].x, 0, _out[index].y)
	return (out * cos(angle) + Vector3.UP * (sin(angle) + 0.15)).normalized()


func _build_floor() -> void:
	for index in _line.size():
		var next := (index + 1) % _line.size()
		_triangle(
			_at(index, FLOOR_TOP, 0.0),
			_at(next, FLOOR_TOP, 0.0),
			Vector3(0, FLOOR_TOP, 0),
			Vector3.UP,
			FLOOR
		)
		_triangle(
			_at(index, CEILING, -0.01),
			_at(next, CEILING, -0.01),
			Vector3(0, CEILING, 0),
			Vector3.DOWN,
			INSIDE
		)


## The dark behind each wheel, with a rim around it.
func _build_arches() -> void:
	for along in AXLES:
		for side: float in [-1.0, 1.0]:
			var out := Vector3.RIGHT * side
			var middle := Vector3(side * (SIDE + 0.004), WHEEL_RADIUS, along)
			_disc(middle, out, WHEEL_RADIUS + 0.07, DARK)
			for part in 10:
				var from := PI * part / 10.0
				var to := PI * (part + 1) / 10.0
				var near := WHEEL_RADIUS + 0.06
				var a := Vector3(0, sin(from), cos(from))
				var b := Vector3(0, sin(to), cos(to))
				var lip := out * 0.07
				_quad(
					[
						middle + a * near + lip,
						middle + b * near + lip,
						middle + b * (near + 0.07),
						middle + a * (near + 0.07),
					],
					(a + b).normalized() + out,
					PAINT
				)


func _build_front() -> void:
	# The bumper goes round the front.
	for index in range(RIGHT.size() + 1, RIGHT.size() + FRONT_PARTS - 1):
		_strip(index, 0.3, 0.46, 0.1, STEEL)
		_quad(
			[
				_at(index, 0.46, 0.1),
				_at(index + 1, 0.46, 0.1),
				_at(index + 1, 0.46, 0.0),
				_at(index, 0.46, 0.0),
			],
			Vector3.UP,
			STEEL
		)
	_box(Vector3(0.55, 0.38, _front(0.55) - 0.12), Vector3(0.52, 0.13, 0.03), PLATE)
	for side: float in [-1.0, 1.0]:
		_panel(side * 0.56, side * 1.24, 0.88, 1.11, DARK)
		for x in 6:  # its mesh
			var at := side * (0.6 + x * 0.12)
			var foot := Vector3(at, 0.88, _front(at) - 0.03)
			_tube(foot, foot + Vector3.UP * 0.23, 0.008, STEEL)
		_panel(side * 0.05, side * 0.46, 0.92, 1.07, DARK)
		_panel(side * 0.05, side * 0.46, 0.62, 0.78, DARK)
		for row: float in [0.67, 0.73, 0.97, 1.02]:
			var from := Vector3(side * 0.06, row, _front(0.06) - 0.03)
			_tube(from, Vector3(side * 0.45, row, _front(0.45) - 0.03), 0.01, PAINT)
		# The rims of the lamps, and a small red one by each of them.
		_ring(Vector3(side * 1.02, 0.74, _front(1.02) - 0.04), 0.13, 0.025, STEEL)
		var small := Vector3(side * 0.7, 0.72, _front(0.7) - 0.03)
		_disc(small, Vector3.FORWARD, 0.075, Color(0.45, 0.12, 0.08, 0.3))
		_ring(small, 0.08, 0.018, STEEL)
		# The mirrors.
		var arm := Vector3(side * 1.42, 1.95, -4.42)
		var mirror := Vector3(side * 1.74, 1.82, -4.6)
		_tube(arm, mirror + Vector3.UP * 0.1, 0.015, DARK)
		_box(mirror, Vector3(0.15, 0.3, 0.05), DARK)
	# The box of the sign, over the windshield.
	_box(Vector3(0, 2.27, -4.75), Vector3(1.96, 0.32, 0.34), DARK)
	# The dashboard, seen from inside, with the wheel nobody holds.
	_box(Vector3(0, 0.86, -4.5), Vector3(2.5, 0.26, 0.24), DARK)
	_ring(Vector3(-0.75, 1.12, -4.3), 0.2, 0.018, RUBBER)
	_tube(Vector3(-0.75, 1.12, -4.3), Vector3(-0.75, 0.9, -4.42), 0.025, RUBBER)


## The bars of the side windows, a little outside.
func _build_bars() -> void:
	for index in _line.size():
		if _kinds[index] != Wall.WINDOW:
			continue
		var next := (index + 1) % _line.size()
		var from := _at(index, 0.0, 0.03)
		var to := _at(next, 0.0, 0.03)
		var count := roundi(from.distance_to(to) / 0.21)
		for bar in range(1, count):
			var foot := from.lerp(to, float(bar) / count)
			_tube(foot + Vector3.UP * SILL, foot + Vector3.UP * LINTEL, BAR, STEEL)
		for height: float in [SILL, 1.33, 1.7, LINTEL]:
			_tube(from + Vector3.UP * height, to + Vector3.UP * height, BAR, STEEL)


## The rack on the roof, with metal sheets, lamps and an old gun that is only there for the looks.
func _build_rack() -> void:
	var low := 2.92
	var high := 3.5
	var ends := [-3.7, -0.4]
	for side: float in [-1.0, 1.0]:
		var x := side * 1.05
		_tube(Vector3(x, low, ends[0]), Vector3(x, low, ends[1]), ROD, STEEL)
		_tube(Vector3(x, high, ends[0] + 0.5), Vector3(x, high, ends[1]), ROD, STEEL)
		_tube(Vector3(x, low, ends[0]), Vector3(x, high, ends[0] + 0.5), ROD, STEEL)
		for z: float in [-2.4, -1.4, -0.4]:
			_tube(Vector3(x, low - 0.3, z), Vector3(x, high, z), ROD, STEEL)
	for z: float in [ends[0], -2.6, -1.5, ends[1]]:
		_tube(Vector3(-1.05, low, z), Vector3(1.05, low, z), ROD, STEEL)
	_tube(Vector3(-1.05, high, ends[1]), Vector3(1.05, high, ends[1]), ROD, STEEL)
	_box(Vector3(-1.08, 3.25, -1.95), Vector3(0.03, 0.5, 0.85), SHEET)
	_box(Vector3(1.08, 3.22, -0.95), Vector3(0.03, 0.48, 0.8), SHEET)
	_box(Vector3(-0.35, 3.24, -0.37), Vector3(0.9, 0.55, 0.03), SHEET)
	_box(Vector3(0.45, 3.06, -1.0), Vector3(0.7, 0.28, 0.5), Color(0.28, 0.3, 0.2, 0.5))
	_box(Vector3(-0.45, 3.04, -1.1), Vector3(0.45, 0.24, 0.6), Color(0.4, 0.28, 0.16, 0.0))
	for x: float in [-0.75, -0.25, 0.25, 0.75]:
		_ring(Vector3(x, 3.05, -3.77), 0.1, 0.02, DARK)
		_box(Vector3(x, 3.03, -3.71), Vector3(0.14, 0.14, 0.1), DARK)
	# The gun, on three legs.
	var stand := Vector3(0.1, 3.4, -2.5)
	for foot: Vector2 in [Vector2(-0.3, -2.8), Vector2(0.5, -2.8), Vector2(0.1, -2.0)]:
		_tube(stand, Vector3(foot.x, 2.86, foot.y), 0.018, DARK)
	var aim := Vector3(-0.12, 0.28, -1.0).normalized()
	_tube(stand - aim * 0.35, stand + aim * 0.3, 0.06, DARK)
	_tube(stand + aim * 0.3, stand + aim * 1.35, 0.022, DARK)
	_tube(stand + aim * 1.35, stand + aim * 1.5, 0.036, DARK)


func _build_extras() -> void:
	# The leaves of the doors, folded out.
	for z: float in [-3.03, 4.33]:
		_box(Vector3(1.7, 1.18, z), Vector3(0.4, 1.76, 0.04), PAINT)
		_box(Vector3(1.7, 1.5, z), Vector3(0.24, 0.7, 0.05), GLASS)
	# Boxes tied to the left side.
	for z: float in [-0.35, 0.0, 0.35]:
		_box(Vector3(-1.58, 0.78, z), Vector3(0.16, 0.3, 0.32), Color(0.3, 0.3, 0.27, 0.8))
	_tube(Vector3(-1.68, 0.8, -0.55), Vector3(-1.68, 0.8, 0.55), 0.012, STEEL)
	# The bars to hold on to, under the ceiling.
	for x: float in [-0.65, 0.65]:
		_tube(Vector3(x, 2.22, -3.6), Vector3(x, 2.22, 4.0), 0.018, STEEL)
	# The ladder of the back and its lamps.
	for x: float in [0.55, 0.95]:
		_tube(Vector3(x, 0.5, 4.58), Vector3(x, 2.75, 4.5), 0.018, STEEL)
	for row in 7:
		var height := 0.6 + row * 0.33
		_tube(Vector3(0.55, height, 4.58), Vector3(0.95, height, 4.58), 0.014, STEEL)
	for x: float in [-1.2, 1.2]:
		_box(Vector3(x, 0.75, 4.51), Vector3(0.12, 0.26, 0.04), Color(0.6, 0.06, 0.04, 0.1))
	_box(Vector3(0, 0.4, 4.56), Vector3(2.7, 0.14, 0.1), STEEL)


func _build_wheel(side: float) -> void:
	var out := Vector3.RIGHT * side
	var parts := 20
	for part in parts:
		var from := TAU * part / parts
		var to := TAU * (part + 1) / parts
		var radius := WHEEL_RADIUS if part % 2 == 0 else WHEEL_RADIUS - 0.025  # the tread
		var a := Vector3(0, cos(from), sin(from))
		var b := Vector3(0, cos(to), sin(to))
		var near := out * WHEEL_IN
		var far := out * WHEEL_OUT
		_quad(
			[near + a * radius, near + b * radius, far + b * radius, far + a * radius],
			a + b,
			RUBBER
		)
		var rim := WHEEL_RADIUS * 0.58
		_quad([far + a * radius, far + b * radius, far + b * rim, far + a * rim], out, RUBBER)
		var deep := out * (WHEEL_OUT - 0.07)
		_quad([far + a * rim, far + b * rim, deep + b * 0.12, deep + a * 0.12], out, STEEL)
	_disc(out * (WHEEL_OUT - 0.04), out, 0.13, PAINT)
	_disc(out * WHEEL_IN, -out, WHEEL_RADIUS, DARK)


## A flat part just over the front, following its bend.
func _panel(from: float, to: float, bottom: float, top: float, color: Color) -> void:
	for part in 4:
		var a := lerpf(from, to, part / 4.0)
		var b := lerpf(from, to, (part + 1) / 4.0)
		var z_a := _front(a) - 0.015
		var z_b := _front(b) - 0.015
		_quad(
			[
				Vector3(a, bottom, z_a),
				Vector3(b, bottom, z_b),
				Vector3(b, top, z_b),
				Vector3(a, top, z_a),
			],
			Vector3.FORWARD,
			color
		)


func _box(middle: Vector3, size: Vector3, color: Color) -> void:
	var half := size / 2.0
	for axis in 3:
		for side: float in [-1.0, 1.0]:
			var out := Vector3.ZERO
			out[axis] = side
			var one := Vector3.ZERO
			one[(axis + 1) % 3] = half[(axis + 1) % 3]
			var two := Vector3.ZERO
			two[(axis + 2) % 3] = half[(axis + 2) % 3]
			var face := middle + out * half[axis]
			_quad(
				[face - one - two, face + one - two, face + one + two, face - one + two], out, color
			)


## A thin bar with four sides.
func _tube(from: Vector3, to: Vector3, radius: float, color: Color) -> void:
	var along := (to - from).normalized()
	var across := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.RIGHT).normalized()
	var other := along.cross(across)
	var corners: Array[Vector3] = [across, other, -across, -other]
	for side in 4:
		var a := corners[side] * radius
		var b := corners[(side + 1) % 4] * radius
		_quad([from + a, to + a, to + b, from + b], a + b, color)


## A ring facing the front of the bus.
func _ring(middle: Vector3, radius: float, thick: float, color: Color) -> void:
	for part in 12:
		var from := TAU * part / 12.0
		var to := TAU * (part + 1) / 12.0
		var a := middle + Vector3(cos(from), sin(from), 0) * radius
		_tube(a, middle + Vector3(cos(to), sin(to), 0) * radius, thick, color)


func _disc(middle: Vector3, out: Vector3, radius: float, color: Color) -> void:
	var across := out.cross(Vector3.UP).normalized() * radius
	var up := Vector3.UP * radius
	for part in 16:
		var from := TAU * part / 16.0
		var to := TAU * (part + 1) / 16.0
		_triangle(
			middle + across * cos(from) + up * sin(from),
			middle + across * cos(to) + up * sin(to),
			middle,
			out,
			color
		)


func _triangle(a: Vector3, b: Vector3, c: Vector3, out: Vector3, color: Color) -> void:
	_tool.set_color(color)
	_tool.set_normal(out.normalized())
	# The front of a triangle is the side where its points go clockwise.
	var points := [a, b, c] if (b - a).cross(c - a).dot(out) < 0.0 else [a, c, b]
	for point: Vector3 in points:
		_tool.add_vertex(point)


func _quad(corners: Array, out: Vector3, color: Color) -> void:
	_triangle(corners[0], corners[1], corners[2], out, color)
	_triangle(corners[0], corners[2], corners[3], out, color)


## A quad with one way out for each corner, for the light to go smoothly along the bends.
func _smooth_quad(corners: Array, ways: Array, color: Color) -> void:
	_tool.set_color(color)
	var turn: Vector3 = (corners[1] - corners[0]).cross(corners[2] - corners[0])
	var order := [0, 1, 2, 0, 2, 3] if turn.dot(ways[0] + ways[1]) < 0.0 else [0, 2, 1, 0, 3, 2]
	for corner: int in order:
		_tool.set_normal(ways[corner])
		_tool.add_vertex(corners[corner])
