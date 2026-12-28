class_name ShopGoods
extends Node3D
## What a [Shop] sells, in its window and inside (X273-A): each kind of shop has its own things, all
## made of colored boxes, balls and rods, and drawn in three goes, to spare the weak PCs. Only for
## the looks: the shop brings what is solid. The space is the one of the shop.

enum Kind {
	BAKERY,
	PHARMACY,
	CLOTHES,
	FLOWERS,
	DINER,
	BARBER,
	BOOKS,
	SHOES,
	JEWELRY,
	GLASSES,
	PETS,
	FURNITURE,
	ELECTRONICS,
	PAPER,
	TOYS,
	PERFUMES,
	PARTY,
	HARDWARE,
	MUSIC,
	FISHING,
	SPORTS,
	LAUNDRY,
}

const REACH := 45.0  # m from the camera
const EMPTY := 0.25  # share of the places with nothing: somebody came before
const FULL_BACK := -0.93  # m: the wall behind the window of a closed shop

const WOOD := Color(0.4, 0.26, 0.16)
const IRON := Color(0.2, 0.2, 0.22)
const STEEL := Color(0.6, 0.62, 0.66)
const GOLD := Color(0.85, 0.64, 0.22)
const WHITE := Color(0.86, 0.85, 0.82)
const DARK := Color(0.1, 0.1, 0.12)
const LEAF := Color(0.16, 0.36, 0.14)
const BRIGHT: Array[Color] = [
	Color(0.72, 0.16, 0.16),
	Color(0.16, 0.36, 0.66),
	Color(0.85, 0.66, 0.18),
	Color(0.2, 0.5, 0.28),
	Color(0.7, 0.32, 0.55),
	Color(0.82, 0.42, 0.14),
]
const BREAD: Array[Color] = [
	Color(0.62, 0.38, 0.16), Color(0.72, 0.48, 0.22), Color(0.5, 0.28, 0.12)
]

var _boxes := BlockArt.new()
var _balls := BlockArt.new()
var _rods := BlockArt.new()
var _frame := Transform3D.IDENTITY  # of what is being added
var _random: RandomNumberGenerator


func _init(random: RandomNumberGenerator) -> void:
	_random = random


func _ready() -> void:
	_boxes.build()
	_balls.build(BlockArt.ball())
	_rods.build(BlockArt.rod())
	for art: BlockArt in [_boxes, _balls, _rods]:
		art.visibility_range_end = REACH
		add_child(art)


## The window, from [param from] to [param to] along X and with its middle at [param z]. Its floor
## is at [param sill].
func fill_window(kind: Kind, from: float, to: float, z: float, sill: float) -> void:
	_frame = Transform3D(Basis.IDENTITY, Vector3(0, 0, z))
	var low := sill
	var middle := sill + 0.65
	var high := sill + 1.3
	match kind:
		Kind.CLOTHES:
			_box(Vector3(0, high + 0.42, -0.2), Vector3(to - from, 0.03, 0.03), STEEL)
			_row(from, to, 0.2, Vector2(high + 0.4, -0.2), _shirt)
		Kind.SPORTS:
			_row(from, to, 0.5, Vector2(low, 0.18), _sport_ball)
		Kind.BARBER:
			_add_barber(low)
		Kind.FURNITURE:
			_add_living_room(low)
		Kind.LAUNDRY:
			_row(from, to, 0.8, Vector2(low, -0.08), _washer, 0.1)
			_row(from, to, 0.45, Vector2(low + 0.92, -0.05), _detergent)
		Kind.MUSIC:
			_row(from, to, 0.75, Vector2(low + 0.95, -0.25), _guitar)
			_drums(Vector3(1.0, low, 0.02))
		Kind.PARTY:
			_row(from, to, 0.42, Vector2(high, 0.0), _balloon, 0.1)
			_row(from, to, 0.5, Vector2(low, 0.0), _gift)
		Kind.ELECTRONICS:
			_board(from, to, middle + 0.2)
			_row(from, to, 1.15, Vector2(low, 0.0), _television, 0.0)
			_row(from, to, 0.7, Vector2(middle + 0.2, 0.0), _radio, 0.15)
		Kind.PETS:
			_row(from, to, 1.0, Vector2(low, 0.0), _kennel)
			_board(from, to, high - 0.2)
			_row(from, to, 0.36, Vector2(high - 0.2, 0.0), _food_bag)
		_:
			_board(from, to, middle)
			_board(from, to, high)
			var items := _items(kind)
			_row(from, to, items[0][0], Vector2(low, 0), items[0][1])
			_row(from, to, items[1][0], Vector2(middle, 0), items[1][1])
			_row(from, to, items[2][0], Vector2(high, 0), items[2][1])


