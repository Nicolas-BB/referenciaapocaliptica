class_name Horde
extends Node
## The director of the zombies and of the waves, working on the server only (F7-A, F12-A).
## While there is at least one player in the match (A5-A), it runs the waves (N19-A): a pause
## (N20-A), then the zombies of the wave appear one by one up to the limit alive (Z25-A), and
## the wave ends when the last one dies. Then the spectators come back (N22-A), and the pause
## of the next wave starts. It also picks the spawn point (Z7-A, Z28-A) and the target of
## each zombie (Z10-A). Since the doors (F15-A), it closes them at a new match (N32-A),
## builds the navigation map again when one opens or closes, and spawns zombies only in the
## rooms that are open (Z29-A). Since the entries (F16-A), each zombie appears outside one of
## them and walks in with no target; it gets one once inside (Z30-A). Each zombie comes near one
## of the players (N204-A), and out of the ground in an [OpenArea] (N208-A). Some climb into the bus
## on its way (N203-A), taken from the same wave (N216-A). It pays the boards put
## back, up to a limit in each wave (G18-A), and makes every barricade whole again at a new
## match (N34-A). It also draws the waves with rain, for the [Storm] (W67-A). During a [Siege] the
## wave waits, and the zombies only come inside its fence (N355-A). The spawner creates
## each zombie on every PC, the ones that join later included, and the Synchronizer node sends the
## wave and the pause to every PC when they change.

signal wave_changed(wave: int)

const ZOMBIE_SCENE := preload("res://game/zombie/zombie.tscn")
const PACK_INTERVAL := 0.1  # s between two of a pack: they come together, but not in one frame

@export var players: Node3D
@export var zombies: Node3D
@export var spawner: MultiplayerSpawner
@export var player_spawn_points: Node3D

## The wave being fought, or the next one during the pause; 0 out of a match. Sent by the
## server to every PC when it changes.
var wave := 0:
	set = _set_wave
## Whole seconds until the next wave starts; 0 while a wave is being fought. Sent like the wave.
var pause_seconds := 0

var _active := false  # true while there are players
var _halted := false  # true during the end screen (N17-A)
var _fighting := false  # true during a wave, false during the pause
var _pause_left := 0.0
var _to_spawn: Array[ZombieKinds.Kind] = []  # the zombies of the wave still to appear
var _held: Array[ZombieKinds.Kind] = []  # the same, waiting for the end of a siege (N355-A)
var _spawn_wait := 0.0  # s until the next zombie may appear
var _in_pack := false  # true from the first one of a pack to the last one (N345-A)
var _prey: Player = null  # the player the whole pack comes for
var _den := Vector3.INF  # where its first one came out of the ground
var _boarded := 0  # how many climbed into the bus in this trip, or lost their turn (N215-A)
var _board_wait := 0.0  # s until the next one may climb in
var _time_to_retarget := 0.0
var _fog_pack := FogPack.new()
var _rebuild_earned := {}  # peer id -> money earned rebuilding in this wave (G18-A)


func _ready() -> void:
	spawner.spawn_function = _create_zombie
	set_physics_process(false)


## Server only, when the match opens: builds the navigation map from the map (Z4-A), piece by
## piece (see [WalkMap]), and builds the piece of a door again whenever it opens or closes
## (F15-A). It also listens to the boards put back, to pay them (G18-A). The waves start with the
## first player.
func open() -> void:
	for piece: WalkMap in get_tree().get_nodes_in_group(WalkMap.GROUP):
		piece.build()
	for door: Door in get_tree().get_nodes_in_group(Door.GROUP):
		var rebuild := WalkMap.rebuild_at.bind(get_tree(), door.global_position)
		if not door.opened_changed.is_connected(rebuild):
			door.opened_changed.connect(rebuild)
	for barricade: Barricade in get_tree().get_nodes_in_group(Barricade.GROUP):
		if not barricade.rebuilt.is_connected(_on_board_rebuilt):
			barricade.rebuilt.connect(_on_board_rebuilt)
	for siege: Siege in get_tree().get_nodes_in_group(Siege.GROUP):
		if not siege.begun.is_connected(_begin_siege):
			siege.begun.connect(_begin_siege)
			siege.won.connect(_win_siege)
			siege.passed.connect(_bring_back_to_siege)
			siege.ended.connect(_end_siege)
	set_physics_process(true)


