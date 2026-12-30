class_name KeepsakeBox
extends Node3D
## The secret puzzle that calls Fabiano (RF-34, E23-A): when the [InternetRack] of the map is
## solved, the three things of his appear, each one in another [KeepsakePlace], the
## [ClueScreen]s show the places, and the group takes the things to this box. It knows nothing of
## the map, and one with no rack never starts. The origin is on the floor; it faces +Z.
## On the server: who has each thing and where the others are; the Synchronizer sends it to every
## PC when it changes, and to who joins later. Who falls or leaves the match leaves them on the
## floor; on the bus, they go back to their places.
## On every PC: the things, the screens, the lamps, the icons and the sounds; for its player, the
## text and the tap on E.

const GROUP := &"keepsake_boxes"
const REQUEST_WAIT := 0.5  # s between two requests, while the answer of the server comes
const REQUEST_SLACK := 0.5  # m the server adds to the distances
const FLOOR_MASK := 1  # physics layer 1 (world): where a thing falls
const FALL := 6.0  # m under the player to look for the floor
const SPREAD := 0.45  # m between the things of who falls with more than one
const LAMP_OFF := Color(0.12, 0.14, 0.16)
const LAMP_ON := Color(1.0, 0.75, 0.25)
const FOUND := Color(1.0, 0.8, 0.35)
const MISSING := Color(0.6, 0.62, 0.65, 0.45)

## Set by the server only, always a whole new array, for the Synchronizer to see the change. The
## three are empty until the internet is back.
## For each thing: the number of its [KeepsakePlace].
var where := PackedInt32Array():
	set = _set_where
## For each thing: where it is on the floor, in the frame of this node.
var places := PackedVector3Array():
	set = _set_places
## For each thing: the peer id of who carries it, or KeepsakeRules.ON_FLOOR or IN_BOX.
var holders := PackedInt32Array():
	set = _set_holders

var _spots := PackedVector3Array()  # server only: the first place of each thing in this match
var _last := PackedVector3Array()  # server only: where each carried thing was, on the map
var _rode := PackedByteArray()  # server only: 1 when who carries it was on the bus
var _rng := RandomNumberGenerator.new()
var _request_wait := 0.0
var _on := StandardMaterial3D.new()
var _off := StandardMaterial3D.new()

@onready var _things: Node3D = $Things
@onready var _slots: Node3D = $Slots
@onready var _lamps: Node3D = $Lamps
@onready var _icons: Control = $Hud/Icons
@onready var _prompt: KeyPrompt = $Hud/Prompt
@onready var _pick_sound: AudioStreamPlayer3D = $Pick
@onready var _put_sound: AudioStreamPlayer3D = $Put


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	_prompt.visible = false
	_on.albedo_color = LAMP_ON
	_on.emission_enabled = true
	_on.emission = LAMP_ON
	_on.emission_energy_multiplier = 1.5
	_off.albedo_color = LAMP_OFF
	for sound: AudioStreamPlayer3D in [_pick_sound, _put_sound]:
		sound.unit_size = WorldSoundRules.UNIT_SIZE
		sound.max_distance = WorldSoundRules.RANGE
	_rng.randomize()
	_show_things()


## Server only, at a new match.
func clear() -> void:
	holders = PackedInt32Array()
	places = PackedVector3Array()
	where = PackedInt32Array()


func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		if holders.is_empty():
			if _is_open():
				_draw()
		else:
			_follow_carriers()
	_offer(delta)


## Server only: true with the internet back (E13-A).
func _is_open() -> bool:
	for puzzle: RegionPuzzle in get_tree().get_nodes_in_group(RegionPuzzle.GROUP):
		if puzzle is InternetRack:
			return puzzle.solved
	return false


## Server only: a place, and a point in it, for each thing.
func _draw() -> void:
	var all := KeepsakePlace.all(get_tree())
	if all.size() < KeepsakeRules.COUNT:
		return
	var at := PackedVector3Array()
	var numbers := PackedInt32Array()
	var free := PackedInt32Array()
	for index in KeepsakeRules.draw(all.size(), _rng):
		var place := all[index]
		var point := place.get_child(_rng.randi_range(0, place.get_child_count() - 1)) as Node3D
		at.append(to_local(point.global_position))
		numbers.append(place.number)
		free.append(KeepsakeRules.ON_FLOOR)
	_spots = at
	_last = at.duplicate()
	_rode.resize(KeepsakeRules.COUNT)
	where = numbers
	places = at.duplicate()
	holders = free


## Server only: the things of who fell or left the match go to the floor.
func _follow_carriers() -> void:
	for index in holders.size():
		if holders[index] <= 0:
			continue
		var player := Player.of_peer(get_tree(), holders[index])
		if player == null or not player.health.is_standing():
			_put_down(index)
		else:
			_last[index] = player.global_position
			_rode[index] = int(player.riding)


