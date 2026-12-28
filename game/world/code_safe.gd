class_name CodeSafe
extends RegionPuzzle
## The puzzle of the mall (N279-A): a safe with the part of the antenna, and a code of 3 numbers on
## tags spread around the shops, among common prices. By the safe, E starts the typing: from then
## on the number keys go to the safe, and no longer change the gun, until the player walks away or
## taps E again. The keypad is one for the whole group. The origin is on the floor, against the
## wall; it faces +Z.
## On the server: the code, the keys and the clocks. The Synchronizer sends the tags, the numbers
## typed and the mistake.
## On every PC: the tags, the display and the door; for its player, the text and the keys.

const REQUEST_SLACK := 0.5  # m the server adds to the distance
const OPEN_TIME := 0.9  # s
const OPEN_ANGLE := -1.9  # rad
const PART_TIME := 3.0  # s the part stays in sight, before it is taken
const DISPLAY_COLOR := Color(0.5, 0.9, 1.0)
const WRONG_COLOR := Color(1.0, 0.2, 0.15)
const DONE_COLOR := Color(0.2, 1.0, 0.45)
const TAG_SCENE := preload("res://game/world/code_tag.tscn")
const DOORSTEP := Vector3(-1.2, 0.0, 1.4)  # of a shop: where the cat sits, off the way in
const CLUE_TIME := 15.0  # s with a player by a shop until the cat goes to the next one

## Its children are the [Shop]s that may have a tag. They must come before the safe in the map.
@export var shops: Node3D

## Set by the server only: the number of each tag, and its shop and place in the window, in pairs.
var code := PackedInt32Array():
	set = _set_code
var spots := PackedInt32Array():
	set = _set_spots
## The numbers typed so far.
var typed := PackedInt32Array():
	set = _set_typed
var wrong := false:
	set = _set_wrong

var _rng := RandomNumberGenerator.new()
var _left := 0.0  # server only: s until the numbers typed go away
var _typing := false  # only on the PC of the player at the keypad
var _tags: Array[CodeTag] = []
var _door_move: Tween

@onready var _door: Node3D = $Door
@onready var _part: Node3D = $Part
@onready var _display: Label3D = $Door/Display
@onready var _key_sound: AudioStreamPlayer3D = $Key
@onready var _wrong_sound: AudioStreamPlayer3D = $Wrong
@onready var _open_sound: AudioStreamPlayer3D = $Open
@onready var _prompt: KeyPrompt = $Hud/Prompt


func _ready() -> void:
	_prompt.visible = false
	for index in SafeRules.DIGITS:
		var tag := TAG_SCENE.instantiate() as CodeTag
		add_child(tag)
		_tags.append(tag)
	for sound: AudioStreamPlayer3D in [_key_sound, _wrong_sound, _open_sound]:
		sound.unit_size = WorldSoundRules.UNIT_SIZE
		sound.max_distance = WorldSoundRules.RANGE
	if multiplayer.is_server():
		_draw()
	_place_tags()
	_show_display()


func clear() -> void:
	super()
	_draw()


## The front of the shops with a tag, never the tag itself: to look for it is up to the group
## (N291-A).
func clues() -> Array[Vector3]:
	var fronts: Array[Vector3] = []
	if solved:
		return fronts
	for pair in floori(spots.size() / 2.0):
		fronts.append((shops.get_child(spots[pair * 2]) as Shop).to_global(DOORSTEP))
	return fronts


func steps() -> int:
	return typed.size()


## Nobody tells the server that a tag was read, so the cat goes round the shops.
func clue_time() -> float:
	return CLUE_TIME


## Server only: another code, in other shops.
func _draw() -> void:
	_rng.randomize()
	code = SafeRules.draw_code(_rng)
	var middles := PackedVector2Array()
	for shop: Shop in shops.get_children():
		middles.append(Vector2(shop.position.x, shop.position.z))
	spots = SafeRules.draw_spots(middles, Shop.TAG_PLACES, _rng)
	_forget()


func _forget() -> void:
	typed = PackedInt32Array()
	wrong = false


func _physics_process(delta: float) -> void:
	if multiplayer.is_server() and not solved and not typed.is_empty():
		_left -= delta
		if _left <= 0.0:
			_forget()
	_offer()


