class_name MainMenu
extends Control
## The main menu: name, character, host, dedicated server, join by IP, and the options (H1-A,
## H2-Ok, H3-A, A1-Ok, U8-A, U12-A). A layer over the match (F6-A): the match hides it when
## this PC enters a match.
## The dedicated server has no player of its own, so it ignores the character (U10-A).
## Behind it, the office of the MenuBackdrop (X133-C).

## The player picked another character: the office behind the menu shows it (X134-A).
signal character_changed(character: int)

@onready var _side: Control = $Side  # the column of the menu, on the left (X132-A)
@onready var _options_menu: OptionsMenu = %OptionsMenu
@onready var _options_button: Button = %OptionsButton
@onready var _name_field: LineEdit = %NameField
@onready var _character_field: OptionButton = %CharacterField
@onready var _class_name: Label = %ClassName  # and its two advantages, below it (H58-A)
@onready var _class_perks: Label = %ClassPerks
@onready var _address_field: LineEdit = %AddressField
@onready var _host_button: Button = %HostButton
@onready var _dedicated_button: Button = %DedicatedButton
@onready var _join_button: Button = %JoinButton
@onready var _quit_button: Button = %QuitButton
@onready var _message: Label = %Message


func _ready() -> void:
	for character_name in PlayerRules.CHARACTERS:
		_character_field.add_item(character_name)
	_character_field.select(PlayerRules.DEFAULT_CHARACTER)
	_load_settings()
	_show_class(_character_field.selected)
	_character_field.item_selected.connect(_show_class)
	_host_button.pressed.connect(_on_host_pressed)
	_dedicated_button.pressed.connect(_on_dedicated_pressed)
	_join_button.pressed.connect(_on_join_pressed)
	_character_field.item_selected.connect(character_changed.emit)
	_options_button.pressed.connect(_side.hide)
	_options_button.pressed.connect(_options_menu.open)
	_options_menu.closed.connect(_side.show)
	_options_menu.closed.connect(func() -> void: _show_class(character()))  # the key may change
	_quit_button.pressed.connect(get_tree().quit)
	Network.join_failed.connect(_on_join_failed)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_message.text = Network.take_message_for_menu()  # like "the server went down" (L8-A)


## The character picked in the menu, an index of [constant PlayerRules.CHARACTERS].
func character() -> int:
	return _character_field.selected


## The class of [param picked], the character in the list, right below it (H58-A), with its skill in
## a third line. The line is there even with no skill, or the buttons would jump.
func _show_class(picked: int) -> void:
	_class_name.text = "Classe: %s" % ClassRules.NAMES[picked]
	var skill := ClassRules.SKILLS[picked]
	if not skill.is_empty():
		skill = "%s: %s" % [Options.key_name("use_skill"), skill]
	_class_perks.text = "%s\n%s" % [ClassRules.PERKS[picked], skill]


func _on_host_pressed() -> void:
	_save_settings()
	_message.text = Network.host(_name_field.text, _character_field.selected)


func _on_dedicated_pressed() -> void:
	_save_settings()
	_message.text = Network.host_dedicated()


func _on_join_pressed() -> void:
	_save_settings()
	var address := _address_field.text.strip_edges()
	var error := Network.join(_name_field.text, _character_field.selected, address)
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


## The name, the character (U8-A) and the last IP are remembered between sessions, in
## Godot's data folder (%APPDATA%\Godot\app_userdata\Referência Apocalíptica on Windows).
## A character that is no longer in the list goes back to Bia (L23-A).
func _load_settings() -> void:
	var settings := ConfigFile.new()
	if settings.load(Options.SETTINGS_PATH) == OK:
		_name_field.text = str(settings.get_value("player", "name", ""))
		var character := int(
			settings.get_value("player", "character", PlayerRules.DEFAULT_CHARACTER)
		)
		_character_field.select(PlayerRules.clean_character(character))
		_address_field.text = str(settings.get_value("network", "last_address", ""))


func _save_settings() -> void:
	var settings := ConfigFile.new()
	settings.load(Options.SETTINGS_PATH)  # the options stay in the file
	settings.set_value("player", "name", _name_field.text.strip_edges())
	settings.set_value("player", "character", _character_field.selected)
	settings.set_value("network", "last_address", _address_field.text.strip_edges())
	settings.save(Options.SETTINGS_PATH)
