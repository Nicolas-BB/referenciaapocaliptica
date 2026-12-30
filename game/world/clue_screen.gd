class_name ClueScreen
extends MeshInstance3D
## The picture on a computer screen that tells where one of the things of Fabiano is (N297-A,
## N351-A). It is put over the screen of a monitor, in any map, and is dark until the
## [KeepsakeBox] has something to show.

const GROUP := &"clue_screens"

## Which of the things of the match it tells of, from 0 to KeepsakeRules.COUNT - 1.
@export var order := 0


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	visible = false


## On every PC. With null, the screen is as it was.
func show_picture(picture: Texture2D) -> void:
	visible = picture != null
	if not visible:
		return
	var glass := StandardMaterial3D.new()
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.albedo_texture = picture
	material_override = glass
