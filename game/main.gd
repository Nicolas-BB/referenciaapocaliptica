extends Node
## The match: the grey map, the players and the spawner that creates each player on every PC.
## Until PES-11 the game runs in Godot's offline mode: it is server 1, with nobody else (G1-A).

const PLAYER_SCENE := preload("res://game/player/player.tscn")

@onready var _players: Node3D = $Players
@onready var _spawn_points: Node3D = $World/SpawnPoints


func _ready() -> void:
	# Full screen only in the exported .exe; run from the editor, it stays a window (U3-A, J1-B).
	if not OS.has_feature("editor"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	if multiplayer.is_server():
		_spawn_player(multiplayer.get_unique_id())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_fullscreen"):
		_toggle_fullscreen()
		get_viewport().set_input_as_handled()


func _spawn_player(peer_id: int) -> void:
	var player := PLAYER_SCENE.instantiate() as Node3D
	player.name = str(peer_id)  # the player script reads its owner from the name
	var spawn_point := _spawn_points.get_child(0) as Node3D  # N1 for now
	player.transform = spawn_point.global_transform
	_players.add_child(player, true)


func _toggle_fullscreen() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
