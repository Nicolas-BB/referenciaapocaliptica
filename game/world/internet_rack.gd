class_name InternetRack
extends RegionPuzzle
## The network cabinet that turns the internet back on (RF-53, E21-A). It works once every other
## [RegionPuzzle] of the map is solved; until then, a light for each one shows what is missing
## (H59-A). One player at a time presses the keys it asks for, standing still, and the others
## protect her (N281-A). The origin is on the floor, against the wall; it faces +Z.
## On the server: who is at it, the key asked for and the clocks. The Synchronizer sends the
## player, the key and how many are done.
## On every PC: the lights and the tones; for its player, the text, the keys and the click to leave.

## On every PC: the internet came back, or a new match started.
signal changed

const REQUEST_SLACK := 0.5  # m the server adds to the distance
const WRONG_COLOR := Color(1.0, 0.25, 0.2)
const DONE_COLOR := Color(0.2, 1.0, 0.45)
const LAMP_OFF := Color(0.12, 0.14, 0.16)
const BODY := Color(0.09, 0.1, 0.12)
const UNIT := Color(0.2, 0.22, 0.26)
const CABLES: Array[Color] = [
	Color(0.15, 0.35, 0.75), Color(0.8, 0.6, 0.1), Color(0.65, 0.15, 0.15), Color(0.2, 0.55, 0.3)
]
const FRONT := 0.46  # m from the wall to the front of the cabinet
const LOW_PITCH := 0.7  # of the tone of the first key; the last one is the highest
const HIGH_PITCH := 1.5

static var _taken_on := -1  # the physics frame of the last key it took, on this PC

## Set by the server only. The peer id of who is at it, or 0.
var user := 0
## The keys done so far.
var done := 0:
	set = _set_done
## The key asked for now, by its place on the keyboard, or 0 while there is none.
var letter := 0
## True for a moment after a mistake.
var wrong := false:
	set = _set_wrong
## Goes up with each key asked for. The last one to arrive, after [member letter].
var turn := 0:
	set = _set_turn

var _rng := RandomNumberGenerator.new()
var _last := 0  # server only: the last key asked for
var _wait := 0.0  # server only: s until the next key
var _misses := 0  # server only: keys in a row with nothing pressed
var _left := 0.0  # s left to press the key, as this PC counts it
var _answered := -1  # the turn this PC already pressed a key for
var _on := StandardMaterial3D.new()
var _off := StandardMaterial3D.new()
var _missing := StandardMaterial3D.new()

@onready var _parts: Node3D = $Parts
@onready var _steps: Node3D = $Steps
@onready var _right_sound: AudioStreamPlayer3D = $Right
@onready var _wrong_sound: AudioStreamPlayer3D = $Wrong
@onready var _prompt: KeyPrompt = $Hud/Prompt
@onready var _panel: Control = $Hud/Panel
@onready var _key_cap: Control = $Hud/Panel/Key
@onready var _key_text: Label = $Hud/Panel/Key/Text
@onready var _bar: ProgressBar = $Hud/Panel/Bar
@onready var _count: Label = $Hud/Panel/Count


func _ready() -> void:
	_prompt.visible = false
	_panel.visible = false
	_bar.max_value = InternetRules.KEY_TIME
	_glow(_on, DONE_COLOR)
	_glow(_missing, WRONG_COLOR)
	_off.albedo_color = LAMP_OFF
	for sound: AudioStreamPlayer3D in [_right_sound, _wrong_sound]:
		sound.unit_size = WorldSoundRules.UNIT_SIZE
		sound.max_distance = WorldSoundRules.RANGE
	_rng.randomize()
	_build()
	_show_steps()


## True when the player of the PC [param peer_id] is at a cabinet, on every PC.
static func is_used_by(tree: SceneTree, peer_id: int) -> bool:
	for puzzle: RegionPuzzle in tree.get_nodes_in_group(GROUP):
		if puzzle is InternetRack and (puzzle as InternetRack).user == peer_id:
			return true
	return false


## True when the key tapped in this frame was for a cabinet, on this PC, also the one that ends it.
static func took_key() -> bool:
	return _taken_on == Engine.get_physics_frames()


func clear() -> void:
	super()
	_leave()
	done = 0


## Itself, once it works (N295-A).
func clues() -> Array[Vector3]:
	if solved or not is_ready():
		return []
	return [front()]


func steps() -> int:
	return done


## True when every other puzzle of the map is solved, in any order (N275-A).
func is_ready() -> bool:
	return _others().all(func(puzzle: RegionPuzzle) -> bool: return puzzle.solved)


