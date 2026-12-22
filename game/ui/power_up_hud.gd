extends CanvasLayer
## The power-ups on the screen (PES-33, H22-A, H23-Ok): "Ana pegou: PLR em Dobro!" in the top
## center for a moment, a white flash on the format (X27-Ok) and on the photo (PES-61), and, for
## each one that lasts, "PLR em Dobro · 23 s" in the bottom left corner, over the money (H46-A).
## It reads what the server sent to the power-ups. Below the menus, like the crosshair; not on
## the dedicated server.

@export var power_ups: PowerUps

var _announce_left := 0.0
var _flash_left := 0.0

@onready var _flash: ColorRect = $Flash
@onready var _announce: Label = $Announce
## [enum PowerUpRules.Kind] -> its counter.
@onready var _counters := {
	PowerUpRules.Kind.DOUBLE_MONEY: $Counters/Double,
	PowerUpRules.Kind.OVERCLOCK: $Counters/Overclock,
	PowerUpRules.Kind.PHOTO: $Counters/Photo,
	PowerUpRules.Kind.COFFEE: $Counters/Coffee,
}


func _ready() -> void:
	power_ups.picked.connect(_on_picked)
	_flash.hide()
	_announce.hide()
	for kind: int in _counters:
		_counters[kind].modulate = PowerUpRules.COLORS[kind]
		_counters[kind].hide()


func _process(delta: float) -> void:
	var shown := not Network.dedicated
	_announce_left -= delta
	_flash_left -= delta
	_announce.visible = shown and _announce_left > 0.0
	_flash.visible = shown and _flash_left > 0.0
	_flash.modulate.a = clampf(_flash_left / PowerUpRules.FLASH_TIME, 0.0, 1.0)  # fades out
	_show_counter(PowerUpRules.Kind.DOUBLE_MONEY, power_ups.double_seconds, shown)
	_show_counter(PowerUpRules.Kind.OVERCLOCK, power_ups.overclock_seconds, shown)
	_show_counter(PowerUpRules.Kind.PHOTO, power_ups.photo_seconds, shown)
	_show_counter(PowerUpRules.Kind.COFFEE, power_ups.coffee_seconds, shown)


func _show_counter(kind: int, seconds: int, shown: bool) -> void:
	var label: Label = _counters[kind]
	label.visible = shown and seconds > 0
	label.text = PowerUpRules.counter_text(kind, seconds)


func _on_picked(player_name: String, kind: int) -> void:
	_announce.text = PowerUpRules.announce_text(player_name, kind)
	_announce.modulate = PowerUpRules.COLORS[kind]
	_announce_left = PowerUpRules.ANNOUNCE_TIME
	if kind == PowerUpRules.Kind.FORMAT or kind == PowerUpRules.Kind.PHOTO:
		_flash_left = PowerUpRules.FLASH_TIME
