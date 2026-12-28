class_name Shop
extends StaticBody3D
## A shop of the shopping street (W98-A), all built by code: the walls, the window, the sign and the
## awning. Some are open, and the players and the zombies go in (N287-A); the others only have the
## window. Any map may have some, side by side. The same on every PC: the draw always starts from
## [member number].
## The origin is on the floor, in the middle of the front, which faces +Z; the shop goes to -Z.

const WIDTH := 5.5  # m
const DEPTH := 6.0
const ONE_FLOOR := 4.2
const TWO_FLOORS := 6.8  # lower than OpenArea.ROOF_HEIGHT: no zombie comes out inside a shop
const CEILING := 3.1
const WALL := 0.2
const SILL := 0.45  # m from the ground to the glass
const GLASS_TOP := 2.75
const RECESS := 0.95  # m from the glass of a closed shop to the wall behind
## The door of an open one goes from here to the wall on the right.
const DOOR_SIDE := 0.35
const DOOR_TOP := 2.6
const LAYER_WORLD := 1
const LAYER_BLOCKERS := 8  # physics layer 4: only the players bump into it
## The counter of an open shop, along the wall on the right, from one corner to the other. The tag
## on that wall is over it.
const COUNTER_FROM := Vector3(1.95, 0.0, -4.7)
const COUNTER_TO := Vector3(2.55, 1.0, -2.5)
const WITH_MANNEQUINS: Array[ShopGoods.Kind] = [ShopGoods.Kind.CLOTHES, ShopGoods.Kind.SPORTS]

const FRAME := Color(0.13, 0.12, 0.14)
const FLOOR := Color(0.42, 0.38, 0.34)
const SHELF := Color(0.42, 0.38, 0.36)
const SKIN := Color(0.82, 0.79, 0.74)
const CLOTHES: Array[Color] = [
	Color(0.65, 0.15, 0.2), Color(0.15, 0.3, 0.5), Color(0.75, 0.6, 0.25), Color(0.25, 0.4, 0.3)
]
const TAG_SCENE := preload("res://game/world/code_tag.tscn")
const TAG_PLACES := 5  # in every shop, for a tag of the [CodeSafe] or a common price
const NO_PRICE := 0.3  # share of the places left empty
const PRICE_RANGE := 22.0  # m from the camera

## What is written on the front: the kind of shop and, below it, a made-up name (W108-A).
@export_multiline var title := "MODA"
## Of the walls and of the sign.
@export var color := Color(0.6, 0.55, 0.5)
@export var sign_color := Color(0.5, 0.2, 0.35)
## True to go in.
@export var is_open := false
@export var floors := 1
## What it sells (X273-A).
@export var kind := ShopGoods.Kind.CLOTHES
@export var number := 1

var _art := BlockArt.new()
var _prices: Array[CodeTag] = []
var _random := RandomNumberGenerator.new()
var _goods := ShopGoods.new(_random)

@onready var _name: Label3D = $Name
@onready var _light: OmniLight3D = $Light


func _ready() -> void:
	_random.seed = number * 7919
	_name.text = title
	_light.visible = is_open
	if is_open:
		_build_open()
	else:
		_build_closed()
	_build_front()
	_build_back()
	if kind in WITH_MANNEQUINS:
		_add_mannequins()
	_fill_window()
	_goods.hang_outside(kind)
	_art.build()
	add_child(_art)
	_goods.name = "Goods"
	add_child(_goods)
	_add_prices()


## Where a tag may be, in the space of the shop: in the window, and inside the open ones.
func tag_place(index: int) -> Transform3D:
	var glass := -0.14 if is_open else -0.12
	match index:
		0:
			return Transform3D(Basis.IDENTITY, Vector3(-2.3, SILL + 0.17, glass))
		1:
			return Transform3D(Basis.IDENTITY, Vector3(-1.3, 2.45, glass))
	if not is_open:
		var x: float = [0.0, 1.5, 2.3][index - 2]
		return Transform3D(Basis.IDENTITY, Vector3(x, 2.45 if index == 3 else SILL + 0.17, glass))
	var side := WIDTH / 2.0 - WALL - 0.02
	match index:
		2:
			return Transform3D(Basis.IDENTITY, Vector3(-2.0, 1.75, -DEPTH + WALL + 0.02))
		3:
			return Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(side, 1.5, -3.6))
		_:
			return Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(-1.98, 1.07, -2.6))