## Server only: to the floor where its player was, or back to its first place when it was on the
## bus or there is no floor.
func _put_down(index: int) -> void:
	var aside := Vector3(SPREAD, 0, 0).rotated(Vector3.UP, index * TAU / KeepsakeRules.COUNT)
	var from := _last[index] + aside + Vector3.UP * 0.5
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * FALL, FLOOR_MASK)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var at := _spots[index] if _rode[index] == 1 or hit.is_empty() else to_local(hit.position)
	var spread := places.duplicate()
	spread[index] = at
	places = spread
	_give(index, KeepsakeRules.ON_FLOOR)


func _give(index: int, holder: int) -> void:
	var now := holders.duplicate()
	now[index] = holder
	holders = now


## On the PC of each player: the text and the tap on E. A colleague down comes first.
func _offer(delta: float) -> void:
	_request_wait -= delta
	_prompt.visible = false
	var player := Player.mine(get_tree())
	if holders.is_empty() or player == null or not Player.controls_enabled:
		return
	if not _may_act(player) or player.revive_target != null:
		return
	var carried := holders.count(player.name.to_int())
	var index := KeepsakeRules.closest(holders, places, to_local(player.global_position))
	var by_box := _is_by(player) and not KeepsakeRules.is_full(holders)  # then it is the Siege
	if index < 0 and not by_box:
		return
	var asks := index >= 0 or carried > 0
	var text := (
		KeepsakeRules.pick_text(index) if index >= 0 else KeepsakeRules.box_text(holders, carried)
	)
	_prompt.show_prompt([Options.key_name("interact") if asks else "", text])
	_prompt.visible = true
	if not asks or _request_wait > 0.0 or not Input.is_action_just_pressed("interact"):
		return
	_request_wait = REQUEST_WAIT
	if multiplayer.is_server():
		_use(player)
	else:
		_request_use.rpc_id(1)


## Sent by the PC of a player to the server: "I take the thing by me, or put mine in the box".
@rpc("any_peer", "call_remote", "reliable")
func _request_use() -> void:
	if not multiplayer.is_server():
		return
	var player := Player.of_peer(get_tree(), multiplayer.get_remote_sender_id())
	if player != null:
		_use(player)


## Server only: the closest thing goes to the pocket of [param player]; with none by her, all the
## ones she has go to the box.
func _use(player: Player) -> void:
	if not _may_act(player):
		return
	var peer_id := player.name.to_int()
	var feet := to_local(player.global_position)
	var index := KeepsakeRules.closest(holders, places, feet, REQUEST_SLACK)
	if index >= 0:
		_last[index] = player.global_position
		_rode[index] = 0
		_give(index, peer_id)
	elif _is_by(player, REQUEST_SLACK) and holders.has(peer_id):
		var now := holders.duplicate()
		for thing in now.size():
			if now[thing] == peer_id:
				now[thing] = KeepsakeRules.IN_BOX
		holders = now


func _may_act(player: Player) -> bool:
	return player.health.is_standing() and not player.riding and not player.has_hands_busy()


func _is_by(player: Player, slack := 0.0) -> bool:
	var distance := global_position.distance_to(player.global_position)
	return distance <= KeepsakeRules.BOX_DISTANCE + slack


func _set_where(value: PackedInt32Array) -> void:
	where = value
	if is_node_ready():
		_show_screens()


func _set_places(value: PackedVector3Array) -> void:
	places = value
	if is_node_ready():
		_show_things()


func _set_holders(value: PackedInt32Array) -> void:
	var before := holders
	holders = value
	if not is_node_ready():
		return
	_show_things()
	if Network.dedicated or before.size() != holders.size():
		return
	for index in holders.size():
		if before[index] == KeepsakeRules.ON_FLOOR and holders[index] > 0:
			_pick_sound.position = places[index]
			_pick_sound.play()
		elif before[index] != KeepsakeRules.IN_BOX and holders[index] == KeepsakeRules.IN_BOX:
			_put_sound.play()


func _show_screens() -> void:
	for screen: ClueScreen in get_tree().get_nodes_in_group(ClueScreen.GROUP):
		var place: KeepsakePlace = null
		if screen.order < where.size():
			place = KeepsakePlace.numbered(get_tree(), where[screen.order])
		screen.show_picture(place.picture if place != null else null)


## The things on the floor, with their glow, and in the box, with its lamps, and the icons of the
## ones found, which only show after the first one: until then, it is a secret (H73-A).
func _show_things() -> void:
	var known := false
	for index in KeepsakeRules.COUNT:
		var thing := _things.get_child(index) as Node3D
		var holder := holders[index] if index < mini(holders.size(), places.size()) else 1
		var boxed := holder == KeepsakeRules.IN_BOX
		thing.visible = boxed or holder == KeepsakeRules.ON_FLOOR
		(thing.get_node("Glow") as Node3D).visible = holder == KeepsakeRules.ON_FLOOR
		if boxed:
			thing.transform = (_slots.get_child(index) as Node3D).transform
		elif thing.visible:
			thing.transform = Transform3D(Basis(Vector3.UP, index * 2.1), places[index])
		(_lamps.get_child(index) as MeshInstance3D).material_override = _on if boxed else _off
		var found := KeepsakeRules.is_found(holders, index)
		(_icons.get_child(index) as CanvasItem).modulate = FOUND if found else MISSING
		known = known or found
	_icons.visible = known and not Network.dedicated