## Inside an open shop: the shelf along the wall on the left, the counter on the right, and what
## hangs on the wall at the back. [param shelf] is the middle of the shelf, on the floor, and
## [param counter] the middle of the top of the counter.
func furnish(kind: Kind, shelf: Vector3, length: float, heights: Array, counter: Vector3) -> void:
	_frame = Transform3D(Basis(Vector3.UP, PI / 2.0), shelf)
	var items := _items(kind)
	for level in heights.size():
		var item: Array = items[level % items.size()]
		var place := Vector2(heights[level], 0.0)
		_row(-length / 2.0, length / 2.0, item[0], place, item[1])
	_frame = Transform3D(Basis(Vector3.UP, -PI / 2.0), counter)
	_register(Vector3(-0.62, 0, 0))
	(items[2][1] as Callable).call(Vector3(0.75, 0, 0))
	(items[1][1] as Callable).call(Vector3(0.45, 0, 0))
	# The wall at the back: whatever is for sale on it hangs in the middle.
	_frame = Transform3D(Basis.IDENTITY, Vector3(0, 0, -Shop.DEPTH + Shop.WALL))
	match kind:
		Kind.PHARMACY:
			_cross(Vector3(2.0, 2.3, 0.04), 0.5)
		Kind.DINER:
			_menu_board(Vector3(-0.75, 2.2, 0.04))
		Kind.JEWELRY:
			for index in 3:
				_bust(Vector3(1.6 + index * 0.38, 1.7, 0.16))
			_box(Vector3(1.98, 1.68, 0.14), Vector3(1.1, 0.04, 0.28), WOOD)
		Kind.HARDWARE:
			_tool_wall(Vector3(-0.95, 1.7, 0.03))
		Kind.FISHING:
			for index in 4:
				_fishing_rod(Vector3(-1.4 + index * 0.24, 0.05, 0.14))
			_ring_buoy(Vector3(2.0, 1.9, 0.08))
		Kind.TOYS:
			_row(-1.4, 2.4, 0.5, Vector2(2.5, 0.35), _balloon, 0.1)
			_teddy(Vector3(1.3, 0.0, 0.5), 2.6)


## Over the street, by the sign: only some kinds have one.
func hang_outside(kind: Kind) -> void:
	_frame = Transform3D.IDENTITY
	var edge := Shop.WIDTH / 2.0 - 0.3
	match kind:
		Kind.PHARMACY:
			_box(Vector3(edge, 4.75, 0.25), Vector3(0.06, 0.06, 0.5), IRON)
			_frame = Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(edge, 4.75, 0.75))
			_cross(Vector3.ZERO, 0.8)
		Kind.BARBER:
			var middle := Vector3(-edge, 2.0, 0.2)
			_rod(middle, Vector3(0.2, 1.0, 0.2), WHITE)
			for index in 6:
				var paint: Color = BRIGHT[index % 2]
				var tilt := Basis(Vector3.BACK, 0.5)
				var height := Vector3.UP * (index * 0.16 - 0.4)
				_box(middle + height, Vector3(0.215, 0.05, 0.16), paint, tilt)
			for side: float in [-0.54, 0.54]:
				_ball(middle + Vector3.UP * side, Vector3(0.24, 0.16, 0.24), STEEL)
			_box(middle + Vector3(0, 0, -0.1), Vector3(0.06, 0.8, 0.2), STEEL)
		Kind.GLASSES:
			for side: float in [-0.42, 0.42]:
				var lens := Vector3(side, 4.5, 0.2)
				_rod(lens, Vector3(0.75, 0.06, 0.75), DARK, Basis(Vector3.RIGHT, PI / 2.0))
				_rod(
					lens + Vector3(0, 0, 0.02),
					Vector3(0.6, 0.06, 0.6),
					Color(0.5, 0.7, 0.8),
					Basis(Vector3.RIGHT, PI / 2.0)
				)
			_box(Vector3(0, 4.55, 0.2), Vector3(0.16, 0.07, 0.06), DARK)


