extends CanvasLayer
## The power-ups on the screen (PES-33, H53-A): the icon of each one in the bottom left corner,
## over the money, with the seconds it still lasts. The ones that do all they do at once show the
## icon alone for a moment. A white flash on the format (X27-Ok) and on the photo (PES-61).
## It reads what the server sent to the power-ups. Below the menus, like the crosshair; not on
## the dedicated server.

## In the order of [enum PowerUpRules.Kind].
const ICONS: Array[Texture2D] = [
	preload("res://assets/ui/power_ups/format.svg"),
	preload("res://assets/ui/power_ups/hotfix.svg"),
	preload("res://assets/ui/power_ups/backup.svg"),
	preload("res://assets/ui/power_ups/double_money.svg"),
	preload("res://assets/ui/power_ups/overclock.svg"),
	preload("res://assets/ui/power_ups/photo.svg"),
	preload("res://assets/ui/power_ups/coffee.svg"),
]
const ICON_SIZE := 36.0  # px

@export var power_ups: PowerUps

var _flash_left := 0.0
var _icon_left: Array[float] = []  # s each icon still shows after somebody picked it up, by kind
var _rows: Array[HBoxContainer] = []  # by kind
var _seconds: Array[Label] = []  # by kind

@onready var _flash: ColorRect = $Flash


func _ready() -> void:
	power_ups.picked.connect(_on_picked)
	_flash.hide()
	for kind in ICONS.size():
		_add_row(kind)


func _process(delta: float) -> void:
	var shown := not Network.dedicated
	_flash_left -= delta
	_flash.visible = shown and _flash_left > 0.0
	_flash.modulate.a = clampf(_flash_left / PowerUpRules.FLASH_TIME, 0.0, 1.0)  # fades out
	for kind in _rows.size():
		_icon_left[kind] -= delta
		var seconds := _seconds_left(kind)
		_rows[kind].visible = shown and (seconds > 0 or _icon_left[kind] > 0.0)
		_seconds[kind].text = str(seconds) if seconds > 0 else ""


func _seconds_left(kind: int) -> int:
	match kind:
		PowerUpRules.Kind.DOUBLE_MONEY:
			return power_ups.double_seconds
		PowerUpRules.Kind.OVERCLOCK:
			return power_ups.overclock_seconds
		PowerUpRules.Kind.PHOTO:
			return power_ups.photo_seconds
		PowerUpRules.Kind.COFFEE:
			return power_ups.coffee_seconds
	return 0


func _add_row(kind: int) -> void:
	var icon := TextureRect.new()
	icon.texture = ICONS[kind]
	icon.custom_minimum_size = Vector2.ONE * ICON_SIZE
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var row := HBoxContainer.new()
	row.modulate = PowerUpRules.COLORS[kind]
	row.add_theme_constant_override("separation", 10)
	var seconds := Label.new()
	row.add_child(icon)
	row.add_child(seconds)
	row.hide()
	$Counters.add_child(row)
	_rows.append(row)
	_seconds.append(seconds)
	_icon_left.append(0.0)


func _on_picked(_player_name: String, kind: int) -> void:
	_icon_left[kind] = PowerUpRules.ICON_TIME
	if kind == PowerUpRules.Kind.FORMAT or kind == PowerUpRules.Kind.PHOTO:
		_flash_left = PowerUpRules.FLASH_TIME
