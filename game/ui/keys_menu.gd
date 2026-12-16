class_name KeysMenu
extends Control
## The keys screen (RF-44, U13-A), opened by the options screen: one line for each action, with
## the key it has. A click on the key waits for the next key or button of the mouse, and that
## one counts at once (Y13-A).

signal closed

const WAITING_TEXT := "Aperte uma tecla..."

## The line waiting for a key; empty when none is.
var _waiting := ""
var _buttons: Dictionary[String, Button] = {}

@onready var _lines: GridContainer = %Lines
@onready var _restore_button: Button = %RestoreButton
@onready var _back_button: Button = %BackButton


func _ready() -> void:
	hide()
	for slot: String in KeyRules.NAMES:
		_add_line(slot)
	_show_keys()
	_restore_button.pressed.connect(Options.restore_keys)
	_back_button.pressed.connect(close)
	Options.changed.connect(_show_keys)


# _input instead of _unhandled_input: the buttons would swallow the click, Enter and Space.
func _input(event: InputEvent) -> void:
	if _waiting.is_empty() or not (event is InputEventKey or event is InputEventMouseButton):
		return
	get_viewport().set_input_as_handled()
	if not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed("open_menu"):
		_wait_for("")
		return
	var code := KeyRules.code_of(event)
	if code == KeyRules.NONE:
		return  # a key that may not be used: keeps waiting
	var slot := _waiting
	_waiting = ""
	Options.change_key(slot, code)


## Esc goes back one step: to the options screen.
func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("open_menu"):
		close()
		get_viewport().set_input_as_handled()


func open() -> void:
	show()


func close() -> void:
	_wait_for("")
	hide()
	Options.save()
	closed.emit()


func _add_line(slot: String) -> void:
	var label := Label.new()
	label.text = KeyRules.NAMES[slot]
	label.custom_minimum_size.x = 180
	_lines.add_child(label)
	var button := Button.new()
	button.custom_minimum_size.x = 170
	button.pressed.connect(_wait_for.bind(slot))
	_lines.add_child(button)
	_buttons[slot] = button


func _wait_for(slot: String) -> void:
	_waiting = slot
	_show_keys()


func _show_keys() -> void:
	for slot in _buttons:
		_buttons[slot].text = WAITING_TEXT if slot == _waiting else Options.key_name(slot)
