class_name Products
extends MultiMeshInstance3D
## The boxes or the bottles on the shelves of a shop, all drawn at once by the video card, to spare
## the weak PCs. The same on every PC: the draw always starts from [member number]. The origin is
## on the floor, in the middle of the shelf; the rows go along X, and the products have no
## collision.

const COLORS: Array[Color] = [
	Color(0.8, 0.2, 0.15),
	Color(0.9, 0.7, 0.15),
	Color(0.2, 0.45, 0.75),
	Color(0.25, 0.6, 0.3),
	Color(0.85, 0.82, 0.75),
	Color(0.75, 0.4, 0.15),
]
const MISSING := 0.25  # share of the places left empty: somebody came before

@export var length := 3.8  # m
@export var shelves: Array[float] = [0.15, 0.6, 1.05]  # m: the height of each one
@export var depths: Array[float] = [-0.25, 0.25]  # m: the Z of each row
@export var spacing := 0.24  # m between two products
@export var size := Vector3(0.19, 0.3, 0.16)
@export var bottles := false
@export var number := 1


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = number
	var places: Array[Transform3D] = []
	var colors: Array[Color] = []
	for height in shelves:
		for depth in depths:
			var color := COLORS[0]
			for index in floori(length / spacing):
				if index % 4 == 0:
					color = COLORS[rng.randi_range(0, COLORS.size() - 1)]  # side by side, the same
				var tall := rng.randf_range(0.75, 1.0)
				if rng.randf() < MISSING:
					continue
				var at := Vector3((index + 0.5) * spacing - length / 2.0, 0.0, depth)
				at.y = height + size.y * tall / 2.0
				var turn := Basis(Vector3.UP, rng.randf_range(-0.15, 0.15))
				places.append(Transform3D(turn.scaled_local(Vector3(1.0, tall, 1.0)), at))
				colors.append(color)
	var all := MultiMesh.new()
	all.transform_format = MultiMesh.TRANSFORM_3D
	all.use_colors = true
	all.mesh = _mesh()
	all.instance_count = places.size()
	for index in places.size():
		all.set_instance_transform(index, places[index])
		all.set_instance_color(index, colors[index])
	multimesh = all


func _mesh() -> Mesh:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.4
	if not bottles:
		var box := BoxMesh.new()
		box.size = size
		box.material = material
		return box
	var bottle := CylinderMesh.new()
	bottle.top_radius = size.x * 0.22
	bottle.bottom_radius = size.x * 0.42
	bottle.height = size.y
	bottle.radial_segments = 8
	bottle.rings = 1
	bottle.material = material
	return bottle
