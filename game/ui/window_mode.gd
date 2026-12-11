extends Node
## Full screen and Alt+Enter on every screen, the menu included (U3-A, J1-B, Z1-Ok).
## An autoload: Godot loads it when the game opens and it stays alive the whole time.


func _ready() -> void:
	# Full screen only in the exported .exe; run from the editor, it stays a window.
	if not OS.has_feature("editor"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


# _input instead of _unhandled_input: a focused text field would swallow the Enter key.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_fullscreen"):
		_toggle_fullscreen()
		get_viewport().set_input_as_handled()


func _toggle_fullscreen() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
