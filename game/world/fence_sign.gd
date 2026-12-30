class_name FenceSign
extends MeshInstance3D
## A small metal sign to hang on a fence or on a wall (W118-A). The origin is in the middle of its
## back, and the front is +Z.

const WHITE := Color(0.84, 0.84, 0.8, 0.4)  # the alpha is how much it rusts

@export_multiline var text := "ÁREA RESTRITA"
@export var size := Vector2(0.9, 0.55)  # m
@export var band := Color(0.7, 0.09, 0.07, 0.3)


func _ready() -> void:
	var tool := SolidTool.new()
	tool.add_box(Vector3.BACK * 0.01, Vector3(size.x, size.y, 0.02), WHITE)
	for side: float in [-1.0, 1.0]:
		var edge := Vector3(0, side * (size.y / 2.0 - 0.035), 0.013)
		tool.add_box(edge, Vector3(size.x, 0.07, 0.02), band)
	mesh = tool.commit(BusLook.paint())
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var label := Label3D.new()
	label.text = text
	label.font_size = 56
	label.pixel_size = 0.0017
	label.outline_size = 0
	label.modulate = Color(0.06, 0.06, 0.07)
	label.shaded = true
	label.double_sided = false
	label.position.z = 0.03
	add_child(label)
