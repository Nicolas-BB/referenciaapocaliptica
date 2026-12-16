extends CanvasLayer
## The screen of the build mode (PES-42): the crosshair, the piece under it, the messages, the
## keys, and the list of pieces that opens with Tab.

signal picked(index: int)

const MESSAGE_TIME := 5.0  # s

var _message_left := 0.0

@onready var _tools: Control = $Tools
@onready var _piece: Label = $Tools/Piece
@onready var _state: Label = $Tools/State
@onready var _palette: PanelContainer = $Palette
@onready var _list: ItemList = %List
@onready var _message: Label = $Message


func _ready() -> void:
	_palette.hide()
	_message.hide()
	_list.item_clicked.connect(_on_clicked)
	_list.item_activated.connect(_pick)


func _process(delta: float) -> void:
	_message_left -= delta
	_message.visible = _message_left > 0.0


## Everything but the message, which also shows with the mode closed.
func show_tools(shown: bool) -> void:
	_tools.visible = shown


func show_piece(text: String) -> void:
	_piece.text = text


func show_state(unsaved: bool) -> void:
	_state.text = "MODO CONSTRUÇÃO" + (" · mudanças não salvas" if unsaved else "")


func tell(text: String) -> void:
	_message.text = text
	_message_left = MESSAGE_TIME


func is_palette_open() -> bool:
	return _palette.visible


func open_palette(labels: PackedStringArray) -> void:
	_list.clear()
	for label in labels:
		_list.add_item(label)
	_palette.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func close_palette() -> void:
	_palette.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_clicked(index: int, _at: Vector2, button: int) -> void:
	if button == MOUSE_BUTTON_LEFT:
		_pick(index)


func _pick(index: int) -> void:
	if not _palette.visible:
		return  # a double click sends both signals
	close_palette()
	picked.emit(index)