## Takes the common price of [param places] away, for the tags of a code, and puts the others back.
func leave_free(places: PackedInt32Array) -> void:
	for index in _prices.size():
		if _prices[index] != null:
			_prices[index].visible = not places.has(index)


## Solid but for the window: the shop is only its front.
func _build_closed() -> void:
	var height := _height()
	var half := WIDTH / 2.0
	_add_collision(Vector3(-half, 0, -DEPTH), Vector3(half, height, 0))
	_add_cover(Vector3(-half, 0, -DEPTH), Vector3(half, height, -RECESS))
	_add_block(Vector3(-half, 0, -DEPTH), Vector3(half, height, -RECESS), color)
	_add_block(Vector3(-half, 0, -RECESS), Vector3(half, SILL, 0), FRAME)
	_add_block(Vector3(-half, GLASS_TOP, -RECESS), Vector3(half, height, 0), color)
	for side: float in [-1.0, 1.0]:
		var edge := side * (half - 0.06)
		_add_block(Vector3(edge - 0.06, SILL, -RECESS), Vector3(edge + 0.06, GLASS_TOP, 0), FRAME)
		_add_block(
			Vector3(side * 0.92 - 0.03, SILL, -0.06),
			Vector3(side * 0.92 + 0.03, GLASS_TOP, 0),
			FRAME
		)
	var back := Vector3(half - 0.12, GLASS_TOP, -RECESS + 0.03)
	_add_block(Vector3(-half + 0.12, SILL, -RECESS), back, sign_color.lerp(Color.WHITE, 0.45))
	_add_glass(-half + 0.12, half - 0.12)
	_add_strip(Vector3(0, GLASS_TOP - 0.04, -0.6), WIDTH - 0.4)


## Four walls, a roof, and a front with a door beside the window.
func _build_open() -> void:
	var height := _height()
	var half := WIDTH / 2.0
	var inside := color.lerp(Color.WHITE, 0.25)
	for side: float in [-1.0, 1.0]:
		var edge := side * (half - WALL / 2.0)
		var from := Vector3(edge - WALL / 2.0, 0, -DEPTH)
		_add_solid(from, Vector3(edge + WALL / 2.0, CEILING, 0), inside)
	_add_solid(Vector3(-half, 0, -DEPTH), Vector3(half, CEILING, -DEPTH + WALL), inside)
	_add_solid(Vector3(-half, CEILING, -DEPTH), Vector3(half, height, 0), color)
	_add_block(Vector3(-half, 0, -DEPTH), Vector3(half, 0.02, 0), FLOOR)
	var left := -half + WALL
	_add_collision(Vector3(left, 0, -WALL), Vector3(DOOR_SIDE, CEILING, 0))
	_add_block(Vector3(left, 0, -0.55), Vector3(DOOR_SIDE, SILL, 0), FRAME)
	_add_block(Vector3(left, GLASS_TOP, -WALL), Vector3(DOOR_SIDE, CEILING, 0), color)
	_add_block(Vector3(DOOR_SIDE - 0.1, 0, -WALL), Vector3(DOOR_SIDE, CEILING, 0), FRAME)
	var lintel := Vector3(half - WALL, CEILING, 0)
	_add_solid(Vector3(DOOR_SIDE, DOOR_TOP, -WALL), lintel, color, false)
	_add_glass(left, DOOR_SIDE - 0.1)
	_add_strip(Vector3(0, CEILING - 0.05, -2.8), 3.0)
	_furnish(left)


## The sides and the back, for the shops at the end of a row: a dark strip by the ground, a door, a
## window and the box of the air conditioner.
func _build_back() -> void:
	var half := WIDTH / 2.0
	var back := -DEPTH
	var from := Vector3(-half - 0.02, 0, back - 0.02)
	_add_block(from, Vector3(-half, 0.5, -0.05), color.darkened(0.5))
	_add_block(Vector3(half, 0, from.z), Vector3(half + 0.02, 0.5, -0.05), color.darkened(0.5))
	_add_block(from, Vector3(half + 0.02, 0.5, back), color.darkened(0.5))
	_add_block(Vector3(-1.9, 0, back - 0.05), Vector3(-0.9, 2.1, back), FRAME.lightened(0.15))
	_add_block(Vector3(0.6, 1.7, back - 0.04), Vector3(1.8, 2.3, back), FRAME)
	_add_block(Vector3(0.7, 2.7, back - 0.35), Vector3(1.6, 3.3, back), Color(0.62, 0.62, 0.6))
	_add_block(Vector3(0.78, 2.78, back - 0.37), Vector3(1.3, 3.22, back), FRAME)