## Server only, when everybody is down: all the zombies go away at once, and none comes
## until [method resume] (N17-A).
func halt() -> void:
	_halted = true
	_clear()


## Server only, when the new match starts: the waves start again from wave 1 (N17-A, H9-A).
func resume() -> void:
	_halted = false


## Server only: the wave shown on the end screen (H9-A).
func reached_wave() -> int:
	return WaveRules.reached_wave(wave, _fighting)


func _physics_process(delta: float) -> void:
	if _halted:
		return
	var has_players := players.get_child_count() > 0
	if has_players and not _active:
		_start()
	elif not has_players and _active:
		_clear()
	if not _active:
		return
	var siege := Siege.running(get_tree())
	if siege != null:
		_besiege(delta, siege)
	elif _fighting:
		_fight(delta)
	else:
		_count_pause(delta)
	if siege == null:
		_send_aboard(delta)
	_fog_pack.work(delta, players.get_children(), zombies.get_children(), _spawn_in_fog)
	_time_to_retarget -= delta
	if _time_to_retarget <= 0.0:
		_time_to_retarget = ZombieRules.TARGET_INTERVAL
		_bring_back_far_ones()
		_retarget()


## A new match: the first player came in, or the end screen is over. Every door starts
## closed (N32-A), every barricade whole (N34-A), the mystery box and the upgrade machine free, the
## box in a spot drawn among the ones of the map (W112-A), no gun on the floor (N42-A) and no
## power-up, on the floor or still lasting (N56-Ok). The chairs and the other objects go back to
## their places (N87-A), and the bus to its first stop.
func _start() -> void:
	_active = true
	_time_to_retarget = 0.0
	wave = 1
	_begin_pause()
	for door: Door in get_tree().get_nodes_in_group(Door.GROUP):
		door.close()
	for barricade: Barricade in get_tree().get_nodes_in_group(Barricade.GROUP):
		barricade.restore()
	for box: MysteryBox in get_tree().get_nodes_in_group(MysteryBox.GROUP):
		box.restart()
	for machine: UpgradeMachine in get_tree().get_nodes_in_group(UpgradeMachine.GROUP):
		machine.clear()
	for trap: Trap in get_tree().get_nodes_in_group(Trap.GROUP):
		trap.clear()
	for puzzle: RegionPuzzle in get_tree().get_nodes_in_group(RegionPuzzle.GROUP):
		puzzle.clear()
	for box: KeepsakeBox in get_tree().get_nodes_in_group(KeepsakeBox.GROUP):
		box.clear()
	for cat: GuideCat in get_tree().get_nodes_in_group(GuideCat.GROUP):
		cat.clear()
	for ghost: FabianoGhost in get_tree().get_nodes_in_group(FabianoGhost.GROUP):
		ghost.clear()
	for drops: Drops in get_tree().get_nodes_in_group(Drops.GROUP):
		drops.clear()
	for power_ups: PowerUps in get_tree().get_nodes_in_group(PowerUps.GROUP):
		power_ups.clear()
	for prop: Prop in get_tree().get_nodes_in_group(Prop.GROUP):
		prop.restore()
	for bus: Bus in get_tree().get_nodes_in_group(Bus.GROUP):
		bus.reset()


## The last player left, or everybody is down: all the zombies go away, and the next match
## starts from wave 1 (A5-A, N17-A).
func _clear() -> void:
	_active = false
	_fighting = false
	_to_spawn.clear()
	_held.clear()
	for siege: Siege in get_tree().get_nodes_in_group(Siege.GROUP):
		siege.clear()
	for escape: Escape in get_tree().get_nodes_in_group(Escape.GROUP):
		escape.clear()
	_fog_pack.clear()
	wave = 0
	pause_seconds = 0
	_set_raining(false)
	for zombie in zombies.get_children():
		zombie.queue_free()


