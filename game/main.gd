extends Node
## The match: the office map, the players, the spawner that creates each player on every PC,
## the zombies with their horde (F7-A), and the main menu as a layer on top (F6-A).
## The menu hides when this PC enters a match.
## Leaving the match reloads this whole scene (L8-A).

const PLAYER_SCENE := preload("res://game/player/player.tscn")
## The tool to mark places of the map (PES-45). Only the path, not a preload: the exported game
## does not have this file.
const PING_MODE := "res://game/dev/ping_mode.tscn"
## The hall with the bus, in the place of the office (PES-49). Only the path: the normal game
## never loads it.
const BUS_TEST_MAP := "res://game/world/bus_test_map.tscn"
const MUSIC_FADE_TIME := 1.0  # s for the music of the menu to go away in a match (N125-A)

## True when the game was opened with the command of the bus test (F26-A).
var _bus_test := BusRules.test_requested(OS.get_cmdline_user_args())

@onready var _players: Node3D = $Players
@onready var _spawner: MultiplayerSpawner = $PlayerSpawner
@onready var _spawn_points: Node3D = $World/SpawnPoints
@onready var _host_address: Label = $HostAddress
@onready var _esc_menu: Control = $EscMenu
@onready var _server_panel: Control = $ServerPanel
@onready var _menu: MainMenu = $MainMenu
@onready var _backdrop: MenuBackdrop = $MenuBackdrop  # the office behind the menu (X133-C)
@onready var _menu_music: AudioStreamPlayer = $MenuMusic
@onready var _horde: Horde = $Horde
@onready var _game_over: GameOver = $GameOver


func _enter_tree() -> void:
	if _bus_test and not $World.has_node("Bus"):
		_swap_map()


func _ready() -> void:
	get_viewport().disable_3d = false  # the dedicated server turned it off before a reload
	_spawner.spawn_function = _create_player
	Network.match_started.connect(_on_match_started)
	Network.player_registered.connect(_spawn_player)
	Network.player_left.connect(_remove_player)
	# Test scripts (run with -s) give the scene tree a script of their own: no server there.
	if DisplayServer.get_name() == "headless" and get_tree().get_script() == null:
		_start_headless_server.call_deferred()
	if OS.has_feature("editor") and not _bus_test:
		_add_ping_mode()
	# The tour behind the menu needs the office: not in the test of the bus, nor drawn headless.
	if DisplayServer.get_name() != "headless" and not _bus_test:
		_menu.character_changed.connect(_backdrop.show_character)
		_backdrop.start(_menu.character())


## The hall with the bus takes the place of the office, before the rest of the match is ready.
func _swap_map() -> void:
	$World.free()
	var map := (load(BUS_TEST_MAP) as PackedScene).instantiate()
	map.name = "World"
	add_child(map)
	move_child(map, 0)
	var spawn_points := map.get_node("SpawnPoints") as Node3D
	($Horde as Horde).player_spawn_points = spawn_points
	($GameOver as GameOver).spawn_points = spawn_points


## Only on the development PC, running from the project (F25-A).
func _add_ping_mode() -> void:
	var ping_mode := (load(PING_MODE) as PackedScene).instantiate()
	ping_mode.set("world", $World)
	ping_mode.set("players", _players)
	ping_mode.set("horde", _horde)
	add_child(ping_mode)


## Run with --headless, the game is a dedicated server right away (B1-A).
func _start_headless_server() -> void:
	var error := Network.host_dedicated()
	if not error.is_empty():
		printerr(error)
		get_tree().quit(1)


func _on_match_started() -> void:
	_menu.hide()
	_backdrop.stop()
	_fade_menu_music()
	if multiplayer.is_server():
		if not _bus_test:  # no zombies in the test of the bus (W45-A)
			_horde.open()
		_game_over.open()
	if Network.dedicated:
		get_viewport().disable_3d = true  # the map stays loaded for the server, not drawn (A2-A)
		_server_panel.open()
		return
	_esc_menu.enabled = true
	if multiplayer.is_server():
		_show_host_address()


## The music of the menu goes away little by little. Leaving the match loads this scene again,
## and the music starts with it (X139-A, N125-A).
func _fade_menu_music() -> void:
	var tween := create_tween()
	tween.tween_property(_menu_music, "volume_linear", 0.0, MUSIC_FADE_TIME)
	tween.tween_callback(_menu_music.stop)


## Only the host sees its own IP, so the others can type it (O4-Ok).
func _show_host_address() -> void:
	var shown := LocalAddress.shown(IP.get_local_addresses())
	_host_address.text = "Seu IP: %s · porta %d" % [shown, Network.PORT]
	_host_address.show()


## Server only. The spawner sends this small package to every PC, the ones that join later
## included, and each PC builds the player from it with _create_player.
func _spawn_player(peer_id: int, player_name: String, slot: int, character: int) -> void:
	_spawner.spawn(
		{"peer_id": peer_id, "player_name": player_name, "slot": slot, "character": character}
	)


## Runs on every PC: builds a player from the package the server sent (O2-Ok).
func _create_player(data: Dictionary) -> Node:
	var player := PLAYER_SCENE.instantiate() as Player
	player.name = str(data.peer_id)  # the player script reads its owner from the name
	player.player_name = data.player_name
	player.slot = data.slot
	player.character = data.character  # L22-A
	player.transform = (_spawn_points.get_child(data.slot) as Node3D).global_transform
	return player


## Server only. The spawner removes the player on every PC too (F4-A).
func _remove_player(peer_id: int) -> void:
	var player := _players.get_node_or_null(str(peer_id))
	if player:
		player.queue_free()
