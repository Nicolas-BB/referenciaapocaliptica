class_name PowerUps
extends Node3D
## The power-ups of the match (PES-33, F21-A, L19-A). On the server: when a shot or the knife
## kills a zombie, it draws whether a power-up falls and which (N52-A, N53-A); every frame, it
## checks whether a player standing walks over one (K16-A), applies it to the whole group
## (N36-B) and tells every PC, for the big text (H22-A). It counts the double money and the
## one-shot kills (G30-A), and its Synchronizer sends the whole seconds left to every PC when
## they change (L20-A). The factory of the power-ups (the spawner) creates each one on every
## PC, the ones that join later included, and removes it from every PC when the server frees it.
## Two more last for a while (PES-61), and every PC needs to know them: the photo, which keeps the
## zombies still and takes the color off the map, and the coffee, which speeds up the guns.

## On every PC: [param player_name] picked up [param kind] (H22-A).
signal picked(player_name: String, kind: int)

const GROUP := &"power_ups"
const POWER_UP_SCENE := preload("res://game/world/power_up.tscn")

@export var spawner: MultiplayerSpawner
@export var players: Node3D
@export var zombies: Node3D
@export var horde: Horde

## Whole seconds left of the double money, the one-shot kills, the photo and the coffee, 0 when
## off. Set by the server and sent to every PC when they change (L20-A).
var double_seconds := 0
var overclock_seconds := 0
var photo_seconds := 0:
	set = _set_photo_seconds
var coffee_seconds := 0
## On every PC: s left of the photo. The server counts it; the others count along between two
## of the whole seconds it sends, for the color to come back smoothly.
var photo_left := 0.0

var _coffee_left := 0.0  # server only: s left of the coffee
var _double_left := 0.0  # server only: s left of the double money
var _overclock_left := 0.0  # server only: s left of the one-shot kills
var _dropped := 0  # server only: power-ups that fell in this wave (N52-A)
var _ammo_dropped := 0  # server only: the full ammos of their own draw, too (N372-Ok)
var _rng := RandomNumberGenerator.new()

@onready var _picked_sound: AudioStreamPlayer = $PickedSound
@onready var _photo_sound: AudioStreamPlayer = $PhotoSound
@onready var _coffee_sound: AudioStreamPlayer = $CoffeeSound


func _ready() -> void:
	spawner.spawn_function = _create
	horde.wave_changed.connect(_on_wave_changed)


func _physics_process(delta: float) -> void:
	photo_left = maxf(0.0, photo_left - delta)
	if not multiplayer.is_server():
		return
	_double_left = maxf(0.0, _double_left - delta)
	_overclock_left = maxf(0.0, _overclock_left - delta)
	_coffee_left = maxf(0.0, _coffee_left - delta)
	double_seconds = ceili(_double_left)
	overclock_seconds = ceili(_overclock_left)
	photo_seconds = ceili(photo_left)
	coffee_seconds = ceili(_coffee_left)
	_check_pickups()


## On every PC: true while the photo keeps the zombies still (N184-A).
static func photo_on(tree: SceneTree) -> bool:
	var power_ups := tree.get_first_node_in_group(GROUP) as PowerUps
	return power_ups != null and power_ups.photo_seconds > 0


## On every PC: true while the coffee speeds up the guns (N189-A).
static func coffee_on(tree: SceneTree) -> bool:
	var power_ups := tree.get_first_node_in_group(GROUP) as PowerUps
	return power_ups != null and power_ups.coffee_seconds > 0


## Server only: true while the double money lasts (G31-A).
func doubled() -> bool:
	return _double_left > 0.0


## Server only: true while any hit kills (G32-Ok).
func overclock() -> bool:
	return _overclock_left > 0.0


## Server only: a shot or the knife killed [param zombie]; it may leave a power-up where it
## fell, unless it was still in the yard or climbing into the bus (N52-A, W17-A, N54-Ok). In the
## bus, the power-up goes along with it. The werewolf always leaves one, besides the limit of the
## wave (N342-A). With none of them, a full ammo may still fall, in a draw of its own (N372-Ok).
func on_kill(zombie: Zombie) -> void:
	var kind := PowerUpRules.pick(_rng.randf())
	if not ZombieKinds.leaps(zombie.kind):
		var inside := not zombie.is_outside()
		if PowerUpRules.drops(_rng.randf(), _dropped, inside):
			_dropped += 1
		elif PowerUpRules.drops_ammo(_rng.randf(), _ammo_dropped, inside):
			_ammo_dropped += 1
			kind = PowerUpRules.Kind.BACKUP
		else:
			return
	var where := Bus.landing(get_tree(), zombie.prize_place())
	spawner.spawn({"kind": kind, "where": where})


## Server only, at a new match: no power-up on the floor and no effect left (N56-Ok).
func clear() -> void:
	for power_up in get_tree().get_nodes_in_group(PowerUp.GROUP):
		power_up.queue_free()
	_double_left = 0.0
	_overclock_left = 0.0
	_coffee_left = 0.0
	photo_left = 0.0
	double_seconds = 0
	overclock_seconds = 0
	photo_seconds = 0
	coffee_seconds = 0
	renew()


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
	var time := PowerUpRules.effect_time(kind)  # picked up again: it starts over (G30-A)
	match kind:
		PowerUpRules.Kind.FORMAT:
			_format()
		PowerUpRules.Kind.HOTFIX:
			_hotfix()
		PowerUpRules.Kind.BACKUP:
			for each: Player in players.get_children():
				each.gun.fill_up()  # every gun of everybody full, the ones down too (G29-Ok)
		PowerUpRules.Kind.DOUBLE_MONEY:
			_double_left = time
		PowerUpRules.Kind.OVERCLOCK:
			_overclock_left = time
		PowerUpRules.Kind.PHOTO:
			photo_left = time
		PowerUpRules.Kind.COFFEE:
			_coffee_left = time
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


## On every PC: the big text, and a sound with no place in the map, because the power-up is for
## the whole group (X165-A): the chime, or the one of the photo and of the coffee (X226-A).
@rpc("authority", "call_local", "reliable")
func _announce(player_name: String, kind: int) -> void:
	match kind:
		PowerUpRules.Kind.PHOTO:
			_photo_sound.play()
		PowerUpRules.Kind.COFFEE:
			_coffee_sound.play()
		_:
			_picked_sound.play()
	picked.emit(player_name, kind)


func _set_photo_seconds(value: int) -> void:
	if value == photo_seconds:
		return
	photo_seconds = value
	if not multiplayer.is_server():
		photo_left = value


## Server only: up to 2 more may fall (N52-A), and 2 more full ammos (N372-Ok), as in a new wave.
func renew() -> void:
	_dropped = 0
	_ammo_dropped = 0


func _on_wave_changed(_wave: int) -> void:
	renew()


## On every PC: the power-up on the floor from the data of the server.
func _create(data: Dictionary) -> Node:
	var power_up := POWER_UP_SCENE.instantiate() as PowerUp
	power_up.kind = data.kind
	Bus.put_down(get_tree(), power_up, data.where)
	return power_up
