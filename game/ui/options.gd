extends Node
## The options of this PC (RF-44): the only place that keeps them. Whoever depends on one reads
## it here and listens to [signal changed], so a change counts at once (Y13-A).
## An autoload, like WindowMode. They are kept in the same file as the name and the last IP.

signal changed

const SETTINGS_PATH := "user://settings.cfg"
const SECTION := "options"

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


func _ready() -> void:
	var settings := ConfigFile.new()
	if settings.load(SETTINGS_PATH) != OK:
		return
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


func save() -> void:
	var settings := ConfigFile.new()
	settings.load(SETTINGS_PATH)  # the name and the last IP stay in the file
	settings.set_value(SECTION, "sensitivity", sensitivity)
	settings.set_value(SECTION, "fov", fov)
	settings.set_value(SECTION, "shadows", shadows)
	settings.set_value(SECTION, "flashing", flashing)
	settings.save(SETTINGS_PATH)
