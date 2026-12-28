class_name ShopFront
extends StaticBody3D
## The window of a shop that closed (X261-A), with mannequins or with shelves. Nobody goes in. The
## origin is on the floor, in the middle of the side that leans on the wall, and it faces +Z. The
## same on every PC: the draw always starts from [member number].

const WIDTH := 5.5  # m
const HEIGHT := 3.3
const DEPTH := 0.9
const STAND := 0.4  # m from the floor to the feet of the mannequins
const FRAME := Color(0.14, 0.13, 0.15)
const SHELF := Color(0.42, 0.38, 0.36)
const SKIN := Color(0.82, 0.79, 0.74)
const CLOTHES: Array[Color] = [
	Color(0.65, 0.15, 0.2), Color(0.15, 0.3, 0.5), Color(0.75, 0.6, 0.25), Color(0.25, 0.4, 0.3)
]
## Where a [CodeTag] fits, behind the glass: on the floor of the window or hanging from the top.
const TAG_PLACES: Array[Vector3] = [
	Vector3(-2.35, 0.58, 0.78),
	Vector3(0.0, 0.58, 0.78),
	Vector3(2.35, 0.58, 0.78),
	Vector3(-1.6, 2.3, 0.78),
	Vector3(1.6, 2.3, 0.78),
]

@export var title := "MODA"
@export var color := Color(0.5, 0.2, 0.35)
@export var mannequins := true
@export var number := 1

@onready var _name: Label3D = $Name


func _ready() -> void:
	_name.text = title
	var random := RandomNumberGenerator.new()
	random.seed = number
	var art := BlockArt.new()
	_add_frame(art)
	if mannequins:
		_add_mannequins(art, random)
	else:
		_add_shelves(art)
	art.build()
	add_child(art)


func _add_frame(art: BlockArt) -> void:
	var opening := HEIGHT - 0.7 - STAND
	var middle := STAND + opening / 2.0
	art.add(Vector3(0, middle, 0.03), Vector3(WIDTH, opening, 0.06), color.lerp(Color.WHITE, 0.45))
	art.add(Vector3(0, STAND / 2.0, DEPTH / 2.0), Vector3(WIDTH, STAND, DEPTH), FRAME)
	art.add(Vector3(0, HEIGHT - 0.35, DEPTH / 2.0), Vector3(WIDTH, 0.7, DEPTH), color)
	for side: float in [-1.0, 1.0]:
		var edge := Vector3(side * (WIDTH / 2.0 - 0.05), middle, DEPTH / 2.0)
		art.add(edge, Vector3(0.1, opening, DEPTH), FRAME)
		var bar := Vector3(side * WIDTH / 6.0, middle, DEPTH - 0.03)
		art.add(bar, Vector3(0.06, opening, 0.06), FRAME)


## Three places, one of them empty: somebody came before.
func _add_mannequins(art: BlockArt, random: RandomNumberGenerator) -> void:
	var bodies: Array[Transform3D] = []
	var missing := random.randi_range(0, 2)
	for index in 3:
		if index == missing:
			continue
		var turn := Basis(Vector3.UP, random.randf_range(-0.6, 0.6))
		var feet := Vector3((index - 1) * WIDTH / 3.0, STAND, DEPTH / 2.0)
		bodies.append(Transform3D(turn, feet))
		var cloth := CLOTHES[random.randi_range(0, CLOTHES.size() - 1)]
		art.add(feet + Vector3.UP * 1.18, Vector3(0.4, 0.56, 0.37), cloth, turn)
		if random.randf() < 0.5:
			art.add(feet + Vector3.UP * 0.72, Vector3(0.44, 0.45, 0.4), cloth.darkened(0.3), turn)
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


func _add_shelves(art: BlockArt) -> void:
	var goods := Products.new()
	goods.length = WIDTH - 0.5
	goods.shelves = [STAND, STAND + 0.65, STAND + 1.3] as Array[float]
	goods.depths = [0.4] as Array[float]
	goods.spacing = 0.3
	goods.size = Vector3(0.24, 0.36, 0.2)
	goods.number = number
	goods.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(goods)
	for height in goods.shelves:
		art.add(Vector3(0, height - 0.02, 0.35), Vector3(WIDTH - 0.2, 0.04, 0.5), SHELF)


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