## For each of the three shelves: the m from one thing to the next, and what draws it.
func _items(kind: Kind) -> Array:
	var all := {
		Kind.BAKERY: [[0.5, _cake], [0.36, _loaf], [0.3, _loaf]],
		Kind.PHARMACY: [[0.22, _medicine], [0.2, _medicine], [0.2, _bottle]],
		Kind.FLOWERS: [[0.4, _flower_pot], [0.36, _flower_pot], [0.42, _flower_pot]],
		Kind.DINER: [[0.42, _burger], [0.26, _cup], [0.34, _bottle]],
		Kind.BOOKS: [[0.075, _book], [0.075, _book], [0.075, _book]],
		Kind.SHOES: [[0.42, _shoes], [0.42, _shoes], [0.46, _shoe_box]],
		Kind.JEWELRY: [[0.4, _bust], [0.24, _ring_box], [0.3, _ring_box]],
		Kind.GLASSES: [[0.36, _spectacles], [0.32, _spectacles], [0.32, _spectacles]],
		Kind.PAPER: [[0.4, _notebooks], [0.22, _pencil_cup], [0.09, _book]],
		Kind.TOYS: [[0.42, _teddy], [0.24, _toy_block], [0.36, _toy_car]],
		Kind.PERFUMES: [[0.2, _perfume], [0.18, _perfume], [0.22, _perfume]],
		Kind.HARDWARE: [[0.4, _bucket], [0.4, _toolbox], [0.24, _paint_can]],
		Kind.FISHING: [[0.6, _cooler], [0.2, _float], [0.42, _toolbox]],
	}
	return all.get(kind, [[0.3, _gift], [0.3, _bottle], [0.3, _gift]])


## Things side by side, [param step] m apart. [param place] is their height and how far they come
## to the front.
func _row(
	from: float, to: float, step: float, place: Vector2, item: Callable, empty := EMPTY
) -> void:
	var count := maxi(1, int((to - from) / step))
	for index in count:
		if _random.randf() < empty:
			continue
		item.call(Vector3(from + (index + 0.5) * (to - from) / count, place.x, place.y))


func _board(from: float, to: float, height: float) -> void:
	_box(Vector3((from + to) / 2.0, height - 0.02, 0), Vector3(to - from, 0.04, 0.36), WOOD)


func _box(middle: Vector3, size: Vector3, paint: Color, turn := Basis.IDENTITY) -> void:
	_boxes.add(_frame * middle, size, paint, _frame.basis * turn)


func _ball(middle: Vector3, size: Vector3, paint: Color, turn := Basis.IDENTITY) -> void:
	_balls.add(_frame * middle, size, paint, _frame.basis * turn)


## Standing up, unless turned.
func _rod(middle: Vector3, size: Vector3, paint: Color, turn := Basis.IDENTITY) -> void:
	_rods.add(_frame * middle, size, paint, _frame.basis * turn)


func _any(colors: Array[Color]) -> Color:
	return colors[_random.randi_range(0, colors.size() - 1)]


func _bright() -> Color:
	return _any(BRIGHT)


# Each one below draws a thing standing at the given point.


func _loaf(at: Vector3) -> void:
	var turn := Basis(Vector3.UP, _random.randf_range(-0.3, 0.3))
	_ball(at + Vector3.UP * 0.07, Vector3(0.28, 0.15, 0.17), _any(BREAD), turn)


func _cake(at: Vector3) -> void:
	var cream := _any([WHITE, Color(0.8, 0.5, 0.56), Color(0.36, 0.2, 0.12)] as Array[Color])
	_rod(at + Vector3.UP * 0.02, Vector3(0.36, 0.03, 0.36), STEEL)
	_rod(at + Vector3.UP * 0.12, Vector3(0.3, 0.16, 0.3), cream)
	_rod(at + Vector3.UP * 0.26, Vector3(0.2, 0.12, 0.2), cream.lightened(0.15))
	_ball(at + Vector3.UP * 0.34, Vector3.ONE * 0.06, BRIGHT[0])


func _medicine(at: Vector3) -> void:
	var height := _random.randf_range(0.14, 0.24)
	_box(at + Vector3.UP * height / 2.0, Vector3(0.14, height, 0.08), WHITE)
	_box(at + Vector3.UP * height * 0.35, Vector3(0.145, height * 0.25, 0.085), _bright())