## The sign, the awning and, over a second floor, its windows.
func _build_front() -> void:
	var height := _height()
	var half := WIDTH / 2.0
	_add_block(Vector3(-half + 0.1, 3.2, 0), Vector3(half - 0.1, 3.95, 0.1), sign_color)
	var tilt := Basis(Vector3.RIGHT, 0.32)
	for index in 6:
		var x := (index - 2.5) * (WIDTH - 0.3) / 6.0
		var stripe := sign_color if index % 2 == 0 else Color(0.8, 0.77, 0.7)
		var size := Vector3((WIDTH - 0.3) / 6.0, 0.05, 1.1)
		_art.add(Vector3(x, 2.92, 0.5), size, stripe.darkened(0.1), tilt)
	_add_block(Vector3(-half, height, -0.4), Vector3(half, height + 0.18, 0.08), FRAME)
	if floors < 2:
		return
	for index in 3:
		var x := (index - 1) * WIDTH / 3.2
		_add_block(Vector3(x - 0.55, 4.7, 0), Vector3(x + 0.55, 6.2, 0.05), FRAME)
		var pane := Color(0.1, 0.13, 0.17)
		_add_block(Vector3(x - 0.47, 4.78, 0), Vector3(x + 0.47, 6.12, 0.07), pane)


func _height() -> float:
	return ONE_FLOOR if floors < 2 else TWO_FLOORS


## Three places in the window, one of them empty: somebody came before.
func _add_mannequins() -> void:
	var places: Array[float] = [-1.8, 0.0, 1.8]
	if is_open:
		places = [-1.9, -0.6]
	var missing := _random.randi_range(0, 2)
	var bodies: Array[Transform3D] = []
	for index in places.size():
		if index == missing:
			continue
		var turn := Basis(Vector3.UP, _random.randf_range(-0.6, 0.6))
		var feet := Vector3(places[index], SILL, -0.32 if is_open else -0.55)
		bodies.append(Transform3D(turn, feet))
		var cloth := CLOTHES[_random.randi_range(0, CLOTHES.size() - 1)]
		_art.add(feet + Vector3.UP * 1.18, Vector3(0.4, 0.56, 0.37), cloth, turn)
		if _random.randf() < 0.5:
			_art.add(feet + Vector3.UP * 0.72, Vector3(0.44, 0.45, 0.4), cloth.darkened(0.3), turn)
	var all := MultiMesh.new()
	all.transform_format = MultiMesh.TRANSFORM_3D
	all.mesh = _mannequin()
	all.instance_count = bodies.size()
	for index in bodies.size():
		all.set_instance_transform(index, bodies[index])
	var picture := MultiMeshInstance3D.new()
	picture.multimesh = all
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(picture)


func _fill_window() -> void:
	var from := -WIDTH / 2.0 + 0.25
	var to := DOOR_SIDE - 0.15 if is_open else -from
	_goods.fill_window(kind, from, to, -0.38 if is_open else -0.62, SILL)


## A shelf along the wall on the left, behind the window, and the counter on the right.
func _furnish(left: float) -> void:
	var from := Vector3(left, 0, -4.6)
	var to := Vector3(left + 0.5, 1.9, -1.4)
	_add_collision(from, to)
	_add_block(from, Vector3(left + 0.05, 1.9, to.z), SHELF)
	var heights: Array[float] = [0.15, 0.7, 1.25]
	for height in heights:
		_add_block(Vector3(from.x, height - 0.05, from.z), Vector3(to.x, height, to.z), SHELF)
	_add_collision(COUNTER_FROM, COUNTER_TO)
	_add_block(COUNTER_FROM, COUNTER_TO - Vector3.UP * 0.05, sign_color.darkened(0.25))
	var edge := Vector3(COUNTER_FROM.x - 0.05, COUNTER_TO.y - 0.05, COUNTER_FROM.z - 0.05)
	_add_block(edge, COUNTER_TO + Vector3.BACK * 0.05, SHELF)
	_block_the_top()
	var shelf := Vector3(left + 0.28, 0, (from.z + to.z) / 2.0)
	var counter := (COUNTER_FROM + COUNTER_TO) / 2.0
	counter.y = COUNTER_TO.y
	_goods.furnish(kind, shelf, to.z - from.z, heights, counter)


