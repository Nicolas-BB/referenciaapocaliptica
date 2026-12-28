class_name CodeTag
extends Node3D
## A tag in the window of a [Shop]: a common price, or one number of the code of the [CodeSafe]
## (N279-A). Only the tags of the code have three dots under the number, and the red one says its
## place in the code. The origin is in the middle of the card, which faces +Z.

const DOT_ON := Color(0.75, 0.08, 0.1)
const DOT_OFF := Color(0.78, 0.74, 0.66)
const PRICE_SIZE := 52

@onready var _number: Label3D = $Number
@onready var _dots: Node3D = $Dots


## Shows [param digit], the number [param place] of the code, from 0.
func show_digit(digit: int, place: int) -> void:
	_number.text = str(digit)
	for index in _dots.get_child_count():
		var paint := StandardMaterial3D.new()
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.albedo_color = DOT_ON if index == place else DOT_OFF
		(_dots.get_child(index) as MeshInstance3D).material_override = paint


## A common price, in reais.
func show_price(price: int) -> void:
	_number.text = "R$\n%d" % price
	_number.font_size = PRICE_SIZE
	_number.position.y = 0.0
	_dots.visible = false


## Not drawn from farther than [param reach] m, to spare the weak PCs.
func draw_within(reach: float) -> void:
	for piece: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		piece.visibility_range_end = reach
