class_name Barricade
extends Node3D
## An entry in an outside wall, where the zombies come in (RF-24, W8-A, W9-A): a window, with a
## dark frame, a hole in the wall, a little narrower (X15-A), or a broken glass, like the
## sliding doors of the balcony (W41-A, W47-A). The opening is cut out of the wall in the map,
## the broken glass too; this node brings the dark yard outside it (W10-A), where the zombies
## appear, and an invisible blocker in the opening, on a physics layer only the players collide
## with, so they never leave. The origin of the node is on the floor, in the middle of the
## opening, on the inner face of the wall, and +Z points inside.
## The horde draws the entry of each zombie, which walks in through it (Z30-A).
##
## The barricade has 5 brown boards (G17-A, X15-A). While there is one, a body on the
## "barricades" physics layer keeps the zombies out; the players and the shots do not see it
## (N33-A). The zombies tear the boards off (Z30-A, Z31-A). On the PC of each player: the text
## by the barricade (H16-A). On the server: a standing player holding E on the inside puts a
## board back every second, unless a colleague down is within reach to revive (K8-A), and the
## horde pays her (G18-A). The Synchronizer node sends the boards from the server to every PC
## when they change, the ones that join later included. Every PC plays the boards in 3D from
## that change (L25-A, N117-A): a crack for each board torn off, drawn between two, the wood
## breaking for the last one, and a hammer for each board put back (X163-A, X169-Ok).

## Server only: a player put a board back; the horde pays her (G18-A).
signal rebuilt(player: Player)

const GROUP := &"barricades"
const ZOMBIE_LAYER := 4  # physics layer 3: a zombie in the opening takes the place of a board
const TEAR_SOUNDS: Array[AudioStream] = [
	preload("res://assets/sounds/board_tear_1.ogg"),
	preload("res://assets/sounds/board_tear_2.ogg"),
]
const BREAK_SOUND := preload("res://assets/sounds/board_break.ogg")
const NAIL_SOUND := preload("res://assets/sounds/board_nail.ogg")
const JOIN_TIME := 1000  # ms after joining: the boards that come then make no sound

## A window, a hole in the wall or a broken glass: the same rules, another look (W8-A, W41-A).
@export var kind := BarricadeRules.Kind.WINDOW

## The boards still in place, from 0 to [constant BarricadeRules.BOARDS]. Set by the server.
var boards := BarricadeRules.BOARDS:
	set = _set_boards

var _progress := {}  # server only: peer id -> s holding E at this barricade
var _joined_at := -JOIN_TIME  # Time.get_ticks_msec() when this PC joined a match

@onready var _blocker_shape: BoxShape3D = ($Blocker/Shape as CollisionShape3D).shape
@onready var _boards_body: StaticBody3D = $BoardsBody
@onready var _boards_shape: CollisionShape3D = $BoardsBody/Shape
@onready var _boards: Node3D = $Boards
@onready var _frame: Node3D = $Frame
@onready var _prompt: KeyPrompt = $Hud/Prompt
@onready var _sound: AudioStreamPlayer3D = $Sound


func _ready() -> void:
	_sound.max_distance = WorldSoundRules.RANGE
	_sound.unit_size = WorldSoundRules.UNIT_SIZE
	multiplayer.connected_to_server.connect(_on_joined)
	var width := BarricadeRules.width(kind)
	_frame.visible = kind == BarricadeRules.Kind.WINDOW
	_blocker_shape.size.x = width
	(_boards_shape.shape as BoxShape3D).size.x = width
	var board := BarricadeRules.board_width(kind)
	_boards.scale.x = board / BarricadeRules.width(BarricadeRules.Kind.WINDOW)
	_prompt.visible = false
	_apply()


## Where a zombie of this entry appears, in the yard (W10-A).
func spawn_position() -> Vector3:
	return to_global(BarricadeRules.SPAWN_POINT)


## In front of the opening, outside: the first point of the way in (Z30-A).
func outside_position() -> Vector3:
	return to_global(BarricadeRules.OUTSIDE_POINT)


