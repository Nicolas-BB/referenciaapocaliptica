class_name BusStop
extends Node3D
## A stop of the bus (N206-A): the sign with its name and the button that calls the bus, and the
## places where the spectators come back near the group (N213-A). Any map with a [Bus] may have
## them; both find each other by their groups. The origin of the node is on the floor, under the
## button.
## On the PC of each player: the light of the button (H54-A), the text by it and a tap on E. On the
## server: it checks the player and tells the bus.

const GROUP := &"bus_stops"
const DISTANCE := 2.0  # m from the button to use it
const REQUEST_WAIT := 0.5  # s between two requests, while the answer of the server comes
const REQUEST_SLACK := 0.5  # m the server adds to the distance: it knows the owner's position
## The colors of the button, in the order of [enum BusTrip.Light].
const LIGHTS: Array[Color] = [
	Color(0.05, 0.06, 0.06),
	Color(0.2, 1.0, 0.45),
	Color(1.0, 0.75, 0.1),
	Color(1.0, 0.12, 0.1),
]

## Its place in the lap, from 0 to [constant BusRules.STOPS] - 1 (W51-B).
@export var number := 0
## The name of the place, on the sign and in the texts of the bus (W53-Ok).
@export var title := ""

var _request_wait := 0.0
var _shown_light := -1
var _light := StandardMaterial3D.new()
var _puzzle_light := StandardMaterial3D.new()

@onready var _puzzle_lamp: MeshInstance3D = $PuzzleLamp
@onready var _prompt: KeyPrompt = $Hud/Prompt
@onready var _spawns: Node3D = $Spawns


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	_prompt.visible = false
	($Sign as Label3D).text = title.to_upper()
	_light.emission_enabled = true
	_light.emission_energy_multiplier = 1.2
	($Button as MeshInstance3D).material_override = _light
	_puzzle_light.emission_enabled = true
	_puzzle_light.emission_energy_multiplier = 1.5
	_puzzle_lamp.material_override = _puzzle_light


## The names of the stops of the map of [param tree], in the order of the lap.
static func titles(tree: SceneTree) -> PackedStringArray:
	var names := PackedStringArray()
	names.resize(BusRules.STOPS)
	for stop: BusStop in tree.get_nodes_in_group(GROUP):
		names[stop.number] = stop.title
	return names


## Where the player of [param slot] comes back (N213-A).
func spawn_point(slot: int) -> Transform3D:
	return (_spawns.get_child(slot) as Node3D).global_transform


func _physics_process(delta: float) -> void:
	_request_wait -= delta
	var bus := get_tree().get_first_node_in_group(Bus.GROUP) as Bus
	if bus != null:
		_show_light(bus.light(number))
	_show_puzzle()
	var player := Player.mine(get_tree())
	_prompt.visible = false
	if bus == null or player == null or not Player.controls_enabled or not _can_use(player):
		return
	var line := bus.trip.stop_prompt(Options.key_name("interact"), number)
	if line.is_empty() or bus.charter != null:
		return
	_prompt.visible = true
	_prompt.show_prompt(line)
	if _request_wait > 0.0 or not Input.is_action_just_pressed("interact"):
		return
	_request_wait = REQUEST_WAIT
	if multiplayer.is_server():
		bus.call_to(number)
	else:
		_request_call.rpc_id(1)


func _show_light(light: BusTrip.Light) -> void:
	if light == _shown_light:
		return
	_shown_light = light
	_light.albedo_color = LIGHTS[light]
	_light.emission = LIGHTS[light]


## The lamp over the sign (H59-A): red while there is a puzzle to solve here, green when it is done,
## none with no puzzle.
func _show_puzzle() -> void:
	var puzzle := RegionPuzzle.at_stop(get_tree(), number)
	_puzzle_lamp.visible = puzzle != null
	if puzzle == null:
		return
	var color := LIGHTS[BusTrip.Light.FREE] if puzzle.solved else LIGHTS[BusTrip.Light.AWAY]
	if color != _puzzle_light.emission:
		_puzzle_light.albedo_color = color
		_puzzle_light.emission = color


## Sent by the PC of a player to the server: "bring the bus here" (N206-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_call() -> void:
	if not multiplayer.is_server():
		return
	var bus := get_tree().get_first_node_in_group(Bus.GROUP) as Bus
	var player := Player.of_peer(get_tree(), multiplayer.get_remote_sender_id())
	if bus != null and player != null and _can_use(player, REQUEST_SLACK):
		bus.call_to(number)


## Standing by the button, with no colleague down within reach: she comes first (K7-A).
func _can_use(player: Player, slack := 0.0) -> bool:
	return (
		player.health.is_standing()
		and player.revive_target == null
		and global_position.distance_to(player.global_position) <= DISTANCE + slack
	)
