class_name FuelGenerator
extends RegionPuzzle
## The puzzle of the gas station (N277-A): a generator with no fuel, and three cans spread over the
## places of [member spots], other ones in each match. Who carries a can has her hands busy: she
## only walks, and does not shoot. The origin is on the floor, in the middle of the generator.
## On the server: who has each can and where the others are; the Synchronizer sends it to every PC
## when it changes, and to who joins later. A can falls where its player falls or leaves the match,
## and goes back to its place when she takes it into the bus or too far (FuelRules.FAR).
## On every PC: the cans, the lights and the sounds; for its player, the text, the tap on E to pick
## up, E held to pour, and the click to put down.

const REQUEST_WAIT := 0.5  # s between two requests, while the answer of the server comes
const REQUEST_SLACK := 0.5  # m the server adds to the distances
const FLOOR_MASK := 1  # physics layer 1 (world): where a can falls
const FALL := 6.0  # m under the player to look for the floor
const HINT_TIME := 4.0  # s with the text that says how to put it down
const IN_VIEW := Vector3(0.0, -0.78, -0.85)  # of the camera of who carries it
const IN_HANDS := Vector3(0.0, 0.72, -0.42)  # of the body, as the others see it
const LAMP_OFF := Color(0.9, 0.1, 0.05)
const LAMP_ON := Color(0.2, 1.0, 0.45)
const START_FADE := 1.0  # s from the sound of the start to the one of the engine

## Its children are the places where a can may be, three or more, wherever the map wants them.
@export var spots: Node3D

## Set by the server only, always a whole new array, for the Synchronizer to see the change.
## For each can: the peer id of who carries it, or FuelRules.ON_FLOOR or FuelRules.POURED.
var holders := PackedInt32Array():
	set = _set_holders
## For each can: where it is on the floor, in the frame of this node.
var places := PackedVector3Array():
	set = _set_places
## s of the pouring going on.
var progress := 0.0

var _spots := PackedInt32Array()  # server only: the place of each can in this match
var _last := PackedVector3Array()  # server only: where each carried can was, on the map
var _rng := RandomNumberGenerator.new()
var _request_wait := 0.0
var _hint_left := 0.0
var _click_ready := false  # the click that shot before the pick does not put it down
var _was_carrying := false
var _light := StandardMaterial3D.new()

@onready var _cans: Node3D = $Cans
@onready var _lamp: MeshInstance3D = $Lamp
@onready var _start_sound: AudioStreamPlayer3D = $Start
@onready var _engine: AudioStreamPlayer3D = $Engine
@onready var _pour_sound: AudioStreamPlayer3D = $Pour
@onready var _prompt: KeyPrompt = $Hud/Prompt
@onready var _bar: ProgressBar = $Hud/Bar


func _ready() -> void:
	_prompt.visible = false
	_bar.visible = false
	_bar.max_value = FuelRules.POUR_TIME
	_light.emission_enabled = true
	_lamp.material_override = _light
	(_engine.stream as AudioStreamOggVorbis).loop = true
	for sound: AudioStreamPlayer3D in [_start_sound, _engine, _pour_sound]:
		sound.unit_size = WorldSoundRules.UNIT_SIZE
		sound.max_distance = WorldSoundRules.RANGE
	if multiplayer.is_server():
		_draw()
	_show_lamp()


## True when the player of the PC [param peer_id] carries a can, on every PC.
static func is_carried_by(tree: SceneTree, peer_id: int) -> bool:
	for puzzle: RegionPuzzle in tree.get_nodes_in_group(GROUP):
		if puzzle is FuelGenerator and (puzzle as FuelGenerator).holders.has(peer_id):
			return true
	return false


func clear() -> void:
	super()
	progress = 0.0
	_draw()


## The generator while somebody carries a can; if not, the ones on the floor (N291-A).
func clues() -> Array[Vector3]:
	var found: Array[Vector3] = []
	for index in holders.size():
		if holders[index] > 0:
			return [front()]
		if holders[index] == FuelRules.ON_FLOOR:
			found.append(to_global(places[index]))
	return found