## The pause is always dry (W91-A).
func _begin_pause() -> void:
	_fighting = false
	_pause_left = WaveRules.PAUSE_TIME
	pause_seconds = ceili(_pause_left)
	_set_raining(false)


func _count_pause(delta: float) -> void:
	_pause_left -= delta
	if _pause_left > 0.0:
		pause_seconds = ceili(_pause_left)
		return
	_fighting = true
	pause_seconds = 0
	_to_spawn = ZombieKinds.lineup(wave, players.get_child_count())
	_spawn_wait = 0.0
	_leave_pack()
	_set_raining(StormRules.rains(wave, randf()))


func _set_raining(value: bool) -> void:
	for storm: Storm in get_tree().get_nodes_in_group(Storm.GROUP):
		storm.set_raining(value)


func _fight(delta: float) -> void:
	var alive := _alive_zombies()
	if _to_spawn.is_empty() and alive.is_empty():
		_end_wave()
		return
	_send_next(delta, alive)


## The next zombie, or the next pack, when there is room for it.
func _send_next(delta: float, alive: Array[Node3D]) -> void:
	if PowerUps.photo_on(get_tree()):
		return  # nobody comes in during the photo (N186-A)
	_spawn_wait -= delta
	if _to_spawn.is_empty() or _spawn_wait > 0.0:
		return
	var limit := WaveRules.alive_limit(players.get_child_count())
	# A pack waits until all of it fits (N345-A).
	var coming := 1 if _in_pack else mini(ZombieKinds.pack_size(_to_spawn), limit)
	if alive.size() + coming > limit or not _spawn_zombie(_to_spawn[0], alive):
		return
	_in_pack = ZombieKinds.hunts_in_pack(_to_spawn.pop_front())
	if _in_pack and not _to_spawn.is_empty() and ZombieKinds.hunts_in_pack(_to_spawn[0]):
		_spawn_wait = PACK_INTERVAL
		return
	_leave_pack()
	_spawn_wait = WaveRules.SPAWN_INTERVAL


## The [Siege] started: the wave waits (N355-A), with its zombies outside the fence back in the
## queue, as if they had not come yet. The ones already inside stay. A pause starts over.
func _begin_siege() -> void:
	var siege := Siege.running(get_tree())
	_held = _to_spawn.duplicate()
	for zombie: Zombie in _alive_zombies():
		if not siege.has(zombie.global_position):
			_held.push_front(zombie.kind)
			zombie.queue_free()
	_to_spawn.clear()
	_spawn_wait = 0.0
	_leave_pack()
	if not _fighting:
		_begin_pause()


## The zombies of the siege have the strength of the wave (N307-A), and never run out.
func _besiege(delta: float, siege: Siege) -> void:
	if siege.phase == SiegeRules.Phase.BOSS:
		_send_helpers(delta)
	if siege.phase != SiegeRules.Phase.FIGHT:
		return
	if _to_spawn.is_empty():
		_to_spawn = ZombieKinds.lineup(wave, players.get_child_count())
	_send_next(delta, _alive_zombies())


## A few common zombies help Fabiano, one at a time (N367-A).
func _send_helpers(delta: float) -> void:
	_spawn_wait -= delta
	if _spawn_wait > 0.0 or PowerUps.photo_on(get_tree()):
		return
	var alive := _alive_zombies()
	if alive.size() >= FabianoRules.zombies_alive(players.get_child_count()):
		return
	if _spawn_zombie(ZombieKinds.Kind.COMMON, alive):
		_spawn_wait = FabianoRules.ZOMBIE_GAP


## The time of the siege is over, or Fabiano fell: the zombies inside die at once, paying nobody and
## with no burst.
func _win_siege() -> void:
	_to_spawn.clear()
	for zombie: Zombie in _alive_zombies():
		zombie.take_damage(zombie.health, false)
	_bring_back_to_siege()


## The spectators come back by the tower (N356-A, N368-A), and the power-ups may fall again as in a
## new wave: the fight is long, and they are part of it (N302-A).
func _bring_back_to_siege() -> void:
	var siege := Siege.running(get_tree())
	for power_ups: PowerUps in get_tree().get_nodes_in_group(PowerUps.GROUP):
		power_ups.renew()
	_bring_back_spectators(
		func(player: Player) -> Transform3D: return siege.comeback_place(player.slot)
	)


