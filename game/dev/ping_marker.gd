extends MeshInstance3D
## A ping on the map (PES-45): a ball with the number and the start of the text over it. It shows
## through the walls, so no ping gets lost.

const COLOR := Color(1.0, 0.85, 0.2)
const AIMED_COLOR := Color(0.3, 1.0, 0.4)

@onready var _label: Label3D = $Label


func _ready() -> void:
	material_override = material_override.duplicate()  # each ball has a color of its own
	set_aimed(false)


func set_text(text: String) -> void:
	_label.text = text


func set_aimed(aimed: bool) -> void:
	var color := AIMED_COLOR if aimed else COLOR
	(material_override as StandardMaterial3D).albedo_color = color
	_label.modulate = color
