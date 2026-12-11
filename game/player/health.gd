class_name Health
extends Node
## The health of a player (F9-A). This node belongs to the server, unlike the rest of the
## player: the server takes the hits and counts the regen (B3-A), and its Synchronizer
## sends the value to every PC when it changes (L13-A). The PC that owns the player shows
## the bar, the red flash of a hit and the warning of an empty health (H4-A, H5-A, N11-A).

const FLASH_TIME := 0.3  # s for the red flash to fade (H5-A)
const FLASH_ALPHA := 0.35

## Whole points, from 0 to [constant HealthRules.PLAYER_HEALTH]. Set by the server only.
var health := HealthRules.PLAYER_HEALTH:
	set = _set_health

var _exact := float(HealthRules.PLAYER_HEALTH)  # server only: the regen adds fractions
var _time_since_damage := HealthRules.REGEN_DELAY
var _flash_left := 0.0

@onready var _hud: CanvasLayer = $Hud
@onready var _bar: ProgressBar = $Hud/Bar
@onready var _number: Label = $Hud/Bar/Number
@onready var _flash: ColorRect = $Hud/Flash
@onready var _empty_warning: Label = $Hud/EmptyWarning


## Runs after the player set itself and its children to its owner: this node, and its
## Synchronizer, go back to the server (L13-A).
func _enter_tree() -> void:
	set_multiplayer_authority(1)


func _ready() -> void:
	var is_mine := get_parent().get_multiplayer_authority() == multiplayer.get_unique_id()
	_hud.visible = is_mine
	_flash.visible = false
	_bar.max_value = HealthRules.PLAYER_HEALTH
	set_physics_process(multiplayer.is_server())
	set_process(is_mine)
	_show_health()


## Server only: a zombie hit this player (Z16-A).
func take_damage(amount: int) -> void:
	_exact = HealthRules.after_damage(_exact, amount)
	_time_since_damage = 0.0
	health = int(_exact)


func _physics_process(delta: float) -> void:
	_time_since_damage += delta
	_exact = HealthRules.regenerated(_exact, _time_since_damage, delta)
	health = int(_exact)


func _process(delta: float) -> void:
	_flash_left -= delta
	_flash.visible = _flash_left > 0.0
	_flash.modulate.a = clampf(_flash_left / FLASH_TIME, 0.0, 1.0)


## On every PC, when the server changes the value; the owner also sees the flash of a hit.
func _set_health(value: int) -> void:
	if value == health:
		return
	if value < health:
		_flash_left = FLASH_TIME
	health = value
	if is_node_ready():
		_show_health()


func _show_health() -> void:
	_bar.value = health
	_number.text = str(health)
	_empty_warning.visible = health <= 0
