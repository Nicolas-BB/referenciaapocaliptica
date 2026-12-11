extends Control
## The Esc menu during the match: Voltar and Sair para o menu, over the darkened game
## (U5-Ok). The game does not pause, because the others keep playing (U4-Ok).
## While it is open the mouse is free, and the player ignores keys and mouse (U6-Ok).

## The match turns it on when this PC enters a match with a player of its own.
var enabled := false

@onready var _back_button: Button = %BackButton
@onready var _leave_button: Button = %LeaveButton
@onready var _host_warning: Label = %HostWarning


func _ready() -> void:
	hide()
	Player.controls_enabled = true  # leaving the match with the menu open reloads it closed
	_back_button.pressed.connect(close)
	_leave_button.pressed.connect(_on_leave_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if enabled and event.is_action_pressed("open_menu"):
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()


func open() -> void:
	_host_warning.visible = multiplayer.is_server()  # only the host closes the match (U7-A)
	show()
	Player.controls_enabled = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Back to the game: the mouse is caught again and the player obeys the keys.
func close() -> void:
	hide()
	Player.controls_enabled = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_leave_pressed() -> void:
	Network.leave_match()
