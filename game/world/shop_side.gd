class_name ShopSide
extends Node3D
## What covers a bare wall of a shop (W121-A): a window closed by a door that rolls down, with its
## board, old posters around it and words painted by a hand in a hurry. Only the looks: it lies on
## a wall that already stops people and shots. The origin is on the ground, in the middle of the
## wall, and +Z leaves it.

const SHUTTER_TOP := 2.6  # m
const ROW := 0.13  # m of each strip of the shutter
const PROUD := 0.05  # m from the wall to the shutter
const REACH := 40.0  # m from the camera to the letters of the posters

# The alpha of a color is how much the part rusts.
const STEEL := Color(0.64, 0.66, 0.67, 0.6)
const DARK := Color(0.09, 0.1, 0.11, 0.0)
const PAPERS: Array[Color] = [
	Color(0.76, 0.72, 0.6, 0.0),
	Color(0.62, 0.2, 0.15, 0.0),
	Color(0.22, 0.4, 0.5, 0.0),
	Color(0.74, 0.58, 0.22, 0.0),
]
const INK := Color(0.07, 0.06, 0.07)
const CHALK := Color(0.9, 0.87, 0.78)
const POSTER := Vector2(0.62, 0.86)  # m

## m from one end of the wall to the other.
@export var length := 6.0
## m of the shutter; 0 for a wall with only posters.
@export var shutter := 2.6
## m from the middle of the wall to the one of the shutter.
@export var shutter_at := 0.0
## On the board over the shutter.
@export var title := "PASSA-SE\nO PONTO"
@export var board := Color(0.16, 0.3, 0.42, 0.4)
## What the posters say, one each.
@export var posters: Array[String] = []
## m from the middle of the wall to the one of each poster.
@export var poster_places: Array[float] = []
## What is painted over everything; "" is nothing.
@export var words := ""
@export var words_at := Vector2(0.0, 1.4)
@export var words_height := 0.55  # m
@export var words_color := Color(0.62, 0.06, 0.05, 0.0)
@export var random_seed := 1

var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.seed = random_seed
	var tool := SolidTool.new()
	if shutter > 0.0:
		_add_shutter(tool)
	for index in posters.size():
		_add_poster(tool, index)
	if words != "":
		var lean := Basis(Vector3.BACK, _random.randf_range(-0.05, 0.05))
		var front := PROUD + 0.05 if shutter > 0.0 else 0.02
		var place := Transform3D(lean, Vector3(words_at.x, words_at.y, front))
		Spray.write(tool, words, place, words_height, words_color, random_seed)
	var picture := MeshInstance3D.new()
	picture.mesh = tool.commit(BusLook.paint())
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(picture)


## The strips, the rails on both sides, the box where it rolls, the padlock and the board.
func _add_shutter(tool: SolidTool) -> void:
	var tilt := Basis(Vector3.RIGHT, 0.35)
	for index in floori(SHUTTER_TOP / ROW):
		var row := Vector3(shutter_at, 0.07 + index * ROW, PROUD - 0.02)
		var color := STEEL.darkened(_random.randf() * 0.12)
		tool.add_box(row, Vector3(shutter, ROW - 0.005, 0.03), color, tilt)
	for side: float in [-1.0, 1.0]:
		var rail := Vector3(shutter_at + side * (shutter / 2.0 + 0.04), SHUTTER_TOP / 2.0, 0.05)
		tool.add_box(rail, Vector3(0.1, SHUTTER_TOP, 0.1), DARK)
	var roll := Vector3(shutter_at, SHUTTER_TOP + 0.12, 0.09)
	tool.add_box(roll, Vector3(shutter + 0.26, 0.26, 0.2), STEEL.darkened(0.25))
	tool.add_box(Vector3(shutter_at, 0.16, 0.08), Vector3(0.12, 0.14, 0.05), DARK)
	var sign_place := Vector3(shutter_at, SHUTTER_TOP + 0.72, 0.05)
	tool.add_box(sign_place, Vector3(shutter + 0.2, 0.8, 0.1), board)
	_add_text(title, sign_place + Vector3.BACK * 0.056, 0.27, CHALK)


## A sheet of paper that begins to come off at one corner, with its words and a drawing below.
func _add_poster(tool: SolidTool, index: int) -> void:
	var lean := Basis(Vector3.BACK, _random.randf_range(-0.07, 0.07))
	var at := Vector3(poster_places[index], 1.55 + _random.randf_range(-0.12, 0.15), 0.012)
	var color := PAPERS[(index + random_seed) % PAPERS.size()]
	tool.add_box(at, Vector3(POSTER.x, POSTER.y, 0.012), color, lean)
	var light := color.get_luminance() > 0.4
	var ink := Color(INK if light else CHALK, 0.0)
	var drawing := at + lean * Vector3(0, -0.2, 0.01)
	if index % 2 == 0:  # a face
		tool.add_ball(drawing + Vector3.UP * 0.07, Vector3(0.17, 0.2, 0.02), ink, 10)
		tool.add_box(drawing + Vector3.DOWN * 0.11, Vector3(0.32, 0.12, 0.012), ink, lean)
	else:
		for row in 3:
			var line := drawing + lean * Vector3(0, 0.1 - row * 0.1, 0)
			tool.add_box(line, Vector3(0.44 - row * 0.07, 0.045, 0.01), ink, lean)
	var corner := at + lean * Vector3(POSTER.x / 2.0 - 0.06, -POSTER.y / 2.0 + 0.05, 0.03)
	var bent := lean * Basis(Vector3(1, 1, 0).normalized(), 0.7)
	tool.add_box(corner, Vector3(0.14, 0.14, 0.008), color.lightened(0.2), bent)
	_add_text(posters[index], at + lean * Vector3(0, 0.22, 0.01), 0.09, Color(ink, 1.0), lean)


func _add_text(
	text: String, at: Vector3, size: float, color: Color, turn := Basis.IDENTITY
) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 64
	label.pixel_size = size / 64.0
	label.line_spacing = -14.0
	label.outline_size = 0
	label.modulate = color
	label.shaded = true
	label.double_sided = false
	label.transform = Transform3D(turn, at)
	label.visibility_range_end = REACH
	add_child(label)