## On the PC of each player: the text by the safe, and the E that starts and ends the typing. A
## colleague down within reach comes first.
func _offer() -> void:
	_prompt.visible = false
	var player := Player.mine(get_tree())
	var free := player != null and Player.controls_enabled and _may_use(player)
	if not free or player.revive_target != null:
		_typing = false
		return
	if solved:
		_typing = false
	elif Input.is_action_just_pressed("interact"):
		_typing = not _typing
	_prompt.show_prompt(SafeRules.prompt(Options.key_name("interact"), _typing, wrong, solved))
	_prompt.visible = true


## The number keys, before the gun of the player sees them.
func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not _typing or key == null or not key.pressed or key.echo:
		return
	var digit := SafeRules.digit_of(key.physical_keycode)
	if digit < 0:
		digit = SafeRules.digit_of(key.keycode)
	if digit < 0:
		return
	get_viewport().set_input_as_handled()
	if multiplayer.is_server():
		_type(Player.mine(get_tree()), digit)
	else:
		_request_type.rpc_id(1, digit)


func _may_use(player: Player, slack := 0.0) -> bool:
	if not player.health.is_standing() or player.has_hands_busy():
		return false
	var distance := global_position.distance_to(player.global_position)
	return distance <= SafeRules.DISTANCE + slack


## Sent by the PC of a player to the server: "I press this number" (L15-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_type(digit: int) -> void:
	if multiplayer.is_server():
		_type(Player.of_peer(get_tree(), multiplayer.get_remote_sender_id()), digit)


## Server only: one more number; the last one opens the safe or is a mistake.
func _type(player: Player, digit: int) -> void:
	if player == null or solved or wrong or not _may_use(player, REQUEST_SLACK):
		return
	var after := SafeRules.type(typed, digit)
	if after == typed:
		return
	typed = after
	_left = SafeRules.FORGET_TIME
	if not SafeRules.is_full(typed):
		return
	if typed == code:
		_solve()
	else:
		wrong = true
		_left = SafeRules.WRONG_TIME


func _set_code(value: PackedInt32Array) -> void:
	code = value
	_place_tags()


func _set_spots(value: PackedInt32Array) -> void:
	spots = value
	_place_tags()


## Each tag in its shop, instead of the common price there.
func _place_tags() -> void:
	if not is_node_ready():
		return
	for index in shops.get_child_count():
		var taken := PackedInt32Array()
		for pair in floori(spots.size() / 2.0):
			if spots[pair * 2] == index:
				taken.append(spots[pair * 2 + 1])
		(shops.get_child(index) as Shop).leave_free(taken)
	for index in _tags.size():
		var known := index < code.size() and index * 2 + 1 < spots.size()
		_tags[index].visible = known
		if not known:
			continue
		var shop := shops.get_child(spots[index * 2]) as Shop
		var place := shop.tag_place(spots[index * 2 + 1])
		_tags[index].global_transform = shop.global_transform * place
		_tags[index].show_digit(code[index], index)


func _set_typed(value: PackedInt32Array) -> void:
	var more := value.size() > typed.size()
	typed = value
	if not is_node_ready():
		return
	_show_display()
	if more:
		_play(_key_sound)


func _set_wrong(value: bool) -> void:
	if value == wrong:
		return
	wrong = value
	if not is_node_ready():
		return
	_show_display()
	if wrong:
		_play(_wrong_sound)


func _show_display() -> void:
	_display.text = SafeRules.display(typed)
	_display.modulate = DISPLAY_COLOR
	if solved:
		_display.modulate = DONE_COLOR
	elif wrong:
		_display.modulate = WRONG_COLOR


func _play(sound: AudioStreamPlayer3D) -> void:
	if not Network.dedicated:
		sound.play()


## On every PC: the door opens, and the part is taken a little later; or it closes for a new match.
func _show_solved() -> void:
	_show_display()
	if _door_move != null:
		_door_move.kill()
	_part.visible = true
	if not solved:
		_door.rotation.y = 0.0
		return
	_play(_open_sound)
	_door_move = create_tween()
	_door_move.tween_property(_door, "rotation:y", OPEN_ANGLE, OPEN_TIME).set_trans(
		Tween.TRANS_CUBIC
	)
	_door_move.tween_interval(PART_TIME)
	_door_move.tween_callback(_part.hide)