## Through the opening, inside: from here on, the zombie chases the players.
func inside_position() -> Vector3:
	return to_global(BarricadeRules.INSIDE_POINT)


## Server only: a zombie tore off one board (Z30-A).
func tear_off() -> void:
	if boards > 0:
		boards -= 1


## Server only, at a new match: whole again (N34-A).
func restore() -> void:
	boards = BarricadeRules.BOARDS
	_progress.clear()


func _physics_process(delta: float) -> void:
	_show_prompt()
	if multiplayer.is_server():
		_rebuild(delta)


## On the PC of each player: the text while she may rebuild (H16-A, K8-A).
func _show_prompt() -> void:
	var player := _local_player()
	var near := (
		player != null
		and Player.controls_enabled
		and player.revive_target == null  # a colleague down comes first (K8-A)
		and _may_rebuild(player)
	)
	_prompt.visible = near
	if near:
		_prompt.show_prompt(BarricadeRules.prompt(Options.key_name("interact"), boards))


## Server only: each player holding E here puts a board back every
## [constant BarricadeRules.REBUILD_TIME], at her own pace, faster for some classes (N233-A);
## letting go starts over (G17-A). A board never goes in while a zombie is passing through the
## opening.
func _rebuild(delta: float) -> void:
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		var id := player.name.to_int()
		if not player.reviving or not _may_rebuild(player) or _down_within_reach(player):
			_progress.erase(id)
			continue
		var pace := ClassRules.rebuild_pace(player.character)
		var held: float = _progress.get(id, 0.0) + delta * pace
		if held >= BarricadeRules.REBUILD_TIME and _zombie_in_opening():
			held = BarricadeRules.REBUILD_TIME  # goes in as soon as the opening is free
		elif held >= BarricadeRules.REBUILD_TIME:
			held -= BarricadeRules.REBUILD_TIME
			boards += 1
			rebuilt.emit(player)
		_progress[id] = held


## True while [param player] stands on the inside, within reach, and a board is missing.
func _may_rebuild(player: Player) -> bool:
	return (
		boards < BarricadeRules.BOARDS
		and player.health.is_standing()
		and BarricadeRules.can_rebuild(to_local(player.global_position))
	)


## True when a colleague down is within reach of [param player]: E revives her (K8-A).
func _down_within_reach(player: Player) -> bool:
	for other: Player in get_tree().get_nodes_in_group(Player.GROUP):
		if other == player or other.health.state != DownRules.State.DOWN:
			continue
		if DownRules.can_revive(player.global_position, other.global_position):
			return true
	return false


func _zombie_in_opening() -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _boards_shape.shape
	query.transform = _boards_body.global_transform
	query.collision_mask = ZOMBIE_LAYER
	return not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func _local_player() -> Player:
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		if player.is_multiplayer_authority():
			return player
	return null


func _set_boards(value: int) -> void:
	if value == boards:
		return
	var sound := WorldSoundRules.board_sound(boards, value)
	boards = value
	if is_node_ready():
		_apply()
		if not _just_joined():
			_play(sound)


func _play(sound: WorldSoundRules.Board) -> void:
	match sound:
		WorldSoundRules.Board.TEAR:
			_sound.stream = TEAR_SOUNDS.pick_random()
		WorldSoundRules.Board.BREAK:
			_sound.stream = BREAK_SOUND
		WorldSoundRules.Board.NAIL:
			_sound.stream = NAIL_SOUND
		_:
			return
	_sound.play()


func _on_joined() -> void:
	_joined_at = Time.get_ticks_msec()


## True right after this PC joined: the boards that come then are the state of the match.
func _just_joined() -> bool:
	return not multiplayer.is_server() and Time.get_ticks_msec() - _joined_at < JOIN_TIME


## The boards in place show, from the bottom up; with none left, the zombies pass (X15-A).
func _apply() -> void:
	for index in _boards.get_child_count():
		(_boards.get_child(index) as Node3D).visible = index < boards
	_boards_shape.set_deferred("disabled", boards == 0)