func _bottle(at: Vector3) -> void:
	_rod(at + Vector3.UP * 0.1, Vector3(0.1, 0.2, 0.1), _bright())
	_rod(at + Vector3.UP * 0.23, Vector3(0.045, 0.07, 0.045), WHITE)


func _flower_pot(at: Vector3) -> void:
	_rod(at + Vector3.UP * 0.08, Vector3(0.18, 0.16, 0.18), Color(0.55, 0.28, 0.17))
	_ball(at + Vector3.UP * 0.24, Vector3(0.3, 0.22, 0.24), LEAF)
	var petals := _bright()
	for index in 5:
		var angle := index * TAU / 5.0
		var out := Vector3(cos(angle) * 0.1, 0.32 + (index % 2) * 0.05, sin(angle) * 0.08)
		_ball(at + out, Vector3.ONE * 0.08, petals)


func _burger(at: Vector3) -> void:
	_rod(at + Vector3.UP * 0.015, Vector3(0.32, 0.02, 0.32), WHITE)
	_rod(at + Vector3.UP * 0.05, Vector3(0.2, 0.05, 0.2), BREAD[1])
	_rod(at + Vector3.UP * 0.09, Vector3(0.22, 0.03, 0.22), Color(0.25, 0.13, 0.08))
	_rod(at + Vector3.UP * 0.115, Vector3(0.23, 0.02, 0.23), Color(0.35, 0.55, 0.2))
	_ball(at + Vector3.UP * 0.13, Vector3(0.2, 0.14, 0.2), BREAD[1])


func _cup(at: Vector3) -> void:
	_rod(at + Vector3.UP * 0.08, Vector3(0.1, 0.16, 0.1), BRIGHT[0])
	_rod(at + Vector3.UP * 0.17, Vector3(0.11, 0.02, 0.11), WHITE)
	_rod(at + Vector3.UP * 0.22, Vector3(0.012, 0.12, 0.012), WHITE)


func _book(at: Vector3) -> void:
	var height := _random.randf_range(0.24, 0.36)
	var paint := _bright().darkened(_random.randf_range(0.0, 0.4))
	_box(at + Vector3.UP * height / 2.0, Vector3(0.055, height, 0.2), paint)


## Hanging from a rail, seen from the front.
func _shirt(at: Vector3) -> void:
	var paint := _bright().darkened(_random.randf_range(0.0, 0.3))
	var turn := Basis(Vector3.UP, _random.randf_range(0.7, 1.2))
	_box(at + Vector3.DOWN * 0.36, Vector3(0.34, 0.56, 0.05), paint, turn)
	_box(at + Vector3.DOWN * 0.16, Vector3(0.5, 0.16, 0.05), paint, turn)
	_box(at + Vector3.DOWN * 0.04, Vector3(0.015, 0.1, 0.015), STEEL)


func _shoes(at: Vector3) -> void:
	var paint := _bright().darkened(0.2)
	for side: float in [-0.07, 0.07]:
		var foot := at + Vector3(side, 0, 0)
		_box(foot + Vector3.UP * 0.015, Vector3(0.1, 0.03, 0.29), WHITE)
		_ball(foot + Vector3(0, 0.05, 0.06), Vector3(0.1, 0.1, 0.17), paint)
		_box(foot + Vector3(0, 0.09, -0.07), Vector3(0.09, 0.13, 0.13), paint)


func _shoe_box(at: Vector3) -> void:
	var paint := _bright()
	_box(at + Vector3.UP * 0.07, Vector3(0.34, 0.14, 0.22), paint.lightened(0.2))
	_box(at + Vector3.UP * 0.15, Vector3(0.36, 0.04, 0.24), paint.darkened(0.2))


## A neck with a necklace.
func _bust(at: Vector3) -> void:
	var cloth := Color(0.16, 0.13, 0.2)
	_ball(at + Vector3.UP * 0.1, Vector3(0.24, 0.24, 0.14), cloth)
	_rod(at + Vector3.UP * 0.25, Vector3(0.09, 0.14, 0.09), cloth)
	for index in 5:
		var side := (index - 2) * 0.035
		var drop := 0.12 + absf(side) * 0.9
		_ball(at + Vector3(side, drop, 0.075), Vector3.ONE * 0.03, GOLD)