## The fence is open: the wave goes on from where it was. With nobody left inside, the zombies of
## the siege go away.
func _end_siege() -> void:
	for zombie: Zombie in _alive_zombies():
		zombie.queue_free()
	_to_spawn = _held.duplicate()
	_held.clear()
	_leave_pack()


func _leave_pack() -> void:
	_in_pack = false
	_prey = null
	_den = Vector3.INF


## With the bus on its way, some zombies of the wave climb into it (N203-A, N215-A). In the pause,
## or with no player in the bus, the ones whose turn comes are not made up for later: the trip is
## calm (N216-A).
func _send_aboard(delta: float) -> void:
	_board_wait -= delta
	var bus := get_tree().get_first_node_in_group(Bus.GROUP) as Bus
	if bus == null or not bus.trip.is_moving():
		_boarded = 0
		return
	var riders := _riders().size()
	var due := BoardingRules.due(bus.trip.clock, bus.trip.duration(), riders)
	if not _fighting or riders == 0:
		_boarded = maxi(_boarded, due)
		return
	if _boarded >= due or _board_wait > 0.0 or PowerUps.photo_on(get_tree()):
		return
	if _alive_zombies().size() >= WaveRules.alive_limit(players.get_child_count()):
		return
	var next := _to_spawn.find_custom(BoardingRules.can_board)
	var doors := BoardingRules.open_doors(bus.bodies_inside(), _busy_doors())
	if next == -1 or doors.is_empty():
		return
	var kind: ZombieKinds.Kind = _to_spawn.pop_at(next)
	var door: int = doors.pick_random()
	var data := _package(kind)
	data.door = door
	spawner.spawn(data)
	_boarded += 1
	_board_wait = BoardingRules.GAP


## The doors of the bus with a zombie still climbing in: two of them never hang from one window.
func _busy_doors() -> Array[int]:
	var busy: Array[int] = []
	for zombie: Zombie in _alive_zombies():
		if zombie.is_climbing():
			busy.append(zombie.board_door)
	return busy


## The players standing in the bus.
func _riders() -> Array[Player]:
	var riders: Array[Player] = []
	for player: Player in players.get_children():
		if player.riding and player.health.is_standing():
			riders.append(player)
	return riders


## The last zombie of the wave died: the spectators come back, and the pause of the next
## wave starts (N22-A). The ones down stay down (N21-A).
func _end_wave() -> void:
	wave += 1
	_begin_pause()
	var colleague := _first_standing()
	_bring_back_spectators(
		func(player: Player) -> Transform3D: return _comeback_place(player, colleague)
	)


## [param place] tells where each one comes back.
func _bring_back_spectators(place: Callable) -> void:
	for player: Player in players.get_children():
		if player.health.state == DownRules.State.SPECTATOR:
			player.health.reset()
			player.respawn(place.call(player))


func _first_standing() -> Player:
	for player: Player in players.get_children():
		if player.health.is_standing():
			return player
	return null


## Where a spectator comes back (N213-A): at the start of the map or at a [BusStop], whichever is
## closest to [param colleague], who is standing. With the colleague in the bus on its way, at the
## stop it goes to.
func _comeback_place(player: Player, colleague: Player) -> Transform3D:
	var places: Array[Transform3D] = [
		(player_spawn_points.get_child(player.slot) as Node3D).global_transform
	]
	if colleague == null:
		return places[0]
	var bus := get_tree().get_first_node_in_group(Bus.GROUP) as Bus
	var on_the_way := bus != null and bus.trip.legs > 0 and colleague.riding
	for stop: BusStop in get_tree().get_nodes_in_group(BusStop.GROUP):
		var at := stop.spawn_point(player.slot)
		if on_the_way and stop.number == bus.trip.next_stop():
			return at
		places.append(at)
	var origins: Array[Vector3] = []
	for place in places:
		origins.append(place.origin)
	return places[ZombieRules.nearest_target(colleague.global_position, origins)]


