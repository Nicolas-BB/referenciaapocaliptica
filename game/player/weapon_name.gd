class_name WeaponName
extends Label
## The name of what the hand holds, over the ammo: it goes away a moment after the gun comes to the
## hand (H55-A).

const TIME := 2.0  # s it shows
const FADE := 0.4  # s, the last ones of them: it fades out

var _left := 0.0


func _process(delta: float) -> void:
	_left = maxf(0.0, _left - delta)
	modulate.a = minf(1.0, _left / FADE)


## Shows [param weapon_name] again when it is another one.
func write(weapon_name: String) -> void:
	if weapon_name.to_upper() == text:
		return
	text = weapon_name.to_upper()
	_left = TIME
