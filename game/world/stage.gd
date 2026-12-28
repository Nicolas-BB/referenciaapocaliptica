extends StaticBody3D
## The stage in the middle of the shopping (X261-A), with its tower of speakers. The origin is on
## the floor, in the middle. The tower leaves no place to stand out of the reach of the zombies.

const DECK := Vector3(4.0, 0.4, 3.0)  # m
const WOOD := Color(0.36, 0.22, 0.14)
const EDGE := Color(0.85, 0.65, 0.2)
const SPEAKER := Color(0.1, 0.1, 0.11)
const CONE := Color(0.27, 0.27, 0.3)
const CAP := Color(0.7, 0.55, 0.2)


func _ready() -> void:
	var art := BlockArt.new()
	art.add(Vector3(0, DECK.y / 2.0, 0), DECK, WOOD)
	for side: float in [-1.0, 1.0]:
		var front := Vector3(0, DECK.y - 0.04, side * DECK.z / 2.0)
		art.add(front, Vector3(DECK.x + 0.06, 0.08, 0.06), EDGE)
		var flank := Vector3(side * DECK.x / 2.0, DECK.y - 0.04, 0)
		art.add(flank, Vector3(0.06, 0.08, DECK.z + 0.06), EDGE)
		# Two towers of two speakers, one over the other, that face both sides.
		for level in 2:
			var middle := Vector3(0, DECK.y + 0.55 + level * 1.1, side * 0.56)
			art.add(middle, Vector3(3.2, 1.06, 1.08), SPEAKER)
	art.add(Vector3(0, DECK.y + 2.24, 0), Vector3(3.3, 0.08, 2.3), CAP)
	art.build()
	add_child(art)
	add_child(_cones())


## The round parts of the speakers, all drawn at once.
func _cones() -> MultiMeshInstance3D:
	var disc := CylinderMesh.new()
	disc.top_radius = 0.36
	disc.bottom_radius = 0.42
	disc.height = 0.06
	disc.radial_segments = 20
	disc.rings = 1
	var material := StandardMaterial3D.new()
	material.albedo_color = CONE
	material.roughness = 0.5
	disc.material = material
	var places: Array[Transform3D] = []
	for side: float in [-1.0, 1.0]:
		for level in 2:
			var height := DECK.y + 0.55 + level * 1.1
			for along: float in [-1.05, 0.0, 1.05]:
				var to_side := Basis(Vector3.RIGHT, side * PI / 2.0)
				places.append(Transform3D(to_side, Vector3(along, height, side * 1.12)))
			for across: float in [-0.56, 0.56]:
				var to_end := Basis(Vector3.BACK, -side * PI / 2.0)
				places.append(Transform3D(to_end, Vector3(side * 1.62, height, across)))
	var all := MultiMesh.new()
	all.transform_format = MultiMesh.TRANSFORM_3D
	all.mesh = disc
	all.instance_count = places.size()
	for index in places.size():
		all.set_instance_transform(index, places[index])
	var cones := MultiMeshInstance3D.new()
	cones.multimesh = all
	cones.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return cones