## The zombies still alive: a dead one lies on the floor for a while, and does not count
## (N57-B). The extra ones do not count either (N221-A).
func _alive_zombies() -> Array[Node3D]:
	var alive: Array[Node3D] = []
	for zombie: Zombie in zombies.get_children():
		if ZombieKinds.is_extra(zombie.kind):
			continue
		if zombie.is_alive() and not zombie.is_queued_for_deletion():
			alive.append(zombie)
	return alive


## A 404 at [param place], for the [FogPack].
func _spawn_in_fog(place: Vector3) -> Zombie:
	var data := _package(ZombieKinds.Kind.NOT_FOUND)
	data.position = place
	return spawner.spawn(data) as Zombie


## Spawns a zombie of [param kind] for one of the players, drawn (N204-A): out of the ground near
## her, under the open sky (N208-A), or else through an entry near her. False when there is no
## free place, or everybody is in the bus on its way: the horde tries again in the next frame.
## The ones of a pack come for the same player, side by side (N345-A).
func _spawn_zombie(kind: ZombieKinds.Kind, alive: Array[Node3D]) -> bool:
	var zombie_positions: Array[Vector3] = []
	for zombie in alive:
		zombie_positions.append(zombie.global_position)
	var drawn := _drawn_player()
	if drawn == null:
		return false
	_prey = drawn if ZombieKinds.hunts_in_pack(kind) else null
	var player := drawn.global_position
	var data := _package(kind)
	for area: OpenArea in get_tree().get_nodes_in_group(OpenArea.GROUP):
		if area.has(player):
			data.position = area.rise_point(
				player, _player_positions(), zombie_positions, _den, Siege.running(get_tree())
			)
			if data.position == Vector3.INF:
				_den = Vector3.INF  # no room left beside the first one: anywhere near the player
				return false
			if _prey != null and _den == Vector3.INF:
				_den = data.position
			spawner.spawn(data)
			return true
	var entry := _pick_entry(player, zombie_positions)
	if entry == null:
		return false
	data.position = entry.spawn_position()
	data.entry = entry.get_path()
	spawner.spawn(data)
	return true


## What the package of a new zombie of [param kind] always has, for [method _create_zombie].
func _package(kind: ZombieKinds.Kind) -> Dictionary:
	return {
		"kind": kind,
		"health": ZombieKinds.health(kind, wave),
		"speed": ZombieKinds.speed(kind, wave),
		"damage": ZombieKinds.damage(kind, wave),
	}


## The player the next zombie comes for: any one standing, but not in the bus on its way, which
## would leave the zombie behind at once. Null when there is none. For the rest of a pack, the one
## its first came for, while she may still be drawn.
func _drawn_player() -> Player:
	var bus := get_tree().get_first_node_in_group(Bus.GROUP) as Bus
	var leaving := bus != null and bus.is_moving()
	var siege := Siege.running(get_tree())
	var on_foot := players.get_children().filter(
		func(player: Player) -> bool:
			if siege != null and not siege.has(player.global_position):
				return false
			return not (leaving and player.riding)
	)
	var standing := on_foot.filter(func(player: Player) -> bool: return player.health.is_standing())
	var drawn: Array[Node] = on_foot if standing.is_empty() else standing
	if _in_pack and is_instance_valid(_prey) and _prey in drawn:
		return _prey
	return null if drawn.is_empty() else drawn.pick_random() as Player


## An entry near [param player] with its yard free (Z28-A), away from the players (Z7-A), or
## null. The entries of a room behind a closed door do not count (Z29-A).
func _pick_entry(player: Vector3, zombie_positions: Array[Vector3]) -> Barricade:
	var locked: Array[Barricade] = []
	for door: Door in get_tree().get_nodes_in_group(Door.GROUP):
		if not door.opened:
			locked.append_array(door.entries)
	var open: Array[Barricade] = []
	var open_points: Array[Vector3] = []
	for entry: Barricade in get_tree().get_nodes_in_group(Barricade.GROUP):
		if not (entry in locked):
			open.append(entry)
			open_points.append(entry.spawn_position())
	var near: Array[Barricade] = []
	var near_points: Array[Vector3] = []
	for index in ZombieRules.near_entries(open_points, player):
		near.append(open[index])
		near_points.append(open_points[index])
	var free: Array[Barricade] = []
	var free_points: Array[Vector3] = []
	for index in WaveRules.free_points(near_points, zombie_positions):
		free.append(near[index])
		free_points.append(near_points[index])
	var choices := ZombieRules.spawn_choices(free_points, _player_positions())
	return null if choices.is_empty() else free[choices.pick_random()]