func steps() -> int:
	var carried := FuelRules.CANS - holders.count(FuelRules.ON_FLOOR) - FuelRules.poured(holders)
	return FuelRules.poured(holders) * 2 + carried


## Server only: other places for the cans.
func _draw() -> void:
	_rng.randomize()
	_spots = FuelRules.draw_spots(spots.get_child_count(), _rng)
	var at := PackedVector3Array()
	var free := PackedInt32Array()
	for spot in _spots:
		at.append(_spot(spot))
		free.append(FuelRules.ON_FLOOR)
	_last = at.duplicate()
	places = at
	holders = free


func _spot(index: int) -> Vector3:
	return to_local((spots.get_child(index) as Node3D).global_position)


func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		_follow_carriers()
		_pour(delta)
	_offer(delta)


func _process(_delta: float) -> void:
	for index in holders.size():
		if holders[index] > 0:
			_show_carried(_cans.get_child(index) as Node3D, holders[index])
	var pouring := progress > 0.0
	if pouring != _pour_sound.playing and not Network.dedicated:
		if pouring:
			_pour_sound.play()
		else:
			_pour_sound.stop()


## Server only: a can whose player fell, left, got on the bus or went too far leaves her hands.
func _follow_carriers() -> void:
	for index in holders.size():
		if holders[index] <= 0:
			continue
		var player := Player.of_peer(get_tree(), holders[index])
		if player == null or not player.health.is_standing():
			_put_down(index, _last[index])
		elif player.riding or _is_far(player.global_position):
			_leave(index, _spot(_spots[index]))
		else:
			_last[index] = player.global_position


func _is_far(point: Vector3) -> bool:
	return global_position.distance_to(point) > FuelRules.FAR


## Server only: who carries a can and holds E by the generator pours it, one player at a time.
func _pour(delta: float) -> void:
	var index := _pouring()
	var after := FuelRules.pour_progress(progress, index >= 0, delta)
	if after >= FuelRules.POUR_TIME:
		after = 0.0
		var now := holders.duplicate()
		now[index] = FuelRules.POURED
		holders = now
		if FuelRules.is_full(holders):
			_solve()
	progress = after


## Server only: the first can being poured, or -1.
func _pouring() -> int:
	for index in holders.size():
		if holders[index] <= 0:
			continue
		var player := Player.of_peer(get_tree(), holders[index])
		if player != null and player.reviving and _by_generator(player, REQUEST_SLACK):
			return index
	return -1


func _by_generator(player: Player, slack := 0.0) -> bool:
	return global_position.distance_to(player.global_position) <= FuelRules.POUR_DISTANCE + slack


## Server only: the can falls to the floor under [param point], or goes back to its place when
## there is no floor.
func _put_down(index: int, point: Vector3) -> void:
	var from := point + Vector3.UP * 0.5
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * FALL, FLOOR_MASK)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	_leave(index, _spot(_spots[index]) if hit.is_empty() else to_local(hit.position))


func _leave(index: int, at: Vector3) -> void:
	var where := places.duplicate()
	where[index] = at
	places = where
	var now := holders.duplicate()
	now[index] = FuelRules.ON_FLOOR
	holders = now


## On the PC of each player: the text and what she asks for. A colleague down comes first.
func _offer(delta: float) -> void:
	_request_wait -= delta
	_hint_left -= delta
	_prompt.visible = false
	_bar.visible = false
	var player := Player.mine(get_tree())
	var carrying := player != null and holders.has(player.name.to_int())
	if carrying and not _was_carrying:
		_hint_left = HINT_TIME
		_click_ready = false
	_was_carrying = carrying
	if player == null or not Player.controls_enabled or not player.health.is_standing():
		return
	if player.revive_target != null:
		return
	if carrying:
		_offer_carrier(player)
	elif not player.has_hands_busy():
		_offer_free(player)


