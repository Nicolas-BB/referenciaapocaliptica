class_name Health
extends Node
## The health and the state of a player: standing, down or spectator (F9-A, F10-A).
## This node belongs to the server, unlike the rest of the player: the server takes the hits,
## counts the regen (B3-A), the time on the floor and the revive (N13-B, N14-A), and its
## Synchronizer sends each value to every PC when it changes (L13-A, L14-A).
## The PC that owns the player shows the bar, the red flash of a hit (H4-A, H5-A) and the
## line of the state in the middle of the bottom of the screen (H6-A).

## On every PC, when [member state] changes: the player changes the way it looks.
signal state_changed
## On every PC, when [member health] goes down: the sound of the hit (X154-A).
signal hurt

const FLASH_TIME := 0.3  # s for the red flash to fade (H5-A)

## Whole points, from 0 to [method full]. Set by the server only.
var health := HealthRules.PLAYER_HEALTH:
	set = _set_health
## A [enum DownRules.State]. Set by the server only.
var state: int = DownRules.State.STANDING:
	set = _set_state
## Down: the whole seconds left on the floor, for the countdown (N13-B).
var bleed_seconds := 0
## Down: the seconds of the revive so far, from 0 to [constant DownRules.REVIVE_TIME].
var revive_progress := 0.0
## Down: the peer id of the colleague reviving her, or 0.
var reviver_id := 0
## Server only: true while the end screen shows, when nothing changes (N17-A).
var frozen := false

var _exact := float(HealthRules.PLAYER_HEALTH)  # server only: the regen adds fractions
var _time_since_damage := HealthRules.REGEN_DELAY  # server only
var _bleed_left := 0.0  # server only
var _flash_left := 0.0

@onready var _player: Player = get_parent()
@onready var _coffees: Coffees = $"../Coffees"
@onready var _hud: CanvasLayer = $Hud
@onready var _bar: ProgressBar = $Hud/Bar
@onready var _life: Control = $Hud/Life  # the number, over the bar (H25-A, H55-A)
@onready var _number: Label = $Hud/Life/Number
@onready var _flash: ColorRect = $Hud/Flash
@onready var _status: KeyPrompt = $Hud/Status
@onready var _revive_bar: ProgressBar = $Hud/ReviveBar


## Runs after the player set itself and its children to its owner: this node, and its
## Synchronizer, go back to the server (L13-A).
func _enter_tree() -> void:
	set_multiplayer_authority(1)


func _ready() -> void:
	var is_mine := _player.get_multiplayer_authority() == multiplayer.get_unique_id()
	_hud.visible = is_mine
	_flash.visible = false
	_coffees.changed.connect(_show_health)
	_revive_bar.max_value = DownRules.REVIVE_TIME
	set_physics_process(multiplayer.is_server())
	set_process(is_mine)
	if multiplayer.is_server():
		_stand_up(full())  # some classes start with more (N233-A)
	_show_health()


func is_standing() -> bool:
	return state == DownRules.State.STANDING


## The full health, by her class (N233-A) and her coffee (N237-A).
func full() -> int:
	return ClassRules.max_health(_player.character, _coffees.levels)


## Server only: a zombie hit this player (Z16-A). With no health left, she goes down (N6-A).
func take_damage(amount: int) -> void:
	if not is_standing() or frozen:
		return
	_exact = HealthRules.after_damage(_exact, amount)
	_time_since_damage = 0.0
	health = int(_exact)
	if _exact <= 0.0:
		_go_down()


## Server only: she finished using a medical kit (RF-74). The wait of the regen goes on.
func heal() -> void:
	if is_standing() and not frozen:
		_exact = full()
		health = full()


## Server only: the healing beam gives her [param amount] (RF-80). It adds up with the regen.
## Returns how much of it she took: less than all when she is almost full.
func mend(amount: float) -> float:
	if not is_standing() or frozen:
		return 0.0
	var before := _exact
	_exact = minf(full(), _exact + amount)
	health = int(_exact)
	return _exact - before


func is_full() -> bool:
	return health >= full()


## Server only: the start of a new match, standing with full health (N17-A).
func reset() -> void:
	frozen = false
	_stand_up(full())


func _physics_process(delta: float) -> void:
	if frozen:
		return
	if state == DownRules.State.STANDING:
		_time_since_damage += delta
		_exact = HealthRules.regenerated(_exact, _time_since_damage, delta, full())
		health = int(_exact)
	elif state == DownRules.State.DOWN:
		_update_down(delta)