func _ring_box(at: Vector3) -> void:
	_box(at + Vector3.UP * 0.03, Vector3(0.12, 0.06, 0.1), Color(0.35, 0.08, 0.14))
	_ball(at + Vector3.UP * 0.075, Vector3(0.05, 0.04, 0.03), GOLD)
	_ball(at + Vector3.UP * 0.1, Vector3.ONE * 0.022, Color(0.75, 0.9, 1.0))


func _spectacles(at: Vector3) -> void:
	var paint := _any([DARK, WOOD, BRIGHT[0], BRIGHT[1]] as Array[Color])
	_rod(at + Vector3.UP * 0.06, Vector3(0.03, 0.12, 0.03), STEEL)
	for side: float in [-0.055, 0.055]:
		var lens := at + Vector3(side, 0.15, 0.04)
		_rod(lens, Vector3(0.095, 0.02, 0.095), paint, Basis(Vector3.RIGHT, PI / 2.0))
	_box(at + Vector3(0, 0.16, 0.04), Vector3(0.04, 0.012, 0.02), paint)


func _notebooks(at: Vector3) -> void:
	for index in _random.randi_range(2, 5):
		var turn := Basis(Vector3.UP, _random.randf_range(-0.15, 0.15))
		_box(at + Vector3.UP * (0.02 + index * 0.035), Vector3(0.24, 0.03, 0.3), _bright(), turn)


func _pencil_cup(at: Vector3) -> void:
	_rod(at + Vector3.UP * 0.06, Vector3(0.1, 0.12, 0.1), _bright())
	for index in 4:
		var tilt := Basis(Vector3.BACK, (index - 1.5) * 0.16)
		var tip := at + Vector3((1.5 - index) * 0.022, 0.16, 0)
		_box(tip, Vector3(0.012, 0.17, 0.012), BRIGHT[index], tilt)


func _teddy(at: Vector3, size := 1.0) -> void:
	var fur := _any([Color(0.5, 0.32, 0.18), Color(0.7, 0.55, 0.38), WHITE] as Array[Color])
	_ball(at + Vector3.UP * 0.12 * size, Vector3(0.2, 0.24, 0.17) * size, fur)
	_ball(at + Vector3.UP * 0.29 * size, Vector3(0.18, 0.17, 0.16) * size, fur)
	_ball(at + Vector3(0, 0.27, 0.075) * size, Vector3(0.08, 0.06, 0.05) * size, WHITE)
	_ball(at + Vector3(0, 0.285, 0.1) * size, Vector3.ONE * 0.022 * size, DARK)
	for side: float in [-1.0, 1.0]:
		_ball(at + Vector3(side * 0.07, 0.37, 0) * size, Vector3.ONE * 0.07 * size, fur)
		_ball(at + Vector3(side * 0.11, 0.16, 0.04) * size, Vector3(0.08, 0.14, 0.08) * size, fur)
		_ball(at + Vector3(side * 0.07, 0.04, 0.09) * size, Vector3(0.09, 0.08, 0.15) * size, fur)
		_ball(at + Vector3(side * 0.035, 0.32, 0.072) * size, Vector3.ONE * 0.02 * size, DARK)


func _toy_block(at: Vector3) -> void:
	var turn := Basis(Vector3.UP, _random.randf_range(-0.4, 0.4))
	_box(at + Vector3.UP * 0.07, Vector3.ONE * 0.14, _bright(), turn)
	if _random.randf() < 0.6:
		_box(at + Vector3.UP * 0.2, Vector3.ONE * 0.12, _bright(), turn.rotated(Vector3.UP, 0.4))


func _toy_car(at: Vector3) -> void:
	var paint := _bright()
	_box(at + Vector3.UP * 0.07, Vector3(0.28, 0.07, 0.13), paint)
	_box(at + Vector3.UP * 0.13, Vector3(0.15, 0.06, 0.11), paint.lightened(0.4))
	for x: float in [-0.08, 0.08]:
		var wheel := at + Vector3(x, 0.035, 0)
		_rod(wheel, Vector3(0.07, 0.15, 0.07), DARK, Basis(Vector3.RIGHT, PI / 2.0))


func _perfume(at: Vector3) -> void:
	var paint := _bright().lightened(0.3)
	if _random.randf() < 0.5:
		_box(at + Vector3.UP * 0.07, Vector3(0.1, 0.14, 0.06), paint)
	else:
		_ball(at + Vector3.UP * 0.06, Vector3(0.12, 0.13, 0.08), paint)
	_rod(at + Vector3.UP * 0.16, Vector3(0.04, 0.05, 0.04), GOLD)


