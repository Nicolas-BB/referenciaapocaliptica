extends CanvasLayer
## The frames per second in the top left corner, under the IP of the host: F3 shows and hides
## it on every screen, the menu included (F27-A). It serves to test the weak PCs (RNF-01), so
## it also works in the exported .exe. An autoload, like WindowMode. It starts hidden.

@onready var _label: Label = $Label


func _ready() -> void:
	hide()


# _input instead of _unhandled_input, so it works while typing in a text field, like Alt+Enter.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_fps"):
		visible = not visible
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if visible:
		_label.text = "%d FPS" % Engine.get_frames_per_second()
