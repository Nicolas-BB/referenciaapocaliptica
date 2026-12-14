extends CanvasLayer
## The power-ups on the screen (PES-33, H22-A, H23-Ok): "Ana pegou: PLR em Dobro!" in the top
## center for a moment, a white flash on the format (X27-Ok), and, while the double money or the
## one-shot kills last, "PLR em Dobro · 23 s" in the bottom left corner, over the money. It
## reads what the server sent to the power-ups. Below the menus, like the crosshair; not on the
## dedicated server.

@export var power_ups: PowerUps

var _announce_left := 0.0
var _flash_left := 0.0

@onready var _flash: ColorRect = $Flash
@onready var _announce: Label = $Announce
@onready var _double: Label = $Counters/Double
@onready var _overclock: Label = $Counters/Overclock


func _ready() -> void:
	power_ups.picked.connect(_on_picked)
	_double.modulate = PowerUpRules.COLORS[PowerUpRules.Kind.DOUBLE_MONEY]
	_overclock.modulate = PowerUpRules.COLORS[PowerUpRules.Kind.OVERCLOCK]
	_flash.hide()
	_announce.hide()
	_double.hide()
	_overclock.hide()


func _process(delta: float) -> void:
	var shown := not Network.dedicated
	_announce_left -= delta
	_flash_left -= delta
	_announce.visible = shown and _announce_left > 0.0
	_flash.visible = shown and _flash_left > 0.0
	_flash.modulate.a = clampf(_flash_left / PowerUpRules.FLASH_TIME, 0.0, 1.0)  # fades out
	_show_counter(_double, PowerUpRules.Kind.DOUBLE_MONEY, power_ups.double_seconds, shown)
	_show_counter(_overclock, PowerUpRules.Kind.OVERCLOCK, power_ups.overclock_seconds, shown)


func _show_counter(label: Label, kind: int, seconds: int, shown: bool) -> void:
	label.visible = shown and seconds > 0
	label.text = PowerUpRules.counter_text(kind, seconds)


func _on_picked(player_name: String, kind: int) -> void:
	_announce.text = PowerUpRules.announce_text(player_name, kind)
	_announce.modulate = PowerUpRules.COLORS[kind]
	_announce_left = PowerUpRules.ANNOUNCE_TIME
	if kind == PowerUpRules.Kind.FORMAT:
		_flash_left = PowerUpRules.FLASH_TIME