func _bucket(at: Vector3) -> void:
	_rod(
		at + Vector3.UP * 0.12, Vector3(0.26, 0.24, 0.26), _any([STEEL, BRIGHT[1]] as Array[Color])
	)
	_rod(at + Vector3.UP * 0.235, Vector3(0.23, 0.02, 0.23), DARK)


func _toolbox(at: Vector3) -> void:
	_box(at + Vector3.UP * 0.08, Vector3(0.34, 0.16, 0.18), _bright())
	_box(at + Vector3.UP * 0.17, Vector3(0.35, 0.03, 0.19), DARK)
	_box(at + Vector3.UP * 0.21, Vector3(0.14, 0.03, 0.04), DARK)


func _paint_can(at: Vector3) -> void:
	_rod(at + Vector3.UP * 0.1, Vector3(0.18, 0.2, 0.18), STEEL)
	_rod(at + Vector3.UP * 0.1, Vector3(0.185, 0.11, 0.185), _bright())


func _cooler(at: Vector3) -> void:
	_box(at + Vector3.UP * 0.14, Vector3(0.46, 0.28, 0.28), BRIGHT[1])
	_box(at + Vector3.UP * 0.31, Vector3(0.48, 0.07, 0.3), WHITE)


func _float(at: Vector3) -> void:
	_ball(at + Vector3.UP * 0.05, Vector3.ONE * 0.1, BRIGHT[0])
	_rod(at + Vector3.UP * 0.12, Vector3(0.03, 0.08, 0.03), WHITE)


func _sport_ball(at: Vector3) -> void:
	var size := _random.randf_range(0.19, 0.26)
	_ball(at + Vector3.UP * size / 2.0, Vector3.ONE * size, _bright().lightened(0.2))


func _washer(at: Vector3) -> void:
	_box(at + Vector3.UP * 0.43, Vector3(0.68, 0.86, 0.5), WHITE)
	_box(at + Vector3(0, 0.78, 0.255), Vector3(0.62, 0.1, 0.02), STEEL)
	var door := Basis(Vector3.RIGHT, PI / 2.0)
	_rod(at + Vector3(0, 0.4, 0.26), Vector3(0.46, 0.04, 0.46), STEEL, door)
	_rod(at + Vector3(0, 0.4, 0.27), Vector3(0.36, 0.05, 0.36), Color(0.14, 0.24, 0.32), door)


func _detergent(at: Vector3) -> void:
	_box(at + Vector3.UP * 0.14, Vector3(0.2, 0.28, 0.12), _bright())
	_rod(at + Vector3.UP * 0.31, Vector3(0.07, 0.06, 0.07), WHITE)


## Hanging on the wall behind.
func _guitar(at: Vector3) -> void:
	var paint := _any([BREAD[0], BREAD[2], BRIGHT[0], DARK] as Array[Color])
	_ball(at, Vector3(0.36, 0.34, 0.1), paint)
	_ball(at + Vector3.UP * 0.2, Vector3(0.27, 0.27, 0.1), paint)
	var hole := Basis(Vector3.RIGHT, PI / 2.0)
	_rod(at + Vector3(0, 0.12, 0.045), Vector3(0.1, 0.02, 0.1), DARK, hole)
	_box(at + Vector3(0, 0.52, 0.03), Vector3(0.05, 0.6, 0.03), WOOD)
	_box(at + Vector3(0, 0.87, 0.03), Vector3(0.09, 0.14, 0.03), DARK)


func _drums(at: Vector3) -> void:
	var lying := Basis(Vector3.RIGHT, PI / 2.0)
	_rod(at + Vector3(0, 0.24, 0), Vector3(0.48, 0.3, 0.48), BRIGHT[0], lying)
	_rod(at + Vector3(0, 0.24, 0), Vector3(0.44, 0.32, 0.44), WHITE, lying)
	for side: float in [-0.36, 0.36]:
		_rod(at + Vector3(side, 0.5, 0), Vector3(0.26, 0.18, 0.26), BRIGHT[0])
		_rod(at + Vector3(side, 0.6, 0), Vector3(0.25, 0.02, 0.25), WHITE)
		_rod(at + Vector3(side, 0.22, 0), Vector3(0.03, 0.44, 0.03), STEEL)


