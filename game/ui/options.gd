extends Node
## The options of this PC (RF-44): the only place that keeps them. Whoever depends on one reads
## it here and listens to [signal changed], so a change counts at once (Y13-A).
## An autoload, like WindowMode. They are kept in the same file as the name and the last IP.

signal changed

const SETTINGS_PATH := "user://settings.cfg"
const SECTION := "options"
const KEYS_SECTION := "keys"
## The buses of default_bus_layout.tres: every sound plays on one of them.
const EFFECTS_BUS := &"Effects"
const MUSIC_BUS := &"Music"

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
## Off, there is no lightning, no lamp fails and no gun shows its flash (X114-A, X115-A, X287-A).
var flashing := OptionsRules.DEFAULT_FLASHING:
	set(value):
		flashing = value
		changed.emit()
## Off, the camera does not sway with the steps nor tilt in the slide (N114-A).
var camera_sway := OptionsRules.DEFAULT_CAMERA_SWAY:
	set(value):
		camera_sway = value
		changed.emit()
## Whether this PC wants the strong word in the charge of the Deploy (X210-A). Hidden and with no
## effect while only the light word is recorded (X289-Ok).
var strong_word := OptionsRules.DEFAULT_STRONG_WORD:
	set(value):
		strong_word = value
		changed.emit()
## %, of the bus of the sounds of the game (F29-B, F30-A). Each change goes to the bus at once;
## _ready sets both, saved or not.
var effects_volume := OptionsRules.DEFAULT_EFFECTS:
	set(value):
		effects_volume = OptionsRules.clean_volume(value, OptionsRules.DEFAULT_EFFECTS)
		_set_bus_volume(EFFECTS_BUS, effects_volume)
		changed.emit()
## %, of the bus of the music.
var music_volume := OptionsRules.DEFAULT_MUSIC:
	set(value):
		music_volume = OptionsRules.clean_volume(value, OptionsRules.DEFAULT_MUSIC)
		_set_bus_volume(MUSIC_BUS, music_volume)
		changed.emit()
## %, of the pixels of the 3D on each side; the texts of the screen stay sharp (X316-Ok).
var render_scale := OptionsRules.MAX_RENDER_SCALE:
	set(value):
		render_scale = OptionsRules.clean_render_scale(value)
		_apply_to_screen()
		changed.emit()
## Off, the lights do not glow and the colors are not adjusted.
var color_effects := OptionsRules.DEFAULT_COLOR_EFFECTS:
	set(value):
		color_effects = value
		changed.emit()
## Off, there are fewer plants of corn, fewer drops of rain and no leaves in the wind.
var details := OptionsRules.DEFAULT_DETAILS:
	set(value):
		details = value
		changed.emit()
## On, each picture waits for the monitor.
var vsync := OptionsRules.DEFAULT_VSYNC:
	set(value):
		vsync = value
		_apply_to_screen()
		changed.emit()
## One of OptionsRules.FPS_LIMITS.
var fps_limit := OptionsRules.NO_FPS_LIMIT:
	set(value):
		fps_limit = OptionsRules.clean_fps_limit(value)
		_apply_to_screen()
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
	camera_sway = OptionsRules.clean_switch(
		settings.get_value(SECTION, "camera_sway", camera_sway), camera_sway
	)
	strong_word = OptionsRules.clean_switch(
		settings.get_value(SECTION, "strong_word", strong_word), strong_word
	)
	effects_volume = settings.get_value(SECTION, "effects_volume", effects_volume)
	music_volume = settings.get_value(SECTION, "music_volume", music_volume)
	render_scale = OptionsRules.clean_render_scale(
		settings.get_value(SECTION, "render_scale", render_scale)
	)
	color_effects = OptionsRules.clean_switch(
		settings.get_value(SECTION, "color_effects", color_effects), color_effects
	)
	details = OptionsRules.clean_switch(settings.get_value(SECTION, "details", details), details)
	vsync = OptionsRules.clean_switch(settings.get_value(SECTION, "vsync", vsync), vsync)
	fps_limit = OptionsRules.clean_fps_limit(settings.get_value(SECTION, "fps_limit", fps_limit))


## Everything of the performance screen at its lightest, at once (X316-Ok).
func use_lightest() -> void:
	shadows = false
	render_scale = OptionsRules.MIN_RENDER_SCALE
	color_effects = false
	details = false
	vsync = false
	fps_limit = OptionsRules.LIGHTEST_FPS_LIMIT


## Only the options of the performance screen.
func restore_performance() -> void:
	shadows = OptionsRules.DEFAULT_SHADOWS
	render_scale = OptionsRules.MAX_RENDER_SCALE
	color_effects = OptionsRules.DEFAULT_COLOR_EFFECTS
	details = OptionsRules.DEFAULT_DETAILS
	vsync = OptionsRules.DEFAULT_VSYNC
	fps_limit = OptionsRules.NO_FPS_LIMIT


func restore_defaults() -> void:
	restore_performance()
	sensitivity = OptionsRules.DEFAULT_SENSITIVITY
	fov = OptionsRules.DEFAULT_FOV
	flashing = OptionsRules.DEFAULT_FLASHING
	camera_sway = OptionsRules.DEFAULT_CAMERA_SWAY
	strong_word = OptionsRules.DEFAULT_STRONG_WORD
	effects_volume = OptionsRules.DEFAULT_EFFECTS
	music_volume = OptionsRules.DEFAULT_MUSIC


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
	settings.set_value(SECTION, "camera_sway", camera_sway)
	settings.set_value(SECTION, "strong_word", strong_word)
	settings.set_value(SECTION, "effects_volume", effects_volume)
	settings.set_value(SECTION, "music_volume", music_volume)
	settings.set_value(SECTION, "render_scale", render_scale)
	settings.set_value(SECTION, "color_effects", color_effects)
	settings.set_value(SECTION, "details", details)
	settings.set_value(SECTION, "vsync", vsync)
	settings.set_value(SECTION, "fps_limit", fps_limit)
	# Only the changed keys, so whoever never changed one follows the defaults of the game.
	for slot in _keys:
		var changed_key := _keys[slot] != _default_keys[slot]
		settings.set_value(KEYS_SECTION, slot, _keys[slot] if changed_key else null)
	settings.save(SETTINGS_PATH)


## The options that Godot itself follows. The dedicated server and the tests draw nothing.
func _apply_to_screen() -> void:
	if DisplayServer.get_name() == "headless":
		return
	get_tree().root.scaling_3d_scale = render_scale / float(OptionsRules.MAX_RENDER_SCALE)
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED
	)
	Engine.max_fps = fps_limit


func _set_bus_volume(bus_name: StringName, percent: int) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus >= 0:
		AudioServer.set_bus_volume_db(bus, OptionsRules.volume_db(percent))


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
