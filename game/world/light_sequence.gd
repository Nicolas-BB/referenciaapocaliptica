class_name LightSequence
extends RegionPuzzle
## The puzzle of the data center (N278-A): asked on the desk, the rows of cabinets light up one
## after the other; then the group presses the panels in the same order. A mistake starts over, and
## the sequence, the same in the whole match, must be asked again. Anybody presses any panel, so a
## group may split them. The origin is on the floor, against the wall behind the desk; it faces +Z.
## On the server: the sequence, which no other PC knows, and the clock. The Synchronizer sends the
## phase, the panel lit now and how many are right.
## On every PC: the lights and the tones; for its player, the text and the tap on E.

const REQUEST_WAIT := 0.3  # s between two requests, while the answer of the server comes
const REQUEST_SLACK := 0.5  # m the server adds to the distances
const PRESS_TIME := 0.4  # s of the light of a press
const WRONG_TIME := 0.9  # s of the red light of a mistake
const DONE_STEP := 0.16  # s between the tones that say it is solved
const PITCHES: Array[float] = [0.75, 0.94, 1.12, 1.5]  # the tone of each symbol
const DONE_COLOR := Color(0.2, 1.0, 0.45)
const LAMP_OFF := Color(0.12, 0.14, 0.16)

## Its children are the [SequencePanel]s, one of each symbol, wherever the map wants them.
@export var panels: Node3D

## Set by the server only.
var phase := SequenceRules.Phase.IDLE
## How many presses are right so far.
var entered := 0:
	set = _set_entered
## The symbol of the row lit by the sequence now, or -1.
var lit := -1:
	set = _set_lit

var _order := PackedInt32Array()  # server only
var _time := 0.0  # server only: s since the sequence started
var _rng := RandomNumberGenerator.new()
var _request_wait := 0.0
var _by_symbol: Array[SequencePanel] = []
var _on := StandardMaterial3D.new()
var _off := StandardMaterial3D.new()

@onready var _lamps: Node3D = $Lamps
@onready var _wrong_sound: AudioStreamPlayer3D = $Wrong
@onready var _prompt: KeyPrompt = $Hud/Prompt


func _ready() -> void:
	_prompt.visible = false
	_by_symbol.resize(SequenceRules.SYMBOLS.size())
	for panel: SequencePanel in panels.get_children():
		_by_symbol[panel.symbol] = panel
	_on.albedo_color = DONE_COLOR
	_on.emission_enabled = true
	_on.emission = DONE_COLOR
	_on.emission_energy_multiplier = 1.5
	_off.albedo_color = LAMP_OFF
	_wrong_sound.unit_size = WorldSoundRules.UNIT_SIZE
	_wrong_sound.max_distance = WorldSoundRules.RANGE
	if multiplayer.is_server():
		_draw()
	_show_lamps()


func clear() -> void:
	super()
	_draw()


## Only the desk: the order of the lights is for the group to remember (N291-A).
func clues() -> Array[Vector3]:
	if solved:
		return []
	return [front()]


func steps() -> int:
	return entered if phase == SequenceRules.Phase.IDLE else entered + 1


## Server only: another sequence.
func _draw() -> void:
	_rng.randomize()
	_order = SequenceRules.draw(_rng)
	_wait_for_desk()


func _wait_for_desk() -> void:
	phase = SequenceRules.Phase.IDLE
	entered = 0
	lit = -1


func _physics_process(delta: float) -> void:
	if multiplayer.is_server() and phase == SequenceRules.Phase.SHOWING:
		_time += delta
		lit = SequenceRules.lit(_order, _time)
		if _time >= SequenceRules.show_time():
			phase = SequenceRules.Phase.LISTENING
	_offer(delta)


