class_name Bunting
extends Node3D
## Strings of little flags hung across a street (W121-A), left from a party that did not happen.
## Only the looks. They move with the wind, like the leaves. One mesh for all of them.

const FLAG := Vector2(0.24, 0.3)  # m
const GAP := 0.42  # m from the middle of a flag to the next
const LOST := 0.12  # share of the flags that fell
const WIRE := 0.015  # m
const PARTS := 12  # of each string
const LOOSE := 0.25  # how much the wind moves them
const COLORS: Array[Color] = [
	Color(0.72, 0.16, 0.14),
	Color(0.84, 0.66, 0.2),
	Color(0.18, 0.4, 0.62),
	Color(0.24, 0.5, 0.28),
	Color(0.82, 0.78, 0.68),
]

## The two ends of each string, one after the other.
@export var ends: PackedVector3Array = []
@export var sag := 0.45  # m, in the middle of each string
@export var random_seed := 1


func _ready() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = random_seed
	var tool := SolidTool.new()
	for index in range(0, ends.size() - 1, 2):
		_add_string(tool, random, ends[index], ends[index + 1])
	var picture := MeshInstance3D.new()
	picture.mesh = tool.commit(StreetTree.paint())
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(picture)


## The place on a string, from 0 to 1.
func point(from: Vector3, to: Vector3, share: float) -> Vector3:
	return from.lerp(to, share) + Vector3.DOWN * sag * 4.0 * share * (1.0 - share)


func _add_string(
	tool: SolidTool, random: RandomNumberGenerator, from: Vector3, to: Vector3
) -> void:
	var dark := Color(0.1, 0.1, 0.1, 0.0)
	for part in PARTS:
		var start := point(from, to, part / float(PARTS))
		var end := point(from, to, (part + 1) / float(PARTS))
		tool.add_rod(start, end, Vector2.ONE * WIRE, dark, 3, false)
	var along := from.direction_to(to)
	var across := along.cross(Vector3.UP).normalized()
	var count := floori(from.distance_to(to) / GAP)
	for index in count:
		if random.randf() < LOST:
			continue
		var top := point(from, to, (index + 0.5) / count)
		var side := along * FLAG.x / 2.0
		var tip := top + Vector3.DOWN * FLAG.y + across * random.randf_range(-0.08, 0.08)
		var color := COLORS[index % COLORS.size()].darkened(random.randf() * 0.2)
		tool.add_triangle(top - side, top + side, tip, across, Color(color, LOOSE))
