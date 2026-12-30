extends StaticBody3D
## The gate over the road at the entrance of the city (W106-A), like the one of Ivaiporã: two
## leaning pillars and a beam that bends up a little. The bus passes under it. The origin is on the
## ground, in the middle of the road, which goes along Z.

const HALF := 8.9  # m from the middle of the road to the middle of each pillar
const LOW := 5.9  # m from the ground to the middle of the beam, at its ends
const RISE := 0.7  # m more in the middle
const PARTS := 14
const BEAM := Vector2(1.0, 0.7)  # m, height and depth
const PAINT := Color(0.42, 0.52, 0.6)
const PILLAR := Color(0.3, 0.33, 0.38)


func _ready() -> void:
	var art := BlockArt.new()
	for index in PARTS:
		var from := _point(index / float(PARTS))
		var to := _point((index + 1.0) / PARTS)
		var turn := Basis(Vector3.BACK, (to - from).angle_to(Vector3.RIGHT) * signf(to.y - from.y))
		var size := Vector3(from.distance_to(to) + 0.08, BEAM.x, BEAM.y)
		art.add((from + to) / 2.0, size, PAINT, turn)
		art.add(
			(from + to) / 2.0 + Vector3.UP * BEAM.x / 2.0,
			size * Vector3(1, 0.12, 1.1),
			PILLAR,
			turn
		)
	for side: float in [-1.0, 1.0]:
		var lean := Basis(Vector3.BACK, side * 0.05)
		art.add(Vector3(side * HALF, 3.2, 0), Vector3(1.0, 6.6, 1.1), PILLAR, lean)
		art.add(Vector3(side * HALF, 0.3, 0), Vector3(1.8, 0.6, 1.7), PILLAR.lightened(0.15))
	art.build()
	add_child(art)


## The middle of the beam, from one end, 0, to the other, 1.
static func _point(part: float) -> Vector3:
	return Vector3(lerpf(-HALF, HALF, part), LOW + sin(part * PI) * RISE, 0)
