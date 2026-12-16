extends Node
## The options of this PC (RF-44): the only place that keeps them. Whoever depends on one reads
## it here and listens to [signal changed], so a change counts at once (Y13-A).
## An autoload, like WindowMode. They are kept in the same file as the name and the last IP.

signal changed

const SETTINGS_PATH := "user://settings.cfg"
const SECTION := "options"
const KEYS_SECTION := "keys"

var sensitivity := OptionsRules.DEFAULT_SENSITIVITY:
	set(value):
		sensitivity = OptionsRules.clean_sensitivity(value)
		changed.emit()
## Degrees, vertical, standing or walking: running widens it, and aiming narrows it.
var fov := OptionsRules.DEFAULT_FOV:
	set(value):
		fov = OptionsRules.clean_fov(value)
		changed.emit()
## Off, no light casts shadows, and each zombie has a dark stain on the floor (X111-A).
var shadows := OptionsRules.DEFAULT_SHADOWS:
	set(value):
		shadows = value
		changed.emit()
## Off, there is no lightning, and no lamp fails (X114-A, X115-A).
var flashing := OptionsRules.DEFAULT_FLASHING:
	set(value):
		flashing = value
		changed.emit()

## The code of the key of each line of the keys screen (KeyRules), and its name for the texts.
var _keys: Dictionary[String, int] = {}
var _key_names: Dictionary[String, String] = {}
var _default_keys: Dictionary[String, int] = {}  # the ones of project.godot


func _ready() -> void:
	for slot: String in KeyRules.NAMES:
		var events := InputMap.action_get_events(KeyRules.action_of(slot))
		_default_keys[slot] = KeyRules.code_of(events[1 if slot == KeyRules.CROUCH_ALT else 0])
	var settings := ConfigFile.new()
	settings.load(SETTINGS_PATH)  # without a file, everything below keeps its default
	var saved_keys := {}
	if settings.has_section(KEYS_SECTION):
		for slot in settings.get_section_keys(KEYS_SECTION):
			saved_keys[slot] = settings.get_value(KEYS_SECTION, slot)
	_use_keys(KeyRules.with_changes(_default_keys, saved_keys))
	sensitivity = OptionsRules.clean_sensitivity(
		settings.get_value(SECTION, "sensitivity", sensitivity)
	)
	fov = OptionsRules.clean_fov(settings.get_value(SECTION, "fov", fov))
	shadows = OptionsRules.clean_switch(settings.get_value(SECTION, "shadows", shadows), shadows)
	flashing = OptionsRules.clean_switch(
		settings.get_value(SECTION, "flashing", flashing), flashing
	)


func restore_defaults() -> void:
	sensitivity = OptionsRules.DEFAULT_SENSITIVITY
	fov = OptionsRules.DEFAULT_FOV
	shadows = OptionsRules.DEFAULT_SHADOWS
	flashing = OptionsRules.DEFAULT_FLASHING


## The name of the key of an action, for the texts on the screen (K24-Ok): "E".
func key_name(slot: String) -> String:
	return _key_names[slot]


## Gives the key [param code] to the line [param slot]; a key in use swaps the two (K22-A).
func change_key(slot: String, code: int) -> void:
	_use_keys(KeyRules.change(_keys, slot, code))


func restore_keys() -> void:
	_use_keys(_default_keys)


func save() -> void:
	var settings := ConfigFile.new()
	settings.load(SETTINGS_PATH)  # the name and the last IP stay in the file
	settings.set_value(SECTION, "sensitivity", sensitivity)
	settings.set_value(SECTION, "fov", fov)
	settings.set_value(SECTION, "shadows", shadows)
	settings.set_value(SECTION, "flashing", flashing)
	# Only the changed keys, so whoever never changed one follows the defaults of the game.
	for slot in _keys:
		var changed_key := _keys[slot] != _default_keys[slot]
		settings.set_value(KEYS_SECTION, slot, _keys[slot] if changed_key else null)
	settings.save(SETTINGS_PATH)


## Tells Godot the keys of every action, so the rest of the game only asks for the action.
func _use_keys(keys: Dictionary[String, int]) -> void:
	_keys = keys.duplicate()
	for slot in _keys:
		InputMap.action_erase_events(KeyRules.action_of(slot))
	for slot in _keys:
		var code := _keys[slot]
		InputMap.action_add_event(KeyRules.action_of(slot), KeyRules.event_of(code))
		# The same place has another letter on another keyboard; the dedicated server has none.
		if code > 0 and DisplayServer.get_name() != "headless":
			code = DisplayServer.keyboard_get_keycode_from_physical(code)
		_key_names[slot] = KeyRules.key_name(code)
	changed.emit()
