extends Node
## The match: the grey map, the players, the spawner that creates each player on every PC,
## and the main menu as a layer on top (F6-A). The menu hides when this PC enters a match.

const PLAYER_SCENE := preload("res://game/player/player.tscn")

@onready var _players: Node3D = $Players
@onready var _spawner: MultiplayerSpawner = $PlayerSpawner
@onready var _spawn_points: Node3D = $World/SpawnPoints
@onready var _host_address: Label = $HostAddress
@onready var _menu: Control = $MainMenu


func _ready() -> void:
	_spawner.spawn_function = _create_player
	Network.match_started.connect(_on_match_started)
	Network.player_registered.connect(_spawn_player)
	Network.player_left.connect(_remove_player)


func _on_match_started() -> void:
	_menu.hide()
	if multiplayer.is_server():
		_show_host_address()


## Only the host sees its own IP, so the others can type it (O4-Ok).
func _show_host_address() -> void:
	var addresses := LocalAddress.local_ipv4s(IP.get_local_addresses())
	var shown := ", ".join(addresses) if not addresses.is_empty() else "nenhum IP de rede local"
	_host_address.text = "Seu IP: %s · porta %d" % [shown, Network.PORT]
	_host_address.show()


## Server only. The spawner sends this small package to every PC, the ones that join later
## included, and each PC builds the player from it with _create_player.
func _spawn_player(peer_id: int, player_name: String, slot: int) -> void:
	_spawner.spawn({"peer_id": peer_id, "player_name": player_name, "slot": slot})


## Runs on every PC: builds a player from the package the server sent (O2-Ok).
func _create_player(data: Dictionary) -> Node:
	var player := PLAYER_SCENE.instantiate() as Player
	player.name = str(data.peer_id)  # the player script reads its owner from the name
	player.player_name = data.player_name
	player.slot = data.slot
	player.transform = (_spawn_points.get_child(data.slot) as Node3D).global_transform
	return player


## Server only. The spawner removes the player on every PC too (F4-A).
func _remove_player(peer_id: int) -> void:
	var player := _players.get_node_or_null(str(peer_id))
	if player:
		player.queue_free()
