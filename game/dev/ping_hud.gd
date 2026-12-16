extends CanvasLayer
## The screen of the ping mode (PES-45): the crosshair, the piece under it, the keys, the
## messages, and the box to write the text of a ping.

const MESSAGE_TIME := 5.0  # s

var _message_left := 0.0

@onready var _tools: Control = $Tools
@onready var _piece: Label = $Tools/Piece
@onready var _state: Label = $Tools/State
@onready var _box: PanelContainer = $Box
@onready var _title: Label = %Title
@onready var _text: TextEdit = %Text
@onready var _message: Label = $Message


func _ready() -> void:
	_box.hide()
	_message.hide()


func _process(delta: float) -> void:
	_message_left -= delta
	_message.visible = _message_left > 0.0


## Everything but the message, which also shows with the mode closed.
func show_tools(shown: bool) -> void:
	_tools.visible = shown


func show_piece(text: String) -> void:
	_piece.text = text


func show_count(count: int) -> void:
	_state.text = "MODO DE PINGS · %d %s" % [count, "ping" if count == 1 else "pings"]


func tell(text: String) -> void:
	_message.text = text
	_message_left = MESSAGE_TIME


func is_writing() -> bool:
	return _box.visible


func written() -> String:
	return _text.text.strip_edges()


func open_box(title: String, text: String) -> void:
	_title.text = title
	_text.text = text
	_piece.text = ""  # it would be under the box
	_box.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_text.grab_focus()
	_text.set_caret_line(_text.get_line_count() - 1)
	_text.set_caret_column(text.length())


func close_box() -> void:
	_text.release_focus()
	_box.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
