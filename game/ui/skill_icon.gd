class_name SkillIcon
extends Control
## The skill of the class, by the health, with its key (H64-A): it goes dark after the use and
## fills up again during the wait. Every class uses this one, with its own picture.

const BACK := Color(0.08, 0.09, 0.1, 0.75)
const BACK_ON := Color(0.12, 0.55, 0.28)  # in use

@onready var _back: ColorRect = $Back
@onready var _shade: ColorRect = $Shade
@onready var _key: Label = $Key


## [param dark] is how much of it is dark, from the top, from 0 to 1.
func show_state(dark: float, in_use: bool) -> void:
	_back.color = BACK_ON if in_use else BACK
	_shade.anchor_bottom = dark
	_key.text = Options.key_name("use_skill")
	_key.modulate.a = 1.0 if in_use or dark <= 0.0 else 0.4
