class_name OptionsRules
extends RefCounted
## Pure rules of the options screen (RF-44), with tests: the limits and the defaults of each
## option. The file of the options can be edited by hand, so what comes from it is cleaned here.

const MIN_SENSITIVITY := 0.2  # times the normal turn of the mouse (K20-A)
const MAX_SENSITIVITY := 3.0
const DEFAULT_SENSITIVITY := 1.0

const MIN_FOV := 60.0  # degrees, vertical (K20-A)
const MAX_FOV := 90.0
const DEFAULT_FOV := Movement.FOV

const DEFAULT_SHADOWS := true  # X131-A
const DEFAULT_FLASHING := true  # the lightning and the lamp that fails (X114-A, X115-A)


static func clean_sensitivity(value: Variant) -> float:
	return _clean(value, MIN_SENSITIVITY, MAX_SENSITIVITY, DEFAULT_SENSITIVITY)


static func clean_fov(value: Variant) -> float:
	return _clean(value, MIN_FOV, MAX_FOV, DEFAULT_FOV)


static func clean_switch(value: Variant, default: bool) -> bool:
	return value if value is bool else default


## As the screen shows it: "1,0×".
static func sensitivity_text(value: float) -> String:
	return ("%.1f×" % value).replace(".", ",")


static func fov_text(value: float) -> String:
	return "%d°" % roundi(value)


static func _clean(value: Variant, lowest: float, highest: float, default: float) -> float:
	if not (value is float or value is int) or not is_finite(value):
		return default
	return clampf(value, lowest, highest)