## The other puzzles of the map, in the order of the stops.
func _others() -> Array[RegionPuzzle]:
	var others: Array[RegionPuzzle] = []
	for puzzle: RegionPuzzle in get_tree().get_nodes_in_group(GROUP):
		if puzzle != self:
			others.append(puzzle)
	others.sort_custom(func(a: RegionPuzzle, b: RegionPuzzle) -> bool: return a.stop < b.stop)
	return others


func _physics_process(delta: float) -> void:
	_left = maxf(0.0, _left - delta)
	if multiplayer.is_server() and user != 0:
		_watch_user()
		_run(delta)
	_show_parts()
	_offer()


## Server only: who falls, leaves the match or gets away leaves the place free (N281-A).
func _watch_user() -> void:
	var player := Player.of_peer(get_tree(), user)
	if player == null or not _is_by(player, REQUEST_SLACK):
		_leave()


## Server only: the clocks of the key, and of the wait for the next one.
func _run(delta: float) -> void:
	if user == 0:
		return
	_wait -= delta
	if _wait > 0.0:
		return
	if letter == 0:
		_ask()
		return
	_misses += 1  # out of time
	_fail()
	if _misses >= InternetRules.MISSES:
		_leave()


## Server only: another key.
func _ask() -> void:
	wrong = false
	_last = InternetRules.draw(_rng, _last)
	letter = _last
	turn += 1
	_wait = InternetRules.KEY_TIME + InternetRules.LATE


func _fail() -> void:
	letter = 0
	done = InternetRules.after_mistake(done)
	wrong = true
	_wait = InternetRules.WRONG_TIME


func _leave() -> void:
	user = 0
	letter = 0
	wrong = false
	_misses = 0


## On the PC of each player: the text by the cabinet, and the E that starts. A colleague down
## within reach comes first. At it, the panel with the key, and the click to leave.
func _offer() -> void:
	_prompt.visible = false
	var player := Player.mine(get_tree())
	var mine := player != null and user == player.name.to_int()
	_panel.visible = mine
	if mine:
		_show_panel()
		return
	if player == null or not Player.controls_enabled or not _may_start(player):
		return
	if player.revive_target != null or not (solved or is_ready()):
		return
	var key := Options.key_name("interact")
	var line := InternetRules.prompt(key, user != 0, done, solved)
	_prompt.show_prompt(line)
	_prompt.visible = true
	if not line[0].is_empty() and Input.is_action_just_pressed("interact"):
		_send(_request_start)


func _show_panel() -> void:
	var asked := letter != 0 and _answered != turn
	_key_cap.modulate = WRONG_COLOR if wrong else Color.WHITE
	_key_cap.modulate.a = 1.0 if asked or wrong else 0.35
	_key_text.text = _name_of(letter) if asked else ("×" if wrong else "...")
	_bar.value = _left if asked else 0.0
	_count.text = "%d de %d" % [done, InternetRules.KEYS]


## As the keyboard of this PC shows it: the same place has another letter on another keyboard.
func _name_of(place: int) -> String:
	if DisplayServer.get_name() == "headless":
		return KeyRules.key_name(place)
	return KeyRules.key_name(DisplayServer.keyboard_get_keycode_from_physical(place))


## The keys of who is at it, before the rest of the game sees them, and the shot that leaves it.
func _input(event: InputEvent) -> void:
	if user == 0 or user != multiplayer.get_unique_id() or not Player.controls_enabled:
		return
	var key := event as InputEventKey
	var pressed := 0
	if key != null and key.pressed and not key.echo:
		pressed = InternetRules.letter_of(key)
	if pressed == 0:
		if event.is_action_pressed("shoot"):
			_send(_request_leave)
		return
	get_viewport().set_input_as_handled()
	_taken_on = Engine.get_physics_frames() + 1  # the engine counts a tap in the next one
	if letter == 0 or _answered == turn:
		return  # between two keys, nothing counts
	_answered = turn
	if multiplayer.is_server():
		_press(user, turn, pressed)
	else:
		_request_press.rpc_id(1, turn, pressed)


## Calls [param request] here on the server, or there from any other PC.
func _send(request: Callable) -> void:
	if multiplayer.is_server():
		request.call()
	else:
		request.rpc_id(1)


## The peer that sent the message, or this one when the server called it.
func _sender() -> int:
	var sender := multiplayer.get_remote_sender_id()
	return sender if sender != 0 else multiplayer.get_unique_id()


