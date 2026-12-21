extends CanvasLayer
## The wave on the screen (H8-A): "ONDA" and the number, big and red (H25-A), in the top right
## corner during the whole match and, during the pause, "Próxima onda em 10" in the top center.
## It reads what the server sent to the horde. Below the menus, like the crosshair; not on the
## dedicated server, which shows the wave on its panel.

@export var horde: Horde

@onready var _wave: Control = $Wave
@onready var _number: Label = $Wave/Number
@onready var _pause: Label = $Pause


func _ready() -> void:
	_wave.hide()
	_pause.hide()


func _process(_delta: float) -> void:
	var in_match := horde.wave > 0 and not Network.dedicated
	_wave.visible = in_match
	_pause.visible = in_match and horde.pause_seconds > 0
	if in_match:
		_number.text = str(horde.wave)
		_pause.text = "Próxima onda em %d" % horde.pause_seconds
