class_name Spray
extends RefCounted
## Words written on a wall with a can of paint, by a hand in a hurry: each letter is a few strokes,
## and the paint runs down from some of them. Only the looks.

const WIDE := 0.62  # of each letter, for each m of its height
const SPACE := 0.26  # between two letters
const STROKE := 0.13  # of the line
const SHAKE := 0.035
const DROPS := 0.3  # how many strokes run down, from 0 to 1

## The strokes of each letter: points from the left to the right and from the ground up, 0 to 1.
## A stroke ends where the next one begins.
const LETTERS: Dictionary[String, Array] = {
	"A": [[0, 0, 0.5, 1, 1, 0], [0.2, 0.35, 0.8, 0.35]],
	"B": [[0, 0, 0, 1, 0.8, 0.85, 0.7, 0.55, 0, 0.5], [0.7, 0.55, 1, 0.25, 0.7, 0, 0, 0]],
	"C": [[1, 0.85, 0.6, 1, 0.1, 0.75, 0.1, 0.25, 0.6, 0, 1, 0.15]],
	"D": [[0, 0, 0, 1, 0.7, 0.85, 1, 0.5, 0.7, 0.1, 0, 0]],
	"E": [[1, 1, 0, 1, 0, 0, 1, 0], [0, 0.5, 0.8, 0.5]],
	"F": [[1, 1, 0, 1, 0, 0], [0, 0.5, 0.8, 0.5]],
	"G": [[1, 0.85, 0.6, 1, 0.1, 0.75, 0.1, 0.2, 0.6, 0, 1, 0.2, 1, 0.45, 0.6, 0.45]],
	"I": [[0.5, 0, 0.5, 1]],
	"L": [[0, 1, 0, 0, 0.9, 0]],
	"M": [[0, 0, 0.05, 1, 0.5, 0.4, 0.95, 1, 1, 0]],
	"N": [[0, 0, 0, 1, 1, 0, 1, 1]],
	"O": [[0.5, 1, 0.05, 0.75, 0.05, 0.25, 0.5, 0, 0.95, 0.25, 0.95, 0.75, 0.5, 1]],
	"Q":
	[[0.5, 1, 0.05, 0.75, 0.05, 0.25, 0.5, 0, 0.95, 0.25, 0.95, 0.75, 0.5, 1], [0.6, 0.3, 1, -0.1]],
	"R": [[0, 0, 0, 1, 0.85, 0.85, 0.8, 0.55, 0, 0.45, 1, 0]],
	"S": [[1, 0.9, 0.5, 1, 0.05, 0.8, 0.2, 0.55, 0.85, 0.42, 0.95, 0.15, 0.5, 0, 0, 0.12]],
	"T": [[0, 1, 1, 1], [0.5, 1, 0.5, 0]],
	"U": [[0, 1, 0.05, 0.2, 0.5, 0, 0.95, 0.2, 1, 1]],
	"V": [[0, 1, 0.5, 0, 1, 1]],
	"Ã":
	[[0, 0, 0.5, 1, 1, 0], [0.2, 0.35, 0.8, 0.35], [0.1, 1.15, 0.4, 1.28, 0.6, 1.15, 0.9, 1.28]],
	">": [[-0.4, 0.5, 1.6, 0.5], [0.9, 0.95, 1.6, 0.5, 0.9, 0.05]],
}


## m from one end of [param text] to the other, in letters of [param height] m.
static func width(text: String, height: float) -> float:
	return (text.length() * (WIDE + SPACE) - SPACE) * height


## Writes [param text] centered in [param place], whose +Z leaves the wall. Always the same way for
## the same [param random_seed].
static func write(
	tool: SolidTool, text: String, place: Transform3D, height: float, color: Color, random_seed := 1
) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = random_seed
	var start := Vector2(-width(text, height), -height) / 2.0
	for index in text.length():
		var foot := (
			start + Vector2(index * (WIDE + SPACE), random.randf_range(-0.05, 0.05)) * height
		)
		for stroke: Array in LETTERS.get(text[index], []):
			var points: Array[Vector2] = []
			for point in range(0, stroke.size(), 2):
				var shaken := Vector2(random.randf_range(-1, 1), random.randf_range(-1, 1)) * SHAKE
				var at := Vector2(stroke[point] * WIDE, stroke[point + 1]) + shaken
				points.append(foot + at * height)
			_add_stroke(tool, points, place, height, color)
			if random.randf() < DROPS:
				var low := points[random.randi() % points.size()]
				var length := height * random.randf_range(0.2, 0.6)
				_add_line(tool, low, low + Vector2.DOWN * -length, place, height * 0.03, color)


static func _add_stroke(
	tool: SolidTool, points: Array[Vector2], place: Transform3D, height: float, color: Color
) -> void:
	for index in points.size() - 1:
		var way := points[index].direction_to(points[index + 1]) * STROKE * height * 0.35
		_add_line(tool, points[index] - way, points[index + 1] + way, place, STROKE * height, color)


static func _add_line(
	tool: SolidTool, from: Vector2, to: Vector2, place: Transform3D, wide: float, color: Color
) -> void:
	var across := from.direction_to(to).orthogonal() * wide / 2.0
	var corners: Array[Vector3] = []
	for point: Vector2 in [from - across, from + across, to + across, to - across]:
		corners.append(place * Vector3(point.x, point.y, 0))
	tool.add_face(corners, place * Vector3(from.x, from.y, -1), color)
