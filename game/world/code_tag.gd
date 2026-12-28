class_name CodeTag
extends Node3D
## A tag with one number of the code of the [CodeSafe] (N279-A), in the window of a shop. Of the
## three dots under the number, the red one says its place in the code. The origin is in the middle
## of the card, which faces +Z.

const DOT_ON := Color(0.75, 0.08, 0.1)
const DOT_OFF := Color(0.78, 0.74, 0.66)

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