func _go_down() -> void:
	_bleed_left = DownRules.BLEED_OUT_TIME
	bleed_seconds = ceili(_bleed_left)
	revive_progress = 0.0
	reviver_id = 0
	_player.tally.falls += 1
	state = DownRules.State.DOWN


## The time on the floor runs out, unless a colleague holds E close by (N13-B, N14-A). The class
## of the colleague says how fast she stands up, and with how much health (N233-A, N253-A).
func _update_down(delta: float) -> void:
	var reviver := _find_reviver()
	reviver_id = reviver.name.to_int() if reviver else 0
	var pace := ClassRules.revive_pace(reviver.character) if reviver else 1.0
	revive_progress = DownRules.revive_progress(revive_progress, reviver != null, delta * pace)
	_bleed_left = DownRules.bleed_left(_bleed_left, reviver != null, delta)
	bleed_seconds = ceili(_bleed_left)
	if revive_progress >= DownRules.REVIVE_TIME:
		reviver.tally.revives += 1
		_stand_up(ClassRules.revive_health(reviver.character))  # B4-B
	elif _bleed_left <= 0.0:
		reviver_id = 0
		revive_progress = 0.0
		_coffees.lose_one()  # N239-A
		state = DownRules.State.SPECTATOR  # until the end of the wave (N22-A)


## The standing colleague holding E closest to her, within reach; or null.
func _find_reviver() -> Player:
	var best: Player = null
	var best_distance := INF
	for other: Player in _player.get_parent().get_children():
		if other == _player or not other.reviving or not other.health.is_standing():
			continue
		if not DownRules.can_revive(other.global_position, _player.global_position):
			continue
		var distance := other.global_position.distance_to(_player.global_position)
		if distance < best_distance:
			best = other
			best_distance = distance
	return best


func _stand_up(amount: int) -> void:
	_exact = amount
	health = amount
	_time_since_damage = 0.0
	revive_progress = 0.0
	reviver_id = 0
	state = DownRules.State.STANDING


func _process(delta: float) -> void:
	_flash_left -= delta
	_flash.visible = _flash_left > 0.0
	_flash.modulate.a = clampf(_flash_left / FLASH_TIME, 0.0, 1.0)
	_bar.visible = state != DownRules.State.SPECTATOR
	_life.visible = _bar.visible
	_show_status()


## The line in the middle of the bottom of the screen, and its bar while reviving (H6-A). Only
## the call to revive shows a key, in the red square (H28-A).
func _show_status() -> void:
	var key := ""
	var text := ""
	var progress := -1.0  # no bar
	if state == DownRules.State.DOWN:
		if reviver_id != 0:
			text = "%s está te reanimando" % _name_of(reviver_id)
			progress = revive_progress
		else:
			text = "Você caiu! Espere um colega · %s" % DownRules.clock(bleed_seconds)
	elif state == DownRules.State.SPECTATOR:
		text = "Espectador"
		if not _player.followed_name.is_empty():
			var shoot := Options.key_name("shoot")
			if shoot == KeyRules.key_name(-MOUSE_BUTTON_LEFT):
				shoot = "clique"
			text += " · seguindo %s · %s para trocar" % [_player.followed_name, shoot]
	elif _player.revive_target != null:
		var target := _player.revive_target
		if target.health.reviver_id == multiplayer.get_unique_id():
			text = "Reanimando %s" % target.player_name
			progress = target.health.revive_progress
		else:
			key = Options.key_name("interact")
			text = "Segure para reanimar %s" % target.player_name
	_status.show_prompt([key, text])
	_status.visible = not text.is_empty()
	_revive_bar.visible = progress >= 0.0
	_revive_bar.value = progress


func _name_of(peer_id: int) -> String:
	var other := _player.get_parent().get_node_or_null(str(peer_id)) as Player
	return other.player_name if other else ""


## On every PC, when the server changes the value; the owner also sees the flash of a hit.
func _set_health(value: int) -> void:
	if value == health:
		return
	var was := health
	if value < health:
		_flash_left = FLASH_TIME
	health = value
	if is_node_ready():
		_show_health()
		if SoundRules.is_hit(was, value):
			hurt.emit()


func _set_state(value: int) -> void:
	if value == state:
		return
	state = value
	state_changed.emit()


func _show_health() -> void:
	_bar.max_value = full()
	_bar.value = health
	_bar.theme_type_variation = &"HealthBarLow" if HealthRules.is_low(health) else &""
	_number.text = str(health)