func _balloon(at: Vector3) -> void:
	var up := _random.randf_range(0.0, 0.3)
	_ball(at + Vector3.UP * (0.45 + up), Vector3(0.28, 0.34, 0.28), _bright())
	_box(at + Vector3.UP * (0.1 + up), Vector3(0.008, 0.4, 0.008), WHITE)


func _gift(at: Vector3) -> void:
	var size := Vector3(
		_random.randf_range(0.22, 0.36),
		_random.randf_range(0.16, 0.36),
		_random.randf_range(0.2, 0.28)
	)
	var paint := _bright()
	_box(at + Vector3.UP * size.y / 2.0, size, paint)
	var ribbon := Vector3(0.05, size.y + 0.01, size.z + 0.01)
	_box(at + Vector3.UP * size.y / 2.0, ribbon, paint.lightened(0.6))
	_ball(at + Vector3.UP * (size.y + 0.03), Vector3(0.12, 0.07, 0.07), paint.lightened(0.6))


func _television(at: Vector3) -> void:
	_box(at + Vector3.UP * 0.4, Vector3(1.0, 0.58, 0.06), DARK)
	var picture := Color(0.16, 0.42, 0.66)
	_box(at + Vector3(0, 0.4, 0.032), Vector3(0.94, 0.52, 0.01), picture)
	_box(at + Vector3(0, 0.22, 0.034), Vector3(0.94, 0.16, 0.01), Color(0.3, 0.55, 0.25))
	_box(at + Vector3.UP * 0.05, Vector3(0.4, 0.03, 0.2), DARK)


func _radio(at: Vector3) -> void:
	_box(at + Vector3.UP * 0.13, Vector3(0.5, 0.26, 0.16), _any([DARK, STEEL] as Array[Color]))
	var front := Basis(Vector3.RIGHT, PI / 2.0)
	for side: float in [-0.15, 0.15]:
		_rod(at + Vector3(side, 0.12, 0.08), Vector3(0.17, 0.02, 0.17), IRON, front)


func _kennel(at: Vector3) -> void:
	var paint := _bright()
	_box(at + Vector3.UP * 0.2, Vector3(0.5, 0.4, 0.4), WOOD.lightened(0.15))
	_box(at + Vector3(0, 0.16, 0.2), Vector3(0.2, 0.28, 0.01), DARK)
	for side: float in [-1.0, 1.0]:
		var tilt := Basis(Vector3.BACK, -side * 0.6)
		_box(at + Vector3(side * 0.15, 0.47, 0), Vector3(0.4, 0.04, 0.48), paint, tilt)


func _food_bag(at: Vector3) -> void:
	var paint := _bright()
	_box(at + Vector3.UP * 0.18, Vector3(0.24, 0.36, 0.14), paint)
	_ball(at + Vector3(0, 0.2, 0.065), Vector3(0.14, 0.14, 0.03), WHITE)


## Two chairs in front of the mirrors.
func _add_barber(floor_at: float) -> void:
	var back := FULL_BACK - _frame.origin.z
	for x: float in [-1.15, 1.15]:
		_box(Vector3(x, floor_at + 1.35, back + 0.02), Vector3(0.95, 1.1, 0.03), WOOD)
		_box(
			Vector3(x, floor_at + 1.35, back + 0.04),
			Vector3(0.83, 0.98, 0.02),
			Color(0.6, 0.7, 0.76)
		)
		var at := Vector3(x, floor_at, 0.06)
		_rod(at + Vector3.UP * 0.03, Vector3(0.4, 0.05, 0.4), STEEL)
		_rod(at + Vector3.UP * 0.2, Vector3(0.1, 0.34, 0.1), STEEL)
		_box(at + Vector3.UP * 0.42, Vector3(0.46, 0.12, 0.42), BRIGHT[0].darkened(0.2))
		_box(at + Vector3(0, 0.75, -0.19), Vector3(0.42, 0.6, 0.09), BRIGHT[0].darkened(0.2))
		_box(at + Vector3(0, 1.12, -0.19), Vector3(0.22, 0.12, 0.08), DARK)
		for side: float in [-0.27, 0.27]:
			_box(at + Vector3(side, 0.6, 0), Vector3(0.07, 0.05, 0.36), STEEL)
	_row(-0.4, 0.4, 0.2, Vector2(floor_at, -0.1), _bottle)


