class_name GameOver
extends CanvasLayer
## The end of the match (N6-A, N10-A, F10-A). On the server: when there are players and none
## of them is standing, the zombies go away at once, the end screen shows for
## [constant DownRules.GAME_OVER_TIME] s, and then everybody goes back standing to their
## slot, with full health, no coffee, only the pistol, full ammo and the money of the start, and the
## waves start again from wave 1 (N17-A, N25-A, N31-A).
## On the other PCs: only the screen, "FIM DE JOGO", "Vocês chegaram à onda 7" and
## "Recomeçando em 5" (N16-A, H9-A).
## The escape in the bus ends it too, with the [Victory] screen in the place of this one (RF-36).

@export var players: Node3D
@export var horde: Horde
@export var spawn_points: Node3D

var _restart_left := 0.0  # server only: s until the new match; more than 0 while it shows
var _shown_left := 0.0  # s of the countdown on the screen
var _time := 0.0  # server only: s of this match

@onready var _screen: Control = $Screen
@onready var _reached: Label = $Screen/Reached
@onready var _countdown: Label = $Screen/Countdown
@onready var _victory: Victory = $Victory


func _ready() -> void:
	_screen.hide()
	set_physics_process(false)
	set_process(false)


## Server only, when the match opens.
func open() -> void:
	for escape: Escape in get_tree().get_nodes_in_group(Escape.GROUP):
		if not escape.won.is_connected(_win):
			escape.won.connect(_win)
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	if _restart_left > 0.0:
		_restart_left -= delta
		if _restart_left <= 0.0:
			_restart()
		return
	_time = _time + delta if players.get_child_count() > 0 else 0.0
	var states: Array[int] = []
	for player: Player in players.get_children():
		states.append(player.health.state)
	if DownRules.is_game_over(states):
		_end()


func _end() -> void:
	_show.rpc(_stop(DownRules.GAME_OVER_TIME))


## The bus is out of the city with everybody in it (E24-A).
func _win() -> void:
	var names := PackedStringArray()
	var tallies: Array[Tally] = []
	for player: Player in players.get_children():
		names.append(player.player_name)
		tallies.append(player.tally)
	_show_victory.rpc(_stop(Victory.TIME), _time, Tally.table(names, tallies))


## The match stops, to start again [param seconds] from now. Returns the wave it got to.
func _stop(seconds: float) -> int:
	_restart_left = seconds
	var reached := horde.reached_wave()  # before the halt, which clears the wave
	horde.halt()
	for player: Player in players.get_children():
		player.health.frozen = true  # everybody stays as they are (N17-A)
	return reached


func _restart() -> void:
	_time = 0.0
	for player: Player in players.get_children():
		player.tally.clear()
		player.coffees.reset()  # before the health, which fills up to what they allow
		player.medkits.reset()
		player.healer.reset()
		player.builder.reset()
		player.rally.reset()
		player.health.reset()
		player.wallet.reset()  # N25-A
		player.gun.reset()  # only the pistol (N31-A), before the respawn fills its ammo
		player.respawn((spawn_points.get_child(player.slot) as Node3D).global_transform)
	horde.resume()
	_hide.rpc()


@rpc("authority", "call_local", "reliable")
func _show(reached: int) -> void:
	if Network.dedicated:
		return  # the server panel stays as it is
	_reached.text = "Vocês chegaram à onda %d" % reached
	_shown_left = DownRules.GAME_OVER_TIME
	_process(0.0)
	_screen.show()
	set_process(true)


@rpc("authority", "call_local", "reliable")
func _show_victory(reached: int, seconds: float, lines: Array) -> void:
	if not Network.dedicated:
		_victory.open(reached, seconds, lines)


@rpc("authority", "call_local", "reliable")
func _hide() -> void:
	_victory.close()
	_screen.hide()
	set_process(false)


func _process(delta: float) -> void:
	_shown_left -= delta
	_countdown.text = "Recomeçando em %d" % maxi(1, ceili(_shown_left))
