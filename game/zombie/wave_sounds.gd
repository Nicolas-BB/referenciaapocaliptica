class_name WaveSounds
extends Node
## The sounds of the waves, on every PC, with no place in the map (X139-A, N99-A): the horde
## moaning louder and louder in the last seconds of a pause, up to the start of the wave
## (N116-A), and a short music when a wave ends. Both come from what the Synchronizer of the
## horde already sends: the wave and the seconds of the pause (L25-A). The horde plays on the
## "Effects" volume and the music on "Music" (N118-A).

@export var horde: Horde

var _wave := 0  # the wave this PC saw last
var _pause_seconds := 0  # the seconds of the pause this PC saw last

@onready var _horde_sound: AudioStreamPlayer = $Horde
@onready var _wave_end_sound: AudioStreamPlayer = $WaveEnd


func _process(_delta: float) -> void:
	if WorldSoundRules.horde_starts(_pause_seconds, horde.pause_seconds):
		_horde_sound.play()
	if WorldSoundRules.wave_ended(_wave, horde.wave):
		_wave_end_sound.play()
	if horde.wave == 0:  # the match is over: nothing of it goes on
		_horde_sound.stop()
	_pause_seconds = horde.pause_seconds
	_wave = horde.wave