func _offer_carrier(player: Player) -> void:
	var pouring := player.reviving and progress > 0.0
	if _by_generator(player, REQUEST_SLACK if pouring else 0.0):  # as far as the server lets her
		_bar.visible = pouring
		_bar.value = progress
		if pouring:
			_write("", "Despejando o combustível")
		else:
			_write(Options.key_name("interact"), "Segure para despejar o combustível")
	elif _hint_left > 0.0:
		_write("", "Leve ao gerador · clique para soltar")
	if Input.is_action_just_pressed("shoot"):
		_click_ready = true
	elif Input.is_action_just_released("shoot") and _click_ready and _request_wait <= 0.0:
		_request_wait = REQUEST_WAIT  # on the release, so that the same click does not shoot
		if multiplayer.is_server():
			_drop(player)
		else:
			_request_drop.rpc_id(1)


func _offer_free(player: Player) -> void:
	var index := FuelRules.closest(holders, places, to_local(player.global_position))
	if index < 0:
		if _by_generator(player):
			_write("", FuelRules.generator_text(holders))
		return
	_write(Options.key_name("interact"), "Pegar o galão de combustível")
	if _request_wait > 0.0 or not Input.is_action_just_pressed("interact"):
		return
	_request_wait = REQUEST_WAIT
	if multiplayer.is_server():
		_pick(player)
	else:
		_request_pick.rpc_id(1)


func _write(key: String, text: String) -> void:
	_prompt.show_prompt([key, text])
	_prompt.visible = true


## Sent by the PC of a player to the server: "I want to pick up the can by me" (L15-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_pick() -> void:
	var player := _sender()
	if player != null:
		_pick(player)


## Sent by the PC of a player to the server: "I put my can down".
@rpc("any_peer", "call_remote", "reliable")
func _request_drop() -> void:
	var player := _sender()
	if player != null:
		_drop(player)


## Server only: the player of the PC that sent the request on its way, or null.
func _sender() -> Player:
	if not multiplayer.is_server():
		return null
	return Player.of_peer(get_tree(), multiplayer.get_remote_sender_id())


## Server only: the closest can goes to the hands of [param player], if they are free.
func _pick(player: Player) -> void:
	if not player.health.is_standing() or player.has_hands_busy() or player.riding:
		return
	var feet := to_local(player.global_position)
	var index := FuelRules.closest(holders, places, feet, REQUEST_SLACK)
	if index < 0:
		return
	_last[index] = player.global_position
	var now := holders.duplicate()
	now[index] = player.name.to_int()
	holders = now


## Server only.
func _drop(player: Player) -> void:
	var index := holders.find(player.name.to_int())
	if index >= 0:
		_put_down(index, player.global_position)


func _set_holders(value: PackedInt32Array) -> void:
	holders = value
	if is_node_ready():
		_show_cans()


func _set_places(value: PackedVector3Array) -> void:
	places = value
	if is_node_ready():
		_show_cans()


## The cans on the floor, and the small lights of the generator, one for each can poured.
func _show_cans() -> void:
	for index in mini(holders.size(), places.size()):
		var can := _cans.get_child(index) as Node3D
		can.visible = holders[index] != FuelRules.POURED
		if holders[index] == FuelRules.ON_FLOOR:
			can.transform = Transform3D(Basis(Vector3.UP, index * 2.1), places[index])
	var poured := FuelRules.poured(holders)
	for index in $Gauge.get_child_count():
		($Gauge.get_child(index) as Node3D).visible = index < poured


## Every frame, over the camera of who carries it or in front of the body of the others.
func _show_carried(can: Node3D, peer_id: int) -> void:
	var player := Player.of_peer(get_tree(), peer_id)
	if player == null:
		return
	if player.is_multiplayer_authority():
		var camera := player.get_node("Camera3D") as Camera3D
		can.global_transform = camera.global_transform * Transform3D(Basis.IDENTITY, IN_VIEW)
	else:
		can.global_transform = player.global_transform * Transform3D(Basis.IDENTITY, IN_HANDS)


func _show_lamp() -> void:
	var color := LAMP_ON if solved else LAMP_OFF
	_light.albedo_color = color
	_light.emission = color


## On every PC: the engine starts and keeps on, or stops for a new match.
func _show_solved() -> void:
	_show_lamp()
	_start_sound.stop()
	_engine.stop()
	if not solved or Network.dedicated:
		return
	_start_sound.play()
	await get_tree().create_timer(_start_sound.stream.get_length() - START_FADE).timeout
	if solved and not _engine.playing:
		_engine.play()
