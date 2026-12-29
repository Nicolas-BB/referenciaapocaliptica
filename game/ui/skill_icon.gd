class_name SkillIcon
extends Control
## The skill of the class, by the health, with its key (H64-A): green while she can use it and
## while she uses it, and gray during the wait, when it fills up again (H70-Ok). Every class uses
## this one, with its own picture.

const BACK_READY := Color(0.12, 0.55, 0.28)
const BACK_WAIT := Color(0.4, 0.42, 0.44)

@onready var _back: ColorRect = $Back
@onready var _shade: ColorRect = $Shade
@onready var _key: Label = $Key


## [param dark] is how much of it is dark, from the top, from 0 to 1.
func show_state(dark: float, in_use: bool) -> void:
	var on := in_use or dark <= 0.0
	_back.color = BACK_READY if on else BACK_WAIT
	_shade.anchor_bottom = dark
	_key.text = Options.key_name("use_skill")
	_key.modulate.a = 1.0 if on else 0.4
