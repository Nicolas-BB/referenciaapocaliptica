extends Control
## The main menu: name, host, dedicated server, and join by IP (H1-A, H2-Ok, H3-A, A1-Ok).
## A layer over the match (F6-A): the match hides it when this PC enters a match.

const SETTINGS_PATH := "user://settings.cfg"

@onready var _name_field: LineEdit = %NameField
@onready var _address_field: LineEdit = %AddressField
@onready var _host_button: Button = %HostButton
@onready var _dedicated_button: Button = %DedicatedButton
@onready var _join_button: Button = %JoinButton
@onready var _quit_button: Button = %QuitButton
@onready var _message: Label = %Message


func _ready() -> void:
	_load_settings()
	_host_button.pressed.connect(_on_host_pressed)
	_dedicated_button.pressed.connect(_on_dedicated_pressed)
	_join_button.pressed.connect(_on_join_pressed)
	_quit_button.pressed.connect(get_tree().quit)
	Network.join_failed.connect(_on_join_failed)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_message.text = Network.take_message_for_menu()  # like "the server went down" (L8-A)


func _on_host_pressed() -> void:
	_save_settings()
	_message.text = Network.host(_name_field.text)


func _on_dedicated_pressed() -> void:
	_save_settings()
	_message.text = Network.host_dedicated()


func _on_join_pressed() -> void:
	_save_settings()
	var address := _address_field.text.strip_edges()
	var error := Network.join(_name_field.text, address)
	if error.is_empty():
		_set_waiting(true)
		_message.text = "Conectando a %s..." % address
	else:
		_message.text = error


func _on_join_failed(message: String) -> void:
	_set_waiting(false)
	_message.text = message


func _set_waiting(waiting: bool) -> void:
	_host_button.disabled = waiting
	_dedicated_button.disabled = waiting
	_join_button.disabled = waiting


## The name and the last IP are remembered between sessions, in Godot's data folder
## (%APPDATA%\Godot\app_userdata\Referência Apocalíptica on Windows).
func _load_settings() -> void:
	var settings := ConfigFile.new()
	if settings.load(SETTINGS_PATH) == OK:
		_name_field.text = str(settings.get_value("player", "name", ""))
		_address_field.text = str(settings.get_value("network", "last_address", ""))


func _save_settings() -> void:
	var settings := ConfigFile.new()
	settings.set_value("player", "name", _name_field.text.strip_edges())
	settings.set_value("network", "last_address", _address_field.text.strip_edges())
	settings.save(SETTINGS_PATH)
