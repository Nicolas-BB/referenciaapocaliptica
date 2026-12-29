class_name GameOver
extends CanvasLayer
## The end of the match (N6-A, N10-A, F10-A). On the server: when there are players and none
## of them is standing, the zombies go away at once, the end screen shows for
## [constant DownRules.GAME_OVER_TIME] s, and then everybody goes back standing to their
## slot, with full health, no coffee, only the pistol, full ammo and the money of the start, and the
## waves start again from wave 1 (N17-A, N25-A, N31-A).
## On the other PCs: only the screen, "FIM DE JOGO", "Vocês chegaram à onda 7" and
## "Recomeçando em 5" (N16-A, H9-A).

@export var players: Node3D
@export var horde: Horde
@export var spawn_points: Node3D

var _restart_left := 0.0  # server only: s until the new match; more than 0 while it shows
var _shown_left := 0.0  # s of the countdown on the screen

@onready var _screen: Control = $Screen
@onready var _reached: Label = $Screen/Reached
@onready var _countdown: Label = $Screen/Countdown


func _ready() -> void:
	_screen.hide()
	set_physics_process(false)
	set_process(false)


## Server only, when the match opens.
func open() -> void:
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	if _restart_left > 0.0:
		_restart_left -= delta
		if _restart_left <= 0.0:
			_restart()
		return
	var states: Array[int] = []
	for player: Player in players.get_children():
		states.append(player.health.state)
	if DownRules.is_game_over(states):
		_end()


func _end() -> void:
	_restart_left = DownRules.GAME_OVER_TIME
	var reached := horde.reached_wave()  # before the halt, which clears the wave
	horde.halt()
	for player: Player in players.get_children():
		player.health.frozen = true  # everybody stays as they are (N17-A)
	_show.rpc(reached)


func _restart() -> void:
	for player: Player in players.get_children():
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
func _hide() -> void:
	_screen.hide()
	set_process(false)


func _process(delta: float) -> void:
	_shown_left -= delta
	_countdown.text = "Recomeçando em %d" % maxi(1, ceili(_shown_left))