## Runs on every PC: builds a zombie from the package the server sent. One with no entry comes
## out of the ground (N208-A), or by a door of the bus on its way (N214-A).
func _create_zombie(data: Dictionary) -> Node:
	var zombie := ZOMBIE_SCENE.instantiate() as Zombie
	zombie.kind = data.kind
	zombie.health = data.health  # only the server uses these four (Z26-A, N226-A, N262-A)
	zombie.full_health = data.health
	zombie.speed = data.speed
	zombie.damage = data.damage
	if data.has("door"):
		zombie.board_door = data.door
		return zombie
	zombie.position = data.position
	if ZombieKinds.is_extra(zombie.kind):
		return zombie  # it is just there, out of sight in the fog
	if not data.has("entry"):
		zombie.rise_left = RiseRules.TIME
	elif multiplayer.is_server():
		zombie.entry = get_node(data.entry) as Barricade  # it walks in first (Z30-A)
	return zombie


## The zombies left far behind, mostly by the bus, go away and wait their turn to appear again near
## somebody (N211-A). They do not count as dead, and nobody earns for them.
func _bring_back_far_ones() -> void:
	var positions: Array[Vector3] = []
	for player: Player in players.get_children():
		if player.health.state != DownRules.State.SPECTATOR:
			positions.append(player.global_position)
	for zombie: Zombie in _alive_zombies():
		if ZombieRules.is_left_behind(zombie.global_position, positions):
			_to_spawn.push_front(zombie.kind)
			zombie.queue_free()


## Only the players standing are targets: the ones down are left alone (Z18-A). A zombie still
## outside has none: it is coming in through its entry (Z30-A). One in the bus on its way only
## goes after the ones in there with it (N218-A).
func _retarget() -> void:
	var bus := get_tree().get_first_node_in_group(Bus.GROUP) as Bus
	var on_the_way := bus != null and bus.is_moving()
	var siege := Siege.running(get_tree())
	var standing: Array[Player] = []
	for player: Player in players.get_children():
		if player.health.is_standing() and (siege == null or siege.has(player.global_position)):
			standing.append(player)
	var riders := _riders()
	for zombie: Zombie in zombies.get_children():
		if ZombieKinds.is_extra(zombie.kind):
			continue  # it keeps the player it came for
		var closed_in := on_the_way and zombie.riding
		zombie.target = _nearest(zombie, riders if closed_in else standing)


func _nearest(zombie: Zombie, targets: Array[Player]) -> Player:
	var positions: Array[Vector3] = []
	for player in targets:
		positions.append(player.global_position)
	var index := ZombieRules.nearest_target(zombie.global_position, positions)
	return targets[index] if index != -1 and zombie.entry == null else null


func _player_positions() -> Array[Vector3]:
	var positions: Array[Vector3] = []
	for player: Node3D in players.get_children():
		positions.append(player.global_position)
	return positions


## Server only: [param player] put a board back; she earns for it, up to the limit of the wave
## (G18-A), twice as much while the double money lasts, under the same limit (G31-A, G33-A).
func _on_board_rebuilt(player: Player) -> void:
	var id := player.name.to_int()
	var earned: int = _rebuild_earned.get(id, 0)
	var power_ups := get_tree().get_first_node_in_group(PowerUps.GROUP) as PowerUps
	var amount := BarricadeRules.pay(earned, power_ups != null and power_ups.doubled())
	if amount > 0:
		player.wallet.earn(amount)
		_rebuild_earned[id] = earned + amount


## A new wave, or a new match: the limit of the money for rebuilding starts over (G18-A).
func _set_wave(value: int) -> void:
	if value == wave:
		return
	wave = value
	_rebuild_earned.clear()
	wave_changed.emit(wave)
