extends MeshInstance3D
## The wide colored band around the roof of the gas station (W115-A), lit from inside. The origin
## is in the middle of the roof, at the bottom of the band.

const DEPTH := 0.1  # m
## From the bottom to the top: how tall each stripe is, in m, and its color.
const STRIPES: Array[Array] = [
	[0.14, Color(0.8, 0.78, 0.72)],
	[0.09, Color(0.95, 0.68, 0.12)],
	[0.62, Color(0.74, 0.09, 0.08)],
	[0.07, Color(0.42, 0.05, 0.05)],
]

@export var size := Vector2(9.2, 14.2)  # m along X and Z
@export var lit: Material


func _ready() -> void:
	var tool := SolidTool.new()
	var from := 0.0
	for stripe in STRIPES:
		var tall: float = stripe[0]
		var middle := Vector3.UP * (from + tall / 2.0)
		for side: float in [-1.0, 1.0]:
			tool.add_box(
				middle + Vector3.RIGHT * side * size.x / 2.0,
				Vector3(DEPTH, tall, size.y + DEPTH),
				stripe[1]
			)
			tool.add_box(
				middle + Vector3.BACK * side * size.y / 2.0,
				Vector3(size.x - DEPTH, tall, DEPTH),
				stripe[1]
			)
		from += tall
	mesh = tool.commit(lit)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
