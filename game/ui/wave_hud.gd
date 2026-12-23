extends CanvasLayer
## The wave on the screen (H8-A): "ONDA" and the number, big and red (H25-A), in the top right
## corner during the whole match. When the wave starts, "ONDA 5" drops in the middle of the screen
## for a moment, at the peak of the suspense, which is what warns that it comes (H51-A, see
## [WaveSounds]). It reads what the server sent to the horde. Below the menus, like
## the crosshair; not on the dedicated server, which shows the wave on its panel.

const TITLE_TIME := 3.0  # s the big text stays
const TITLE_DROP := 0.18  # s it takes to get to its size
const TITLE_FADE := 0.8  # s it takes to go away
const TITLE_FROM := 2.2  # times its size, when it appears

@export var horde: Horde

var _pause_seconds := 0  # the seconds of the pause this PC saw last
var _title_left := 0.0

@onready var _wave: Control = $Wave
@onready var _number: Label = $Wave/Number
@onready var _title: Label = $Title


func _ready() -> void:
	_wave.hide()
	_title.hide()


func _process(delta: float) -> void:
	var in_match := horde.wave > 0 and not Network.dedicated
	_wave.visible = in_match
	if in_match:
		_number.text = str(horde.wave)
	if WorldSoundRules.wave_starts(_pause_seconds, horde.pause_seconds, horde.wave):
		_title.text = "ONDA %d" % horde.wave
		_title_left = TITLE_TIME
	_pause_seconds = horde.pause_seconds
	_show_title(in_match, delta)


func _show_title(in_match: bool, delta: float) -> void:
	_title.visible = in_match and _title_left > 0.0
	if not _title.visible:
		return
	var dropped := clampf((TITLE_TIME - _title_left) / TITLE_DROP, 0.0, 1.0)
	_title.pivot_offset = _title.size / 2.0
	_title.scale = Vector2.ONE * lerpf(TITLE_FROM, 1.0, dropped)
	_title.modulate.a = minf(dropped, clampf(_title_left / TITLE_FADE, 0.0, 1.0))
	_title_left -= delta