## Nobody stands on the counter, out of the reach of the zombies. The shots go through.
func _block_the_top() -> void:
	var box := BoxShape3D.new()
	box.size = Vector3(COUNTER_TO.x - COUNTER_FROM.x, 2.0, COUNTER_TO.z - COUNTER_FROM.z)
	var shape := CollisionShape3D.new()
	shape.shape = box
	var body := StaticBody3D.new()
	body.collision_layer = LAYER_BLOCKERS
	body.collision_mask = 0
	body.position = (COUNTER_FROM + COUNTER_TO) / 2.0 + Vector3.UP * 1.5
	body.add_child(shape)
	add_child(body)


## Common prices, so that the tags of the code do not stand out (N289-A).
func _add_prices() -> void:
	for index in TAG_PLACES:
		if _random.randf() < NO_PRICE:
			_prices.append(null)
			continue
		var tag := TAG_SCENE.instantiate() as CodeTag
		add_child(tag)
		tag.transform = tag_place(index)
		tag.show_price(_random.randi_range(1, 19) * 10 - 1)
		tag.draw_within(PRICE_RANGE)
		_prices.append(tag)


## A box from one corner to the other, seen, hit and hiding what is behind it.
func _add_solid(from: Vector3, to: Vector3, paint: Color, covers := true) -> void:
	_add_block(from, to, paint)
	_add_collision(from, to)
	if covers:
		_add_cover(from, to)


func _add_block(from: Vector3, to: Vector3, paint: Color) -> void:
	_art.add((from + to) / 2.0, to - from, paint)


func _add_collision(from: Vector3, to: Vector3) -> void:
	var box := BoxShape3D.new()
	box.size = to - from
	var shape := CollisionShape3D.new()
	shape.shape = box
	shape.position = (from + to) / 2.0
	add_child(shape)


## Whatever is behind the box is not drawn, to spare the weak PCs (see [WallCover]).
func _add_cover(from: Vector3, to: Vector3) -> void:
	var box := BoxOccluder3D.new()
	box.size = to - from
	var cover := OccluderInstance3D.new()
	cover.occluder = box
	cover.position = (from + to) / 2.0
	add_child(cover)


func _add_glass(from: float, to: float) -> void:
	var pane := $Glass as MeshInstance3D
	pane.position = Vector3((from + to) / 2.0, (SILL + GLASS_TOP) / 2.0, -0.03)
	pane.scale = Vector3(to - from, GLASS_TOP - SILL, 1.0)


func _add_strip(place: Vector3, length: float) -> void:
	var strip := $Strip as MeshInstance3D
	strip.position = place
	strip.scale = Vector3(length, 1.0, 1.0)


## The bare body, with no face, in one piece. The feet are on the origin.
static func _mannequin() -> ArrayMesh:
	var tool := SurfaceTool.new()
	var base := CylinderMesh.new()
	base.top_radius = 0.2
	base.bottom_radius = 0.2
	base.height = 0.03
	base.radial_segments = 12
	base.rings = 1
	tool.append_from(base, 0, Transform3D(Basis.IDENTITY, Vector3.UP * 0.015))
	for side: float in [-1.0, 1.0]:
		var leg := Vector3(side * 0.09, 0.5, 0)
		tool.append_from(_limb(0.075, 0.98), 0, Transform3D(Basis.IDENTITY, leg))
		var lean := Basis(Vector3.BACK, side * 0.12)
		var arm := Vector3(side * 0.27, 1.1, 0)
		tool.append_from(_limb(0.05, 0.75), 0, Transform3D(lean, arm))
	tool.append_from(_limb(0.17, 0.66), 0, Transform3D(Basis.IDENTITY, Vector3.UP * 1.17))
	tool.append_from(_limb(0.055, 0.3), 0, Transform3D(Basis.IDENTITY, Vector3.UP * 1.5))
	tool.append_from(_limb(0.1, 0.27), 0, Transform3D(Basis.IDENTITY, Vector3.UP * 1.68))
	var material := StandardMaterial3D.new()
	material.albedo_color = SKIN
	material.roughness = 0.4
	tool.set_material(material)
	return tool.commit()


static func _limb(radius: float, height: float) -> CapsuleMesh:
	var limb := CapsuleMesh.new()
	limb.radius = radius
	limb.height = height
	limb.radial_segments = 8
	limb.rings = 2
	return limb
