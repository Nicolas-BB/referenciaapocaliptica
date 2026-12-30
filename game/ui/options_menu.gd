class_name OptionsMenu
extends Control
## The options screen (RF-44): the mouse, the field of view, the volumes (F29-B), the flashing
## lights, the sway of the camera (N114-A) and the word of the Deploy (X210-A). The main menu and
## the Esc menu open the same one (U12-A). Each change counts at once (Y13-A), and the file is
## written when the screen closes. The keys have a screen of their own (U13-A), and so does what
## makes the game lighter (X316-Ok).
## The switch of the word stays hidden: the Deploy only has the light one (X289-Ok).

signal closed

@onready var _center: Control = $Center
@onready var _keys_menu: KeysMenu = %KeysMenu
@onready var _keys_button: Button = %KeysButton
@onready var _performance_menu: PerformanceMenu = %PerformanceMenu
@onready var _performance_button: Button = %PerformanceButton
@onready var _sensitivity_slider: HSlider = %SensitivitySlider
@onready var _sensitivity_value: Label = %SensitivityValue
@onready var _fov_slider: HSlider = %FovSlider
@onready var _fov_value: Label = %FovValue
@onready var _effects_slider: HSlider = %EffectsSlider
@onready var _effects_value: Label = %EffectsValue
@onready var _music_slider: HSlider = %MusicSlider
@onready var _music_value: Label = %MusicValue
@onready var _flashing_switch: CheckButton = %FlashingSwitch
@onready var _sway_switch: CheckButton = %SwaySwitch
@onready var _word_switch: CheckButton = %WordSwitch
@onready var _restore_button: Button = %RestoreButton
@onready var _back_button: Button = %BackButton


func _ready() -> void:
	hide()
	_sensitivity_slider.min_value = OptionsRules.MIN_SENSITIVITY
	_sensitivity_slider.max_value = OptionsRules.MAX_SENSITIVITY
	_fov_slider.min_value = OptionsRules.MIN_FOV
	_fov_slider.max_value = OptionsRules.MAX_FOV
	for slider in [_effects_slider, _music_slider]:
		slider.min_value = OptionsRules.MIN_VOLUME
		slider.max_value = OptionsRules.MAX_VOLUME
		slider.step = OptionsRules.VOLUME_STEP
	_show_values()
	_sensitivity_slider.value_changed.connect(
		func(value: float) -> void: Options.sensitivity = value
	)
	_fov_slider.value_changed.connect(func(value: float) -> void: Options.fov = value)
	_effects_slider.value_changed.connect(
		func(value: float) -> void: Options.effects_volume = roundi(value)
	)
	_music_slider.value_changed.connect(
		func(value: float) -> void: Options.music_volume = roundi(value)
	)
	_flashing_switch.toggled.connect(func(on: bool) -> void: Options.flashing = on)
	_sway_switch.toggled.connect(func(on: bool) -> void: Options.camera_sway = on)
	_word_switch.toggled.connect(func(on: bool) -> void: Options.strong_word = on)
	_keys_button.pressed.connect(_center.hide)
	_keys_button.pressed.connect(_keys_menu.open)
	_keys_menu.closed.connect(_center.show)
	_performance_button.pressed.connect(_center.hide)
	_performance_button.pressed.connect(_performance_menu.open)
	_performance_menu.closed.connect(_center.show)
	_restore_button.pressed.connect(Options.restore_defaults)
	_back_button.pressed.connect(close)
	Options.changed.connect(_show_values)


# Closing the game with the screen open also keeps the changes.
func _exit_tree() -> void:
	if visible:
		Options.save()


## Esc goes back one step: to the menu that opened this screen.
func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("open_menu"):
		close()
		get_viewport().set_input_as_handled()


func open() -> void:
	show()


func close() -> void:
	hide()
	Options.save()
	closed.emit()


func _show_values() -> void:
	_sensitivity_slider.set_value_no_signal(Options.sensitivity)
	_sensitivity_value.text = OptionsRules.sensitivity_text(Options.sensitivity)
	_fov_slider.set_value_no_signal(Options.fov)
	_fov_value.text = OptionsRules.fov_text(Options.fov)
	_effects_slider.set_value_no_signal(Options.effects_volume)
	_effects_value.text = OptionsRules.volume_text(Options.effects_volume)
	_music_slider.set_value_no_signal(Options.music_volume)
	_music_value.text = OptionsRules.volume_text(Options.music_volume)
	_flashing_switch.set_pressed_no_signal(Options.flashing)
	_sway_switch.set_pressed_no_signal(Options.camera_sway)
	_word_switch.set_pressed_no_signal(Options.strong_word)
