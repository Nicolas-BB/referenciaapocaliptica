class_name PowerUps
extends Node3D
## The power-ups of the match (PES-33, F21-A, L19-A). On the server: when a shot or the knife
## kills a zombie, it draws whether a power-up falls and which (N52-A, N53-A); every frame, it
## checks whether a player standing walks over one (K16-A), applies it to the whole group
## (N36-B) and tells every PC, for the big text (H22-A). It counts the double money and the
## one-shot kills (G30-A), and its Synchronizer sends the whole seconds left to every PC when
## they change (L20-A). The factory of the power-ups (the spawner) creates each one on every
## PC, the ones that join later included, and removes it from every PC when the server frees it.

## On every PC: [param player_name] picked up [param kind] (H22-A).
signal picked(player_name: String, kind: int)

const GROUP := &"power_ups"
const POWER_UP_SCENE := preload("res://game/world/power_up.tscn")

@export var spawner: MultiplayerSpawner
@export var players: Node3D
@export var zombies: Node3D
@export var horde: Horde

## Whole seconds left of the double money and of the one-shot kills, 0 when off. Set by the
## server and sent to every PC when they change (L20-A).
var double_seconds := 0
var overclock_seconds := 0

var _double_left := 0.0  # server only: s left of the double money
var _overclock_left := 0.0  # server only: s left of the one-shot kills
var _dropped := 0  # server only: power-ups that fell in this wave (N52-A)
var _rng := RandomNumberGenerator.new()

@onready var _picked_sound: AudioStreamPlayer = $PickedSound


func _ready() -> void:
	spawner.spawn_function = _create
	horde.wave_changed.connect(_on_wave_changed)


func _physics_process(delta: float) -> void:
	if not multiplayer.is_server():
		return
	_double_left = maxf(0.0, _double_left - delta)
	_overclock_left = maxf(0.0, _overclock_left - delta)
	double_seconds = ceili(_double_left)
	overclock_seconds = ceili(_overclock_left)
	_check_pickups()


## Server only: true while the double money lasts (G31-A).
func doubled() -> bool:
	return _double_left > 0.0


## Server only: true while any hit kills (G32-Ok).
func overclock() -> bool:
	return _overclock_left > 0.0


## Server only: a shot or the knife killed [param zombie]; it may leave a power-up where it
## fell, unless it was still in the yard (N52-A, W17-A, N54-Ok).
func on_kill(zombie: Zombie) -> void:
	if not PowerUpRules.drops(_rng.randf(), _dropped, zombie.entry == null):
		return
	_dropped += 1
	var data := {"kind": PowerUpRules.pick(_rng.randf()), "position": zombie.global_position}
	spawner.spawn(data)


## Server only, at a new match: no power-up on the floor and no effect left (N56-Ok).
func clear() -> void:
	for power_up in get_tree().get_nodes_in_group(PowerUp.GROUP):
		power_up.queue_free()
	_double_left = 0.0
	_overclock_left = 0.0
	double_seconds = 0
	overclock_seconds = 0
	_dropped = 0


## Server only: the first player standing within reach of a power-up takes it (K16-A).
func _check_pickups() -> void:
	for power_up: PowerUp in get_tree().get_nodes_in_group(PowerUp.GROUP):
		if power_up.is_queued_for_deletion():
			continue
		for player: Player in players.get_children():
			if not player.health.is_standing():
				continue
			if PowerUpRules.can_pick(power_up.global_position, player.global_position):
				power_up.queue_free()
				_apply(power_up.kind, player)
				break


## Server only: what [param kind] does, for the whole group (N36-B), and the big text on every
## PC (H22-A).
func _apply(kind: int, player: Player) -> void:
	match kind:
		PowerUpRules.Kind.FORMAT:
			_format()
		PowerUpRules.Kind.HOTFIX:
			_hotfix()
		PowerUpRules.Kind.BACKUP:
			for each: Player in players.get_children():
				each.gun.fill_up()  # every gun of everybody full, the ones down too (G29-Ok)
		PowerUpRules.Kind.DOUBLE_MONEY:
			_double_left = PowerUpRules.EFFECT_TIME  # again: the time starts over (G30-A)
		PowerUpRules.Kind.OVERCLOCK:
			_overclock_left = PowerUpRules.EFFECT_TIME
	_announce.rpc(player.player_name, kind)


## Every zombie alive dies at once, the ones in the yard too, leaving no power-up and paying
## nobody for the kills; each player earns the prize instead (G27-A, N54-Ok, G34-A). The ones
## still to come in the wave keep coming. None of them bursts (N160-A).
func _format() -> void:
	for zombie: Zombie in zombies.get_children():
		if zombie.is_alive():
			zombie.take_damage(zombie.health, false)
	_pay_everyone(PowerUpRules.FORMAT_PAY)


## Every barricade whole, and each player earns the prize (G28-B, G34-A).
func _hotfix() -> void:
	for barricade: Barricade in get_tree().get_nodes_in_group(Barricade.GROUP):
		barricade.restore()
	_pay_everyone(PowerUpRules.HOTFIX_PAY)


## The prize of a power-up, never doubled (G34-A).
func _pay_everyone(amount: int) -> void:
	for player: Player in players.get_children():
		player.wallet.earn(amount)


## On every PC: the big text, and a chime with no place in the map, because the power-up is for
## the whole group (X165-A).
@rpc("authority", "call_local", "reliable")
func _announce(player_name: String, kind: int) -> void:
	_picked_sound.play()
	picked.emit(player_name, kind)


func _on_wave_changed(_wave: int) -> void:
	_dropped = 0  # up to 2 in each wave (N52-A)


## On every PC: the power-up on the floor from the data of the server.
func _create(data: Dictionary) -> Node:
	var power_up := POWER_UP_SCENE.instantiate() as PowerUp
	power_up.kind = data.kind
	power_up.position = data.position
	return power_up