func _add_living_room(floor_at: float) -> void:
	var at := Vector3(-0.7, floor_at, 0)
	var cloth := Color(0.3, 0.38, 0.42)
	_box(at + Vector3.UP * 0.22, Vector3(1.9, 0.26, 0.5), cloth)
	_box(at + Vector3(0, 0.55, -0.2), Vector3(1.9, 0.5, 0.14), cloth.darkened(0.15))
	for side: float in [-1.0, 1.0]:
		_box(at + Vector3(side * 0.95, 0.36, 0), Vector3(0.16, 0.5, 0.52), cloth.darkened(0.15))
		_box(at + Vector3(side * 0.6, 0.5, -0.06), Vector3(0.34, 0.3, 0.12), GOLD.darkened(0.2))
	var table := Vector3(1.2, floor_at, 0.02)
	_rod(table + Vector3.UP * 0.46, Vector3(0.6, 0.05, 0.6), WOOD)
	_rod(table + Vector3.UP * 0.22, Vector3(0.09, 0.44, 0.09), WOOD)
	_flower_pot(table + Vector3.UP * 0.48)
	var lamp := Vector3(2.05, floor_at, -0.1)
	_rod(lamp + Vector3.UP * 0.7, Vector3(0.04, 1.4, 0.04), GOLD)
	_rod(lamp + Vector3.UP * 1.5, Vector3(0.4, 0.3, 0.4), Color(0.9, 0.8, 0.6))


func _register(at: Vector3) -> void:
	_box(at + Vector3.UP * 0.07, Vector3(0.4, 0.14, 0.36), DARK)
	_box(at + Vector3(0, 0.22, -0.06), Vector3(0.3, 0.2, 0.05), IRON)
	_box(at + Vector3(0, 0.23, -0.03), Vector3(0.25, 0.14, 0.02), Color(0.25, 0.5, 0.4))


func _cross(at: Vector3, size: float) -> void:
	var paint := Color(0.12, 0.62, 0.3)
	_box(at, Vector3(size, size * 0.34, 0.08), paint)
	_box(at, Vector3(size * 0.34, size, 0.081), paint)


func _menu_board(at: Vector3) -> void:
	_box(at, Vector3(1.5, 0.8, 0.05), WOOD)
	_box(at + Vector3(0, 0, 0.02), Vector3(1.4, 0.7, 0.04), Color(0.09, 0.12, 0.1))
	for row in 5:
		var length := _random.randf_range(0.5, 0.8)
		var height := 0.24 - row * 0.12
		_box(at + Vector3(-0.62 + length / 2.0, height, 0.045), Vector3(length, 0.03, 0.01), WHITE)
		_box(at + Vector3(0.5, height, 0.045), Vector3(0.2, 0.03, 0.01), GOLD)


func _tool_wall(at: Vector3) -> void:
	_box(at, Vector3(1.3, 1.1, 0.04), Color(0.45, 0.36, 0.25))
	for index in 4:
		var x := -0.48 + index * 0.32
		var grip := at + Vector3(x, 0.24, 0.05)
		_box(grip, Vector3(0.04, 0.34, 0.03), BRIGHT[index])
		_box(grip + Vector3.UP * 0.18, Vector3(0.18, 0.07, 0.05), STEEL)
		var key := at + Vector3(x, -0.28, 0.05)
		_box(key, Vector3(0.04, 0.32, 0.02), STEEL)
		_rod(
			key + Vector3.UP * 0.17, Vector3(0.1, 0.02, 0.1), STEEL, Basis(Vector3.RIGHT, PI / 2.0)
		)


func _fishing_rod(at: Vector3) -> void:
	var tilt := Basis(Vector3.RIGHT, -0.05)
	_rod(at + Vector3.UP * 1.1, Vector3(0.018, 2.2, 0.018), _bright(), tilt)
	_rod(at + Vector3.UP * 0.25, Vector3(0.04, 0.4, 0.04), DARK, tilt)
	_rod(
		at + Vector3(0, 0.5, 0.05), Vector3(0.09, 0.05, 0.09), STEEL, Basis(Vector3.BACK, PI / 2.0)
	)


## A ring for whoever falls in the water, on the wall.
func _ring_buoy(at: Vector3) -> void:
	for index in 12:
		var angle := index * TAU / 12.0
		var out := Vector3(cos(angle), sin(angle), 0) * 0.26
		var paint := BRIGHT[0] if index % 3 == 0 else WHITE
		_ball(at + out, Vector3(0.16, 0.16, 0.1), paint)
