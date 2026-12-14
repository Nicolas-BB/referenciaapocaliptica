extends Control
## The dedicated server panel: IP, port, version, the wave (H8-A) and who is connected, in
## place of the map (U2-C, A1-Ok). Each player who joins or leaves is also printed, so with
## --headless it shows in the terminal (B2-Ok).

@export var horde: Horde

var _players := {}  # peer id -> {"slot": int, "name": String, "character": int}

@onready var _address: Label = %Address
@onready var _version: Label = %Version
@onready var _wave: Label = %Wave
@onready var _players_title: Label = %PlayersTitle
@onready var _players_list: Label = %PlayersList
@onready var _close_button: Button = %CloseButton


func _ready() -> void:
	hide()
	_close_button.pressed.connect(_on_close_pressed)
	Network.player_registered.connect(_on_player_registered)
	Network.player_left.connect(_on_player_left)


## Called by the match when this PC becomes the dedicated server.
func open() -> void:
	var address := LocalAddress.shown(IP.get_local_addresses())
	var version := VersionRules.version_label(VersionRules.current())
	_address.text = "IP: %s · porta %d" % [address, Network.PORT]
	_version.text = version.left(1).to_upper() + version.substr(1)
	_refresh()
	horde.wave_changed.connect(_show_wave)
	show()
	print("Servidor dedicado aberto · %s · IP %s · porta %d" % [version, address, Network.PORT])


## Closing the server takes this PC back to the menu, and the players get the
## "server down" message (A4-Ok).
func _on_close_pressed() -> void:
	Network.leave_match()


func _on_player_registered(peer_id: int, player_name: String, slot: int, character: int) -> void:
	if not Network.dedicated:
		return
	_players[peer_id] = {"slot": slot, "name": player_name, "character": character}
	print("Entrou: %s (N%d)" % [player_name, slot + 1])
	_refresh()


func _on_player_left(peer_id: int) -> void:
	if not _players.has(peer_id):
		return
	var player: Dictionary = _players[peer_id]
	print("Saiu: %s (N%d)" % [player.name, player.slot + 1])
	_players.erase(peer_id)
	_refresh()


## Without players there is no wave, and the line hides.
func _show_wave(wave: int) -> void:
	_wave.text = "Onda %d" % wave
	_wave.visible = wave > 0


func _refresh() -> void:
	var players := _players.values()
	players.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.slot < b.slot)
	var lines := PackedStringArray()
	for player: Dictionary in players:
		lines.append(PlayerRules.player_line(player.slot, player.name, player.character))
	_players_title.text = PlayerRules.players_title(players.size())
	_players_list.text = "\n".join(lines)
