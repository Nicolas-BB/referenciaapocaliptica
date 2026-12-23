class_name BusSign
extends MeshInstance3D
## The sign over the windshield of the bus: where it goes, running from the right to the left. The
## text is drawn once on a small picture, and the shader makes it run, to spare the weak PCs.

const FONT := preload("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
const SHADER := preload("res://game/world/bus_sign.gdshader")
const HEIGHT := 40  # px of the picture
const FONT_SIZE := 44
const LIFT := -7.0  # px: the capital letters fill the picture

var _picture := SubViewport.new()
var _label := Label.new()
var _paint := ShaderMaterial.new()


func _ready() -> void:
	_picture.disable_3d = true
	_picture.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_label.add_theme_font_override("font", FONT)
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_picture.add_child(_label)
	add_child(_picture)
	var size := (mesh as QuadMesh).size
	_paint.shader = SHADER
	_paint.set_shader_parameter("sign_ratio", size.x / size.y)
	_paint.set_shader_parameter("text", _picture.get_texture())
	material_override = _paint


## Puts [param text] on the sign.
func write(text: String) -> void:
	_label.text = text
	var width := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	_picture.size = Vector2i(ceili(width), HEIGHT)
	_label.position = Vector2(0.0, LIFT)
	_picture.render_target_update_mode = SubViewport.UPDATE_ONCE
	_paint.set_shader_parameter("text_ratio", width / HEIGHT)
