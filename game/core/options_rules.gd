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
const DEFAULT_CAMERA_SWAY := true  # N114-A
const DEFAULT_STRONG_WORD := true  # the first word of the Deploy (X210-A)

const MIN_VOLUME := 0  # % (F30-A)
const MAX_VOLUME := 100
const VOLUME_STEP := 5
const DEFAULT_EFFECTS := 100
const DEFAULT_MUSIC := 50  # so the music of the menu does not cover the sounds
const SILENT_DB := -80.0  # what 0% gives to the bus: nothing is heard

# The performance screen (RF-81, X316-Ok). The defaults are the game as it always was.
const MIN_RENDER_SCALE := 50  # % of the pixels of each side of the screen
const MAX_RENDER_SCALE := 100
const RENDER_SCALE_STEP := 10
const NO_FPS_LIMIT := 0  # as Engine.max_fps
const FPS_LIMITS: Array[int] = [30, 60, 120, NO_FPS_LIMIT]
const DEFAULT_COLOR_EFFECTS := true
const DEFAULT_DETAILS := true
const DEFAULT_VSYNC := true
const LIGHTEST_FPS_LIMIT := 60


static func clean_sensitivity(value: Variant) -> float:
	return _clean(value, MIN_SENSITIVITY, MAX_SENSITIVITY, DEFAULT_SENSITIVITY)


static func clean_fov(value: Variant) -> float:
	return _clean(value, MIN_FOV, MAX_FOV, DEFAULT_FOV)


static func clean_switch(value: Variant, default: bool) -> bool:
	return value if value is bool else default


## A volume in %, from 0 to 100, in steps of 5 (F30-A).
static func clean_volume(value: Variant, default: int) -> int:
	var clean := _clean(value, MIN_VOLUME, MAX_VOLUME, default)
	return roundi(clean / VOLUME_STEP) * VOLUME_STEP


## The decibels of a bus at [param percent]: 100% leaves the sounds as they are, half the
## loudness is about -6 dB, and 0% is silence.
static func volume_db(percent: int) -> float:
	if percent <= MIN_VOLUME:
		return SILENT_DB
	return linear_to_db(percent / float(MAX_VOLUME))


## The resolution of the 3D in %, from 50 to 100, in steps of 10.
static func clean_render_scale(value: Variant) -> int:
	var clean := _clean(value, MIN_RENDER_SCALE, MAX_RENDER_SCALE, MAX_RENDER_SCALE)
	return roundi(clean / RENDER_SCALE_STEP) * RENDER_SCALE_STEP


## One of [constant FPS_LIMITS]; anything else is no limit.
static func clean_fps_limit(value: Variant) -> int:
	return value if value is int and value in FPS_LIMITS else NO_FPS_LIMIT


static func fps_limit_text(limit: int) -> String:
	return "Sem limite" if limit == NO_FPS_LIMIT else "%d FPS" % limit


## As the screen shows it: "1,0×".
static func sensitivity_text(value: float) -> String:
	return ("%.1f×" % value).replace(".", ",")


static func fov_text(value: float) -> String:
	return "%d°" % roundi(value)


static func volume_text(percent: int) -> String:
	return "%d%%" % percent


static func _clean(value: Variant, lowest: float, highest: float, default: float) -> float:
	if not (value is float or value is int) or not is_finite(value):
		return default
	return clampf(value, lowest, highest)