## On the PC of each player: the text by the desk or by the closest panel, and the tap on E. A
## colleague down within reach comes first.
func _offer(delta: float) -> void:
	_request_wait -= delta
	_prompt.visible = false
	var player := Player.mine(get_tree())
	if player == null or not Player.controls_enabled or not _may_use(player):
		return
	if player.revive_target != null:
		return
	var key := Options.key_name("interact")
	var panel := _closest_panel(player)
	var line := PackedStringArray()
	if _by_desk(player):
		line = SequenceRules.desk_prompt(key, phase, solved)
	elif panel != null and not solved:
		line = SequenceRules.panel_prompt(key, phase, panel.symbol)
	else:
		return
	_prompt.show_prompt(line)
	_prompt.visible = true
	if line[0].is_empty() or _request_wait > 0.0 or not Input.is_action_just_pressed("interact"):
		return
	_request_wait = REQUEST_WAIT
	var symbol := -1 if _by_desk(player) else panel.symbol
	if multiplayer.is_server():
		_use(player, symbol)
	else:
		_request_use.rpc_id(1, symbol)


func _may_use(player: Player) -> bool:
	return player.health.is_standing() and not player.has_hands_busy()


func _by_desk(player: Player, slack := 0.0) -> bool:
	var distance := global_position.distance_to(player.global_position)
	return distance <= SequenceRules.DESK_DISTANCE + slack


func _by_panel(player: Player, symbol: int, slack := 0.0) -> bool:
	var distance := _by_symbol[symbol].global_position.distance_to(player.global_position)
	return distance <= SequenceRules.PANEL_DISTANCE + slack


func _closest_panel(player: Player) -> SequencePanel:
	var best: SequencePanel = null
	var best_distance := INF
	for panel in _by_symbol:
		var distance := panel.global_position.distance_to(player.global_position)
		if _by_panel(player, panel.symbol) and distance < best_distance:
			best = panel
			best_distance = distance
	return best


## Sent by the PC of a player to the server: "I press this panel", or the desk with -1 (L15-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_use(symbol: int) -> void:
	if not multiplayer.is_server():
		return
	var player := Player.of_peer(get_tree(), multiplayer.get_remote_sender_id())
	if player != null and symbol >= -1 and symbol < _by_symbol.size():
		_use(player, symbol)


## Server only.
func _use(player: Player, symbol: int) -> void:
	if solved or phase == SequenceRules.Phase.SHOWING or not _may_use(player):
		return
	if symbol < 0:
		if _by_desk(player, REQUEST_SLACK):
			entered = 0
			_time = 0.0
			phase = SequenceRules.Phase.SHOWING
	elif phase == SequenceRules.Phase.LISTENING and _by_panel(player, symbol, REQUEST_SLACK):
		_press(symbol)


## Server only: one more right, the end, or a mistake.
func _press(symbol: int) -> void:
	var after := SequenceRules.press(_order, entered, symbol)
	_show_press.rpc(symbol, after >= 0)
	if after < 0:
		_wait_for_desk()
		return
	entered = after
	if SequenceRules.is_done(entered):
		phase = SequenceRules.Phase.IDLE
		_solve()


## On every PC: the light and the tone of a press, or every row in red after a mistake.
@rpc("authority", "call_local", "reliable")
func _show_press(symbol: int, right: bool) -> void:
	if right:
		_by_symbol[symbol].blink(PRESS_TIME)
		_play(symbol)
		return
	for panel in _by_symbol:
		panel.blink(WRONG_TIME, true)
	if not Network.dedicated:
		_wrong_sound.play()


func _play(symbol: int) -> void:
	if not Network.dedicated:
		_by_symbol[symbol].play(PITCHES[symbol])


func _set_lit(value: int) -> void:
	if value == lit:
		return
	var before := lit
	lit = value
	if not is_node_ready():
		return
	if before >= 0:
		_by_symbol[before].light(false)
	if lit >= 0:
		_by_symbol[lit].light(true)
		_play(lit)


func _set_entered(value: int) -> void:
	entered = value
	if is_node_ready():
		_show_lamps()


## The small lights over the desk: how many are right.
func _show_lamps() -> void:
	for index in _lamps.get_child_count():
		var lamp := _lamps.get_child(index) as MeshInstance3D
		lamp.material_override = _on if index < entered or solved else _off


## On every PC: the rows light up one by one and stay lit, or go dark for a new match.
func _show_solved() -> void:
	_show_lamps()
	if not solved:
		for panel in _by_symbol:
			panel.light(false)
		return
	await get_tree().create_timer(PRESS_TIME).timeout
	for panel in _by_symbol:
		if not solved:
			return
		panel.light(true)
		_play(panel.symbol)
		await get_tree().create_timer(DONE_STEP).timeout