## Sent by the PC of a player to the server: "I am at the cabinet" (L15-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_start() -> void:
	if not multiplayer.is_server() or solved or user != 0 or not is_ready():
		return
	var player := Player.of_peer(get_tree(), _sender())
	if player == null or not _may_start(player, REQUEST_SLACK):
		return
	user = player.name.to_int()
	letter = 0
	wrong = false
	_misses = 0
	_wait = InternetRules.LEAD_TIME


## Sent by the PC of a player to the server: "I leave it".
@rpc("any_peer", "call_remote", "reliable")
func _request_leave() -> void:
	if multiplayer.is_server() and user == _sender():
		_leave()


## Sent by the PC of a player to the server: "I pressed this key, in this turn".
@rpc("any_peer", "call_remote", "reliable")
func _request_press(in_turn: int, pressed: int) -> void:
	if multiplayer.is_server():
		_press(multiplayer.get_remote_sender_id(), in_turn, pressed)


## Server only: one more, the end, or a mistake. A key of a turn that is over does not count.
func _press(peer_id: int, in_turn: int, pressed: int) -> void:
	if peer_id != user or solved or letter == 0 or in_turn != turn:
		return
	_misses = 0
	if pressed != letter:
		_fail()
		return
	done += 1
	if InternetRules.is_done(done):
		_leave()
		_solve()
	else:
		_ask()


## Server only: the gun of the hand gets better, or the money when there is nothing to upgrade
## (N284-A).
func _reward(player: Player) -> void:
	if not player.gun.upgrader.upgrade_for_free():
		player.wallet.money += InternetRules.PRIZE


func _may_start(player: Player, slack := 0.0) -> bool:
	return _is_by(player, slack) and not player.has_hands_busy()


func _is_by(player: Player, slack := 0.0) -> bool:
	var distance := global_position.distance_to(player.global_position)
	return player.health.is_standing() and distance <= InternetRules.DISTANCE + slack


func _set_done(value: int) -> void:
	var more := value > done
	done = value
	if not is_node_ready():
		return
	_show_steps()
	if more and not Network.dedicated:
		var share := float(done) / InternetRules.KEYS
		_right_sound.pitch_scale = lerpf(LOW_PITCH, HIGH_PITCH, share)
		_right_sound.play()


func _set_wrong(value: bool) -> void:
	if value == wrong:
		return
	wrong = value
	if wrong and is_node_ready() and not Network.dedicated:
		_wrong_sound.play()


func _set_turn(value: int) -> void:
	turn = value
	_left = InternetRules.KEY_TIME


func _show_solved() -> void:
	_show_steps()
	changed.emit()


## The small lights in the middle: how many keys are done.
func _show_steps() -> void:
	for index in _steps.get_child_count():
		var lamp := _steps.get_child(index) as MeshInstance3D
		lamp.material_override = _on if index < done or solved else _off


## A light for each other puzzle, green when it is done, with the part it repairs (H59-A).
func _show_parts() -> void:
	var others := _others()
	for index in _parts.get_child_count():
		var part := _parts.get_child(index) as MeshInstance3D
		part.visible = index < others.size()
		if not part.visible:
			continue
		part.material_override = _on if others[index].solved else _missing
		(part.get_node("Name") as Label3D).text = others[index].part.to_upper()


func _glow(material: StandardMaterial3D, color: Color) -> void:
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 1.5


## The cabinet: the body, the equipment on the shelves and the cables hanging below.
func _build() -> void:
	var art := BlockArt.new()
	art.add(Vector3(0, 1.0, FRONT / 2.0 - 0.02), Vector3(0.84, 2.0, FRONT - 0.04), BODY)
	for side: float in [-1.0, 1.0]:
		var edge := Vector3(side * 0.4, 1.0, FRONT - 0.02)
		art.add(edge, Vector3(0.04, 2.0, 0.04), UNIT.lightened(0.15))
	for height: float in [0.72, 0.86, 1.0]:
		art.add(Vector3(0, height, FRONT - 0.02), Vector3(0.72, 0.1, 0.05), UNIT)
		for port in 8:
			var at := Vector3(-0.28 + port * 0.08, height - 0.01, FRONT + 0.006)
			art.add(at, Vector3(0.045, 0.035, 0.01), BODY)
	for index in 7:
		var x := -0.26 + index * 0.085
		var length := 0.3 + 0.09 * (index % 3)
		var color := CABLES[index % CABLES.size()]
		art.add(
			Vector3(x, 0.68 - length / 2.0, FRONT + 0.015), Vector3(0.022, length, 0.022), color
		)
	art.build()
	add_child(art)
