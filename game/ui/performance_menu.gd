class_name PerformanceMenu
extends Control
## The performance screen (RF-81, X316-Ok), opened by the options screen: what each PC may turn
## off to run lighter, and one button that turns off everything. Each change counts at once
## (Y13-A). Nothing here changes the rules of the match.

signal closed

@onready var _lightest_button: Button = %LightestButton
@onready var _scale_slider: HSlider = %ScaleSlider
@onready var _scale_value: Label = %ScaleValue
@onready var _limit_slider: HSlider = %LimitSlider
@onready var _limit_value: Label = %LimitValue
@onready var _shadows_switch: CheckButton = %ShadowsSwitch
@onready var _color_switch: CheckButton = %ColorSwitch
@onready var _details_switch: CheckButton = %DetailsSwitch
@onready var _vsync_switch: CheckButton = %VsyncSwitch
@onready var _restore_button: Button = %RestoreButton
@onready var _back_button: Button = %BackButton


func _ready() -> void:
	hide()
	_scale_slider.min_value = OptionsRules.MIN_RENDER_SCALE
	_scale_slider.max_value = OptionsRules.MAX_RENDER_SCALE
	_scale_slider.step = OptionsRules.RENDER_SCALE_STEP
	_limit_slider.max_value = OptionsRules.FPS_LIMITS.size() - 1
	_show_values()
	_lightest_button.pressed.connect(Options.use_lightest)
	_scale_slider.value_changed.connect(
		func(value: float) -> void: Options.render_scale = roundi(value)
	)
	_limit_slider.value_changed.connect(
		func(value: float) -> void: Options.fps_limit = OptionsRules.FPS_LIMITS[roundi(value)]
	)
	_shadows_switch.toggled.connect(func(on: bool) -> void: Options.shadows = on)
	_color_switch.toggled.connect(func(on: bool) -> void: Options.color_effects = on)
	_details_switch.toggled.connect(func(on: bool) -> void: Options.details = on)
	_vsync_switch.toggled.connect(func(on: bool) -> void: Options.vsync = on)
	_restore_button.pressed.connect(Options.restore_performance)
	_back_button.pressed.connect(close)
	Options.changed.connect(_show_values)


## Esc goes back one step: to the options screen.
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
	_scale_slider.set_value_no_signal(Options.render_scale)
	_scale_value.text = OptionsRules.volume_text(Options.render_scale)
	_limit_slider.set_value_no_signal(OptionsRules.FPS_LIMITS.find(Options.fps_limit))
	_limit_value.text = OptionsRules.fps_limit_text(Options.fps_limit)
	_shadows_switch.set_pressed_no_signal(Options.shadows)
	_color_switch.set_pressed_no_signal(Options.color_effects)
	_details_switch.set_pressed_no_signal(Options.details)
	_vsync_switch.set_pressed_no_signal(Options.vsync)
