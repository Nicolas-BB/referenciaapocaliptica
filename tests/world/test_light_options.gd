extends GutTest
## Tests for the performance options (RF-81, X316-Ok): the button of the lightest, the way back, and
## what the map stops drawing. They never save: the file of the options of this PC stays as it is.

const MAP_ENVIRONMENT := preload("res://game/world/map_environment.gd")
const SAVED: Array[StringName] = [
	&"shadows", &"render_scale", &"color_effects", &"details", &"vsync", &"fps_limit", &"fov"
]

var _before := {}


func before_each() -> void:
	for option in SAVED:
		_before[option] = Options.get(option)
	Options.restore_performance()


func after_each() -> void:
	for option in SAVED:
		Options.set(option, _before[option])


func test_the_lightest_turns_everything_off_and_the_restore_brings_it_back() -> void:
	Options.fov = 80.0
	Options.use_lightest()
	assert_eq(Options.render_scale, 50)
	assert_eq(Options.fps_limit, 60)
	for option: StringName in [&"shadows", &"color_effects", &"details", &"vsync"]:
		assert_false(Options.get(option), option)
	Options.restore_performance()
	assert_eq(Options.render_scale, 100)
	assert_eq(Options.fps_limit, OptionsRules.NO_FPS_LIMIT)
	for option: StringName in [&"shadows", &"color_effects", &"details", &"vsync"]:
		assert_true(Options.get(option), option)
	assert_eq(Options.fov, 80.0, "the other options stay")


func test_the_map_follows_the_glow_option_at_once() -> void:
	var map := MAP_ENVIRONMENT.new()
	map.environment = Environment.new()
	add_child_autofree(map)
	assert_true(map.environment.glow_enabled)
	Options.color_effects = false
	assert_false(map.environment.glow_enabled)
	assert_false(map.environment.adjustment_enabled)


func test_the_photo_takes_the_color_off_even_without_the_adjustment() -> void:
	Options.color_effects = false
	var map := MAP_ENVIRONMENT.new()
	map.environment = Environment.new()
	add_child_autofree(map)
	var power_ups: PowerUps = autofree(PowerUps.new())
	var look := PhotoLook.new()
	look.power_ups = power_ups
	add_child_autofree(look)
	power_ups.photo_left = 100.0
	look._process(0.0)
	assert_true(map.environment.adjustment_enabled)
	assert_eq(map.environment.adjustment_saturation, 0.0)
	power_ups.photo_left = 0.0
	look._process(0.0)
	assert_false(map.environment.adjustment_enabled)
	assert_eq(map.environment.adjustment_saturation, 1.0)


func test_a_light_pc_draws_half_of_the_corn_and_it_hides_the_same() -> void:
	var corn := Corn.new()
	corn.grow(Rect2(-200, -212, 338.6, 416))
	add_child_autofree(corn)
	var inside := Vector3(-60, 0.8, -120)
	var hidden := corn.hides(inside, inside + Vector3(12, 0, 0))
	for plants in corn._kinds:
		assert_eq(plants.visible_instance_count, -1)
	Options.details = false
	for plants in corn._kinds:
		assert_eq(plants.visible_instance_count, ceili(plants.instance_count / 2.0))
	assert_true(hidden)
	assert_true(corn.hides(inside, inside + Vector3(12, 0, 0)))
