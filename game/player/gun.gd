class_name Gun
extends Node3D
## The guns of a player, held by the camera (F8-A, F14-A): the pistol of the start and one gun
## bought on the wall, Daily or Sprint (G9-A, G12-A, G13-A).
## On the PC that owns the player: the buttons, the switch with 1, 2 and the mouse wheel
## (N30-A), the magazine and the reserve, the reload, the 3D guns, the 2D crosshair,
## hit mark and ammo count (X10-A, H14-A). How she gets a gun, on the wall, from the mystery box or
## from the floor, is in the Shop node ([GunShop]).
## Hits show right away from a local check, and the server, told "I shot from here, this way,
## with this gun", decides the damage and the money (L10-A, L12-A, G10-A, N29-A).
## The server keeps the guns each player has, and checks each shot with them (L15-A). With
## both slots full, the gun in the hand falls to the floor, with the ammo her PC says (N39,
## N43-A).
## The shot only sees the map and the zombies, so it goes through the other players (N8-A).
## The knife is always there, in the third place of the hand (key 3 or the wheel), and strikes on
## a click; V strikes quickly with any gun in the hand (K14-A, K15-A, N49-A, N50-A). As on a
## shot, the PC says "I struck from here, this way" and the server decides (L18-A).
## Her own sounds play with no place in the map (X140-A): the shot, the reload, the click of an
## empty gun, and the knife in the air and on a zombie (X150-Ok). The others hear her shots from
## her body (HeldGun). A kill of hers, which only the server knows, comes in a message of the
## server and plays a stamp, for her alone (X161-A, X162-A, X166-A), and shows the hit mark
## bigger and gold (H29-A, H30-A).
## The Deploy does not shoot: it charges and screams, in the Megaphone node (N162-A, N173-A). Nor
## does the Deadline: its laser sticks to a zombie, in the Scanner node (N166-A). The Launcher
## traces no line either: its grenades fly in the [Grenades] of the match (G50-A).
## A gun may go through the machine that upgrades it, in the Upgrader node (PES-62): meanwhile it
## is in no slot, and she may have none, only the knife. An upgraded gun has its own number
## ([method WeaponRules.upgrade]), in the slots as in the messages.

const SHOT_MASK := 1 | 4  # physics layers 1 (world) and 3 (zombies)
const ZOMBIE_MASK := 4  # physics layer 3 (zombies): who the knife looks for
const WALL_MASK := 1  # physics layer 1 (world): a wall of the map stops the knife (G24-A)
const KNIFE_POSITION := Vector3(0.15, -0.2, -0.4)  # bottom right, a little inside the guns
const STAB_DISTANCE := 0.25  # m the knife goes forward in a strike (X25-Ok)
const HIP_POSITION := Vector3(0.22, -0.2, -0.45)  # bottom right of the screen
const AIM_POSITION := Vector3(0.0, -0.12, -0.35)  # bottom center
const RECOIL_TIME := 0.1  # s to kick up and come back (X10-A)
const FLASH_TIME := 0.05  # s
const HIT_MARK_TIME := 0.2  # s (X10-A)
const HIT_MARK_SIZE := 16.0  # px: the side of the "x", two lines crossing (H31-A)
const MARK_WIDTH := 2.0  # px: the lines of the "x", as thin as the crosshair (H31-A, H32-A)
const RELOAD_DROP := 0.35  # m the gun goes down while reloading or switching
const BODY_MARK_COLOR := Color(1, 1, 1)
const HEAD_MARK_COLOR := Color(0.95, 0.15, 0.15)
const KILL_MARK_COLOR := Color(1.0, 0.78, 0.2)  # the skull, gold (H29-A, H35-B)

## True while the own player holds the aim button: the player zooms, turns slower and does
## not run (G8-A).
var aiming := false
## Owner: the guns in the slots, as [enum WeaponRules.Weapon], and the slot in the hand, or
## [constant KnifeRules.HAND] with the knife (N49-A).
var slots: Array[int] = [WeaponRules.Weapon.PISTOL]
var hand := 0
## Owner: the slot of the last gun in the hand, the one a new gun takes (N47-A).
var gun_hand := 0
## Server only: the guns she has.
var owned: Array[int] = [WeaponRules.Weapon.PISTOL]

var _ammo: Array[int] = [WeaponRules.MAGAZINE]  # owner, by slot
var _reserve: Array[int] = [WeaponRules.INFINITE]  # owner, by slot
var _reload_left := 0.0  # s; more than 0 while reloading
var _switch_left := 0.0  # s; more than 0 while one gun goes down and the other comes up
var _previous: int = WeaponRules.Weapon.PISTOL  # what goes down in a switch, as in held
var _strike_left := 0.0  # s; more than 0 while the knife strikes (G20-A)
var _quick := false  # the strike going on came from V, with a gun in the hand (K15-A)
var _knife_shape := SphereShape3D.new()
var _time_since_shot := 10.0
var _aim_amount := 0.0  # 0 at the hip, 1 aiming
var _recoil := 0.0  # 1 right after a shot, back to 0 in RECOIL_TIME
var _flash_left := 0.0
var _mark_left := 0.0
var _since_kill := KillMarkRules.TIME  # s since the last kill of the owner, for the skull
var _rng := RandomNumberGenerator.new()

@onready var megaphone: Megaphone = $Megaphone
@onready var scanner: Scanner = $Scanner
@onready var upgrader: Upgrader = $Upgrader
@onready var shop: GunShop = $Shop

@onready var _camera: Camera3D = get_parent()
@onready var _player: Player = _camera.get_parent()
@onready var _model: Node3D = $Model
## The 3D gun of each [enum WeaponRules.Weapon], in the order of the enum.
@onready var _models: Array[Node3D] = [
	$Model/Pistol,
	$Model/Daily,
	$Model/Sprint,
	$Model/Deploy,
	$Model/Deadline,
	$Model/Revolver,
	$Model/Smg,
	$Model/Rifle,
	$Model/DoubleBarrel,
	$Model/Sniper,
	$Model/Heavy,
	$Model/Crossbow,
	$Model/Launcher,
]
@onready var _loaded_arrow: Node3D = $Model/Crossbow/Arrow
@onready var _knife: Node3D = $Knife
@onready var _hud: CanvasLayer = $Hud
@onready var _scope: Control = $Hud/Scope
@onready var _crosshair: Control = $Hud/Crosshair
@onready var _hit_mark: Control = $Hud/HitMark
@onready var _kill_mark: TextureRect = $Hud/KillMark
@onready var _weapon_label: WeaponName = $Hud/Ammo/Name
@onready var _magazine_label: Label = $Hud/Ammo/Count/Magazine
@onready var _reserve_label: Label = $Hud/Ammo/Count/Reserve
@onready var _shot_sound: AudioStreamPlayer = $Sounds/Shot
@onready var _reload_sound: AudioStreamPlayer = $Sounds/Reload
@onready var _dry_fire_sound: AudioStreamPlayer = $Sounds/DryFire
@onready var _swing_sound: AudioStreamPlayer = $Sounds/Swing
@onready var _hit_sound: AudioStreamPlayer = $Sounds/Hit
@onready var _kill_sound: AudioStreamPlayer = $Sounds/Kill


func _ready() -> void:
	var is_mine := is_multiplayer_authority()
	_model.visible = is_mine  # the others see the gun in the hand of the body (X21-A, HeldGun)
	_hud.visible = is_mine
	_hit_mark.visible = false
	_size_mark(HIT_MARK_SIZE)
	_place_kill_mark()
	_knife.visible = false
	_knife_shape.radius = KnifeRules.RANGE
	set_physics_process(is_mine)
	set_process_unhandled_input(is_mine)
	if is_mine:
		# The variables of the player are not ready yet: its children come first.
		(_player.get_node("Health") as Health).state_changed.connect(_on_state_changed)
	_show_ammo()


## On the PC of the owner, back to her slot: every gun with a full magazine and reserve, at a
## new match or back from spectator at the end of a wave (N17-A, N22-A, N31-A).
func refill() -> void:
	for slot in slots.size():
		_ammo[slot] = WeaponRules.magazine(slots[slot])
		_reserve[slot] = WeaponRules.max_reserve(slots[slot], reserve_share())
	_reload_left = 0.0
	_show_ammo()


## Server only, on the backup: every gun full, on the PC of the owner (G29-Ok).
func fill_up() -> void:
	if is_multiplayer_authority():
		refill()
	else:
		_refill_from_server.rpc_id(get_multiplayer_authority())


## Server only, at a new match: only the pistol again, here and on the PC of the owner (N31-A).
func reset() -> void:
	owned = [WeaponRules.Weapon.PISTOL]
	_player.hand.reset()
	if is_multiplayer_authority():
		_keep_only_the_pistol()
	else:
		_reset_from_server.rpc_id(get_multiplayer_authority())


## Server only: true when she can have [param held] in the hand (L24-B).
func has(held: int) -> bool:
	return KnifeRules.can_hold(held, owned)


## Server only: her [param weapon], with the number it has now, upgraded or not, or -1.
func version_of(weapon: int) -> int:
	return owned_in(WeaponRules.find(owned, weapon))


## Server only: the gun in [param slot], or -1 with none.
func owned_in(slot: int) -> int:
	return owned[slot] if slot >= 0 and slot < owned.size() else -1


## On every PC: true when the gun the others see in her hand is upgraded.
func shows_upgraded() -> bool:
	return WeaponRules.is_upgraded(_player.hand.held)


## Owner: the magazine and the reserve of the gun in [param slot], or none.
func ammo_in(slot: int) -> Vector2i:
	return Vector2i(_ammo[slot], _reserve[slot]) if slot < slots.size() else Vector2i.ZERO


## Times the reserve of the others, by her class (N254-A).
func reserve_share() -> float:
	return ClassRules.reserve(_player.character)


## In a message: true on the server, when it came from the owner of this player (L12-A).
func from_owner() -> bool:
	return (
		multiplayer.is_server()
		and multiplayer.get_remote_sender_id() == get_multiplayer_authority()
	)


## Server only: the gun in [param slot] leaves her, for the machine. The PC of the owner does the
## same with [method lose].
func release(slot: int) -> int:
	return owned.pop_at(slot)


## Owner: the gun in [param slot] went into the machine: the other one comes to the hand, or the
## knife with no other (N197-A).
func lose(slot: int) -> void:
	if slot < 0 or slot >= slots.size():
		return
	var before := held()
	var next := KnifeRules.HAND if hand == KnifeRules.HAND or slots.size() == 1 else 0
	megaphone.stop()
	slots.remove_at(slot)
	_ammo.remove_at(slot)
	_reserve.remove_at(slot)
	gun_hand = 0
	hand = KnifeRules.HAND
	_switch_to(next, true)
	_previous = before


func _unhandled_input(event: InputEvent) -> void:
	if not Player.controls_enabled or _player.health.state == DownRules.State.SPECTATOR:
		return
	if _strike_left > 0.0:
		return  # no switch in the middle of a strike
	var standing := _player.health.is_standing()  # down, no knife (N51-A)
	if event.is_action_pressed("weapon_1"):
		_switch_to(0)
	elif event.is_action_pressed("weapon_2"):
		_switch_to(1)
	elif event.is_action_pressed("weapon_3") and standing:
		_switch_to(KnifeRules.HAND)
	elif event.is_action_pressed("switch_weapon"):
		_switch_to(KnifeRules.next_hand(hand, slots.size(), standing))


func _physics_process(delta: float) -> void:
	# A spectator has no gun, and the click picks the colleague to follow (N15-A).
	var watching := _player.health.state == DownRules.State.SPECTATOR
	_model.visible = not watching
	_hud.visible = not watching
	var playing := Player.controls_enabled and not watching
	var knife := hand == KnifeRules.HAND
	var free := playing and not _player.has_hands_busy() and not _player.builder.holds_fire()
	# No aim with the knife, nor in a quick strike (G26-Ok).
	aiming = free and not knife and _strike_left <= 0.0 and Input.is_action_pressed("aim")
	if WeaponRules.has_scope(held()) and (_reload_left > 0.0 or _switch_left > 0.0):
		aiming = false  # the scope leaves the eye while the gun goes down
	_time_since_shot += delta
	_switch_left = maxf(0.0, _switch_left - delta)
	_strike_left = maxf(0.0, _strike_left - delta)
	if knife and _player.health.state == DownRules.State.DOWN:
		_switch_to(gun_hand)  # down, she only shoots: the last gun comes back (N48-A, N51-A)
	_update_reload(delta)
	# No shot, reload or strike while switching or striking (N30-A, G20-A, G25-A).
	var can_act := free and _switch_left <= 0.0 and _strike_left <= 0.0
	if megaphone.is_on() and megaphone.advance(delta, Input.is_action_pressed("shoot"), can_act):
		_spend_shot()
	if scanner.advance(delta, can_act and not knife and _scans()):
		_ammo[hand] -= 1
		_show_ammo()
	# The knife also strikes while she heals, and cuts the beam (N320-A).
	var can_strike := can_act or (playing and _player.healer.is_healing() and _strike_left <= 0.0)
	if can_strike and _player.health.is_standing() and _strikes(knife):
		_strike(not knife)
	elif can_act and not knife and megaphone.voice != DeployRules.Voice.SCREAM:
		_use_gun()
	shop.update(playing, delta)
	_player.hand.report(held())  # the others see it in her hand (X21-A, L24-B)
	_update_view(delta)


## Owner, with a gun in the hand: R reloads, and the trigger shoots, or reloads an empty gun. The
## Crossbow reloads by itself, after its kick (G50-A).
func _use_gun() -> void:
	var weapon := slots[hand]
	var reloading := _reload_left > 0.0
	if (
		WeaponRules.reloads_alone(weapon)
		and _recoil <= 0.0
		and WeaponRules.reloads_on_click(_ammo[hand], reloading, _reserve[hand])
	):
		_start_reload()
	elif Input.is_action_just_pressed("reload"):
		if WeaponRules.can_reload(_ammo[hand], reloading, _reserve[hand], weapon):
			_start_reload()
	elif _trigger(weapon):
		var coffee := PowerUps.coffee_on(get_tree())
		if WeaponRules.can_shoot(_ammo[hand], reloading, _time_since_shot, weapon, coffee):
			if DeployRules.screams(weapon):
				megaphone.charge()
			elif not DeadlineRules.sticks(weapon):
				_shoot()
		elif Input.is_action_just_pressed("shoot"):
			if WeaponRules.reloads_on_click(_ammo[hand], reloading, _reserve[hand]):
				_start_reload()
			elif WeaponRules.dry_fires(_ammo[hand], reloading, _reserve[hand]):
				_dry_fire_sound.play()


## Owner, with a gun in the hand: true while the laser of the Deadline is on. It needs ammo, even
## though only a stuck laser spends it (N181-A).
func _scans() -> bool:
	if not DeadlineRules.sticks(slots[hand]) or not Input.is_action_pressed("shoot"):
		return false
	return _ammo[hand] > 0 and _reload_left <= 0.0


## Owner: a fall cancels the charge of the Deploy, or cuts its scream (N170-A, N177-A). Down,
## she may charge again, as she may shoot.
func _on_state_changed() -> void:
	if not _player.health.is_standing():
		megaphone.stop()


## True on V, or on a click with the knife in the hand: once per press (K15-A, G26-Ok).
func _strikes(knife: bool) -> bool:
	if Input.is_action_just_pressed("melee"):
		return true
	return knife and Input.is_action_just_pressed("shoot")


## An automatic gun fires while the button is held; the others, once per click (G5-A, G13-A). With
## the coffee, the pistol is automatic too (N190-A).
func _trigger(weapon: int) -> bool:
	if WeaponRules.is_automatic(weapon, PowerUps.coffee_on(get_tree())):
		return Input.is_action_pressed("shoot")
	return Input.is_action_just_pressed("shoot")


func _update_reload(delta: float) -> void:
	if _reload_left <= 0.0:
		return
	var own := ClassRules.reload_pace(_player.character, _player.coffees.levels)  # N256-A
	_reload_left -= delta * own * PowerUpRules.pace(PowerUps.coffee_on(get_tree()))  # N189-A
	if _reload_left <= 0.0:
		_reload_sound.stop()  # it may be longer than a reload with the coffee
		var after := WeaponRules.after_reload(_ammo[hand], _reserve[hand], slots[hand])
		_ammo[hand] = after.x
		_reserve[hand] = after.y
		_show_ammo()


func _start_reload() -> void:
	megaphone.stop()
	_reload_left = WeaponRules.reload_time(slots[hand])
	_reload_sound.stream = GunFeel.reload_sound(slots[hand])
	_reload_sound.play()
	_show_ammo()


## Takes the gun in [param slot], or the knife with [constant KnifeRules.HAND]: the one in the
## hand goes down and the other comes up in [constant WeaponRules.SWITCH_TIME], and a reload
## stops (N30-A, N49-A).
func _switch_to(slot: int, again := false) -> void:
	var valid := (slot >= 0 and slot < slots.size()) or slot == KnifeRules.HAND
	if not valid or (slot == hand and not again):
		return
	megaphone.stop()
	_player.healer.cut()  # N320-A
	_previous = held()
	hand = slot
	if slot != KnifeRules.HAND:
		gun_hand = slot
	_reload_left = 0.0
	_reload_sound.stop()
	_switch_left = WeaponRules.SWITCH_TIME
	_show_ammo()


## Owner: the healing device takes the hands (H63-A): a reload stops, as in a switch.
func put_away() -> void:
	megaphone.stop()
	_reload_left = 0.0
	_reload_sound.stop()


## One shot less in the magazine, with the kick of the gun.
func _spend_shot() -> void:
	_ammo[hand] -= 1
	_time_since_shot = 0.0
	_recoil = 1.0
	_show_ammo()


## Fires one shot from the middle of the screen: each pellet inside the cone of the spread
## (G7-A, G12-A).
func _shoot() -> void:
	var weapon := slots[hand]
	_spend_shot()
	GunFeel.play_shot(_shot_sound, weapon)
	var origin := _camera.global_position
	var forward := -_camera.global_basis.z
	var spread := WeaponRules.spread_degrees(aiming, weapon)
	var directions := PackedVector3Array()
	for pellet in WeaponRules.pellets(weapon):
		directions.append(WeaponRules.spread_direction(forward, spread, _rng.randf(), _rng.randf()))
	if not GrenadeRules.throws(weapon):  # the server tells who a grenade got
		_mark_hits(origin, directions, weapon)
	if GunFeel.flashes(weapon):
		_flash_left = FLASH_TIME
	var mouth := _models[WeaponRules.base(weapon)].get_node("Flash") as Node3D
	GunFeel.show_shot(self, weapon, mouth.global_position, origin, directions)
	if multiplayer.is_server():
		_apply_shot(origin, directions, weapon)
	else:
		_report_shot.rpc_id(1, origin, directions, weapon)


## Owner: the "x" right away, when her own PC sees a line of the shot hit a zombie.
func _mark_hits(origin: Vector3, directions: PackedVector3Array, weapon: int) -> void:
	var space := get_world_3d().direct_space_state
	var hit_any := false
	var head_any := false
	for direction in directions:
		for hit in ShotLine.trace(space, origin, direction, WeaponRules.targets(weapon)):
			if Zombie.hit_by(hit.collider) != null:
				hit_any = true
				head_any = head_any or Zombie.is_head(hit.collider)
			var other := ShotTarget.hit_by(hit.collider)
			if other != null and other.open:
				hit_any = true
				head_any = head_any or ShotTarget.is_head(hit.collider)
	if hit_any:
		show_hit_mark(head_any)


## Sent by the PC of the player to the server: "I shot from here, this way, with this gun"
## (L10-A). The server checks that it came from the owner of this player (L12-A) and that she
## has the gun (L15-A).
@rpc("any_peer", "call_remote", "reliable")
func _report_shot(origin: Vector3, directions: PackedVector3Array, weapon: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() != get_multiplayer_authority():
		return
	if not (weapon in owned) or not origin.is_finite():
		return
	if directions.is_empty() or directions.size() > WeaponRules.pellets(weapon):
		return
	var clean := PackedVector3Array()
	for direction in directions:
		if not direction.is_finite() or direction.is_zero_approx():
			return
		clean.append(direction.normalized())
	_apply_shot(origin, clean, weapon)


## Server only: traces each pellet on its own zombies and applies the damage (G3-B, G4-A).
## The head is the ball that follows the animation of the server (X52-A).
## Each zombie the shot hit pays once: the hit, or the kill in its place, on the head if any
## pellet hit the head (G10-A, N23-A, N29-A). Down, she earns the same (N24-A).
## The others see the flash of the gun, or its papers (N70-A, N79-A, X94-A).
## The objects on the way, up to the wall or the zombie it hit, take a push (N86-B).
## Each part of a zombie that a pellet got swings once (N130-A).
## An arrow of the Crossbow goes through some zombies, and a grenade leaves to burst later (G50-A).
func _apply_shot(origin: Vector3, directions: PackedVector3Array, weapon: int) -> void:
	_player.hand.tell_shot(WeaponRules.base(weapon), origin, directions)
	if GrenadeRules.throws(weapon):
		var grenades := get_tree().get_first_node_in_group(Grenades.GROUP) as Grenades
		if grenades != null:
			grenades.launch(self, weapon, origin, directions[0])
		return
	var damage := {}  # Zombie -> the damage of all its pellets
	var head := {}  # Zombie -> true if a pellet hit the head
	var parts := {}  # Zombie -> the parts its pellets got, each one once
	var others := {}  # ShotTarget -> the damage of all its pellets
	var space := get_world_3d().direct_space_state
	var targets := WeaponRules.targets(weapon)
	for direction in directions:
		var hits := ShotLine.trace(space, origin, direction, targets)
		var end := ShotLine.end(hits, origin, direction, targets)
		Prop.shove_line(space, origin, end, PropRules.pellet_push(weapon))
		for hit in hits:
			var other := ShotTarget.hit_by(hit.collider)
			if other != null:
				var on_head := ShotTarget.is_head(hit.collider)
				others[other] = others.get(other, 0) + WeaponRules.damage(on_head, weapon)
			var zombie := Zombie.hit_by(hit.collider)
			if zombie == null or not zombie.is_alive():
				continue  # a wall, or already dead, lying on the floor: no money
			var headshot := Zombie.is_head(hit.collider)
			damage[zombie] = damage.get(zombie, 0) + WeaponRules.damage(headshot, weapon)
			head[zombie] = head.get(zombie, false) or headshot
			var far := origin + direction * WeaponRules.RANGE
			var part := zombie.part_hit(hit.collider, origin, far)
			if not part in parts.get_or_add(zombie, []):
				parts[zombie].append(part)
	for zombie: Zombie in damage:
		zombie.flinch.rpc(parts[zombie], directions[0])
		hit(zombie, damage[zombie], head[zombie])
	for other: ShotTarget in others:
		hit_target(other, others[other])


## Owner: one strike of the knife, with the knife in the hand or quick on V (K15-A). The hit
## shows right away from a local check, and the server decides it from the same press
## (L18-A, G26-Ok).
func _strike(quick: bool) -> void:
	_strike_left = KnifeRules.STRIKE_TIME
	_quick = quick
	_reload_left = 0.0  # V stops a reload (G25-A)
	_reload_sound.stop()
	megaphone.stop()  # and the Deploy (N170-A, N177-A)
	_player.healer.cut()  # and the healing beam (N320-A)
	_show_ammo()
	var origin := _player.global_position
	var forward := -_camera.global_basis.z
	_swing_sound.play()
	if _knife_target(origin, forward) != null or _knife_other(origin, forward) != null:
		show_hit_mark(false)  # always white: no bonus on the head (H21-Ok)
		_hit_sound.play()
	if multiplayer.is_server():
		_apply_strike(origin, forward)
	else:
		_report_strike.rpc_id(1, origin, forward)


## Sent by the PC of the player to the server: "I struck from here, this way" (L18-A). The
## server checks that it came from the owner of this player.
@rpc("any_peer", "call_remote", "reliable")
func _report_strike(origin: Vector3, forward: Vector3) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() != get_multiplayer_authority():
		return
	if origin.is_finite() and forward.is_finite() and not forward.is_zero_approx():
		_apply_strike(origin, forward.normalized())


## Server only: the closest zombie within reach takes the damage, and she earns as on a shot:
## the hit, or the kill in its place (G19-B, G21-A). Down, she only shoots (N48-A). The body of
## the zombie swings back, away from her (N131-A).
func _apply_strike(origin: Vector3, forward: Vector3) -> void:
	if not _player.health.is_standing():
		return
	var zombie := _knife_target(origin, forward)
	if zombie != null:
		zombie.flinch.rpc([FlinchRules.Part.BODY], Vector3(forward.x, 0.0, forward.z))
		hit(zombie, KnifeRules.DAMAGE, false)
		return
	var other := _knife_other(origin, forward)
	if other != null:
		hit_target(other, KnifeRules.DAMAGE)


## On every PC: true with the bonus of the war cry (RF-80).
func is_boosted() -> bool:
	return _player.rally.is_boosted()


## Server only: [param zombie] takes [param amount], or dies with the one-shot kills (G32-Ok),
## and she earns the hit or the kill, doubled while the double money lasts (G10-A, G31-A). A
## kill may leave a power-up (N52-A), and plays the stamp on her PC (X161-A). When
## [param only_kill], a hit that does not kill pays nothing (G40-A). The 404 gives nothing (N221-A).
## Everything she does to a zombie comes here, and so takes the bonus of the war cry (N332-A).
func hit(zombie: Zombie, amount: int, headshot: bool, only_kill := false) -> void:
	amount = RallyRules.damage(amount, is_boosted())
	var power_ups := get_tree().get_first_node_in_group(PowerUps.GROUP) as PowerUps
	var overclock := power_ups != null and power_ups.overclock()
	var doubled := power_ups != null and power_ups.doubled()
	var killed := zombie.take_damage(PowerUpRules.damage(amount, zombie.health, overclock))
	var extra := ZombieKinds.is_extra(zombie.kind)
	if (killed or not only_kill) and not extra:
		var reward := MoneyRules.reward(killed, headshot, zombie.kind)
		_player.wallet.earn(PowerUpRules.money(reward, doubled))
	if not killed:
		return
	_player.tally.add_kill(headshot)
	if power_ups != null and not extra:
		power_ups.on_kill(zombie)
	if is_multiplayer_authority():
		_show_kill()
	else:
		_kill_from_server.rpc_id(get_multiplayer_authority())


## Server only: as [method hit], for what is not a zombie (RF-35). It pays nothing: the prize comes
## at the end of the fight.
func hit_target(target: ShotTarget, amount: int) -> void:
	var power_ups := get_tree().get_first_node_in_group(PowerUps.GROUP) as PowerUps
	var overclock := power_ups != null and power_ups.overclock()
	target.take(RallyRules.damage(amount, is_boosted()), overclock)


## The closest [ShotTarget] within reach of the knife, or null. The reach counts from its side.
func _knife_other(origin: Vector3, forward: Vector3) -> ShotTarget:
	var others: Array[ShotTarget] = []
	var feet: Array[Vector3] = []
	for other in ShotTarget.all_open(get_tree()):
		if _wall_between(origin, other.global_position):
			continue
		others.append(other)
		feet.append(other.global_position.move_toward(origin, other.radius))
	var index := KnifeRules.pick(origin, forward, feet)
	return others[index] if index >= 0 else null


## The closest living zombie within reach of the knife of a player with the feet at
## [param origin], with no wall of the map in the way, or null (G20-A, G22-A, G23-A, G24-A).
func _knife_target(origin: Vector3, forward: Vector3) -> Zombie:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _knife_shape
	query.transform = Transform3D(Basis.IDENTITY, origin + Vector3.UP * KnifeRules.REACH_HEIGHT)
	query.collision_mask = ZOMBIE_MASK
	var zombies: Array[Zombie] = []
	var feet: Array[Vector3] = []
	for hit in get_world_3d().direct_space_state.intersect_shape(query):
		var zombie := hit.collider as Zombie
		if zombie == null or not zombie.is_alive() or zombie in zombies:
			continue
		if _wall_between(origin, zombie.global_position):
			continue
		zombies.append(zombie)
		feet.append(zombie.global_position)
	var index := KnifeRules.pick(origin, forward, feet)
	return zombies[index] if index >= 0 else null


## True when a wall of the map cuts the line between the two feet, at
## [constant KnifeRules.REACH_HEIGHT]; a barricade does not, as on a shot (G24-A).
func _wall_between(feet: Vector3, zombie: Vector3) -> bool:
	var lift := Vector3.UP * KnifeRules.REACH_HEIGHT
	var query := PhysicsRayQueryParameters3D.create(feet + lift, zombie + lift, WALL_MASK)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## Server only: [param weapon] with a full magazine and reserve, from the wall, the box or the
## upgrade machine.
func give_full(weapon: int, slot: int, hand_ammo: int, hand_reserve: int) -> void:
	var reserve := WeaponRules.max_reserve(weapon, reserve_share())
	give(weapon, slot, Vector2i(WeaponRules.magazine(weapon), reserve), hand_ammo, hand_reserve)


## Server only: gives [param weapon] with [param ammo] (magazine, reserve), or fills its ammo
## when she has it (G14-A, N38-B). With both slots full, the new gun takes the place of the one
## in [param slot], the hand (G9-A), or the last gun held with the knife in the hand (N47-A),
## which falls to the floor with the ammo her PC said it had (N39, N43-A, N44-A). The PC of the
## owner then takes the gun or the ammo. An upgraded gun takes the place of the same one not
## upgraded, bought while it was in the machine.
func give(weapon: int, slot: int, ammo: Vector2i, hand_ammo: int, hand_reserve: int) -> void:
	var mine := version_of(weapon)
	if mine >= weapon:
		if is_multiplayer_authority():
			_fill(weapon)
		else:
			_fill_from_server.rpc_id(get_multiplayer_authority(), weapon)
		return
	slot = clampi(slot, 0, maxi(0, owned.size() - 1))
	if owned.size() >= WeaponRules.MAX_WEAPONS and mine < 0:
		var dropped := owned[slot]
		var left := DropRules.clean_ammo(dropped, hand_ammo, hand_reserve, reserve_share())
		var drops := get_tree().get_first_node_in_group(Drops.GROUP) as Drops
		if drops != null:
			drops.drop(dropped, left.x, left.y, _player)
	owned = WeaponRules.after_buying(owned, slot, weapon)
	var new_slot := owned.find(weapon)
	if is_multiplayer_authority():
		_take(weapon, new_slot, ammo.x, ammo.y)
	else:
		_take_from_server.rpc_id(get_multiplayer_authority(), weapon, new_slot, ammo.x, ammo.y)


@rpc("any_peer", "call_remote", "reliable")
func _take_from_server(weapon: int, slot: int, ammo: int, reserve: int) -> void:
	if multiplayer.get_remote_sender_id() == 1:
		_take(weapon, slot, ammo, reserve)


@rpc("any_peer", "call_remote", "reliable")
func _fill_from_server(weapon: int) -> void:
	if multiplayer.get_remote_sender_id() == 1:
		_fill(weapon)


@rpc("any_peer", "call_remote", "reliable")
func _refill_from_server() -> void:
	if multiplayer.get_remote_sender_id() == 1:
		refill()


@rpc("any_peer", "call_remote", "reliable")
func _reset_from_server() -> void:
	if multiplayer.get_remote_sender_id() == 1:
		_keep_only_the_pistol()


## Sent by the server to the PC of the player: one of her shots or strikes killed a zombie
## (X161-A).
@rpc("any_peer", "call_remote", "reliable")
func _kill_from_server() -> void:
	if multiplayer.get_remote_sender_id() == 1:
		_show_kill()


## Owner: the new gun goes into [param slot], with [param ammo] in the magazine and
## [param reserve], and comes to the hand (G9-A): full from the wall or the box, as it was from
## the floor (N43-A).
func _take(weapon: int, slot: int, ammo: int, reserve: int) -> void:
	if slot < 0 or slot > slots.size() or slot >= WeaponRules.MAX_WEAPONS:
		return
	if slot == slots.size():
		slots.append(weapon)
		_ammo.append(0)
		_reserve.append(0)
	else:
		slots[slot] = weapon
	_ammo[slot] = ammo
	_reserve[slot] = reserve
	_switch_to(slot, true)


## Owner: the ammo of [param weapon] bought on the wall: a full magazine and reserve (G14-A).
func _fill(weapon: int) -> void:
	var slot := WeaponRules.find(slots, weapon)
	if slot < 0:
		return
	_ammo[slot] = WeaponRules.magazine(slots[slot])
	_reserve[slot] = WeaponRules.max_reserve(slots[slot], reserve_share())
	if slot == hand:
		_reload_left = 0.0
	_show_ammo()


func _keep_only_the_pistol() -> void:
	megaphone.stop()
	slots = [WeaponRules.Weapon.PISTOL]
	_ammo = [WeaponRules.MAGAZINE]
	_reserve = [WeaponRules.INFINITE]
	hand = 0
	gun_hand = 0
	_previous = WeaponRules.Weapon.PISTOL
	_reload_left = 0.0
	_switch_left = 0.0
	_strike_left = 0.0
	_show_ammo()


## The "x" of a hit; it also shows under the skull of a kill (H38-B).
func show_hit_mark(headshot: bool) -> void:
	_mark_left = HIT_MARK_TIME
	_hit_mark.modulate = HEAD_MARK_COLOR if headshot else BODY_MARK_COLOR


## Owner: one of her shots or strikes killed a zombie, as the server says: the kill sound and
## the gold skull over the crosshair (X161-A, X171, H33-A).
func _show_kill() -> void:
	_kill_sound.play()
	_since_kill = 0.0


## The skull of a kill, [constant KillMarkRules.SIZE] px, on the middle of the crosshair, gold;
## it grows and shrinks around its middle (H35-B, H40-B).
func _place_kill_mark() -> void:
	var half := KillMarkRules.SIZE / 2.0
	_kill_mark.offset_left = -half
	_kill_mark.offset_top = -half
	_kill_mark.offset_right = half
	_kill_mark.offset_bottom = half
	_kill_mark.pivot_offset = Vector2(half, half)
	_kill_mark.modulate = KILL_MARK_COLOR
	_kill_mark.visible = false


## The two lines of the "x", turned 45° each way in the scene, cross on the middle of the
## crosshair for an "x" of [param side] px, always [constant MARK_WIDTH] px thin (H31-A).
func _size_mark(side: float) -> void:
	for line: ColorRect in _hit_mark.get_children():
		line.size = Vector2(side * sqrt(2.0), MARK_WIDTH)
		line.pivot_offset = line.size / 2.0
		line.position = -line.size / 2.0


## Bottom right (H25-A): the name of the gun on top, and below it the magazine, big, and the
## reserve, in red at 0; "Grampeador", "12 / ∞" (H14-A, H24-A) for the pistol; only "Régua"
## (X25-Ok, H24-A) for the knife. The name goes away after a moment: see [WeaponName].
func _show_ammo() -> void:
	var knife := hand == KnifeRules.HAND
	_magazine_label.get_parent().visible = not knife
	_weapon_label.write(KnifeRules.NAME if knife else WeaponRules.weapon_name(slots[hand]))
	if knife:
		return
	_magazine_label.text = str(_ammo[hand])
	_reserve_label.text = "/ %s" % WeaponRules.reserve_text(_reserve[hand])
	var empty := _reserve[hand] == 0
	_reserve_label.theme_type_variation = &"HudReserveEmpty" if empty else &"HudReserve"


## What the hand holds: a gun of [enum WeaponRules.Weapon], or [constant KnifeRules.HELD].
func held() -> int:
	return KnifeRules.HELD if hand == KnifeRules.HAND else slots[hand]


## The 3D gun slides to the center while aiming, kicks up on a shot and goes down and back
## while reloading or switching; the flash and the hit mark show for a moment (X10-A, N30-A).
## The knife stabs forward and back; on V, the gun goes down while it comes up and stabs
## (X25-Ok). Aiming the Sniper, the scope takes the place of the gun and of the crosshair (G50-A).
func _update_view(delta: float) -> void:
	_aim_amount = move_toward(_aim_amount, 1.0 if aiming else 0.0, delta / WeaponRules.AIM_TIME)
	_recoil = move_toward(_recoil, 0.0, delta / RECOIL_TIME)
	_flash_left -= delta
	_mark_left -= delta
	_since_kill += delta
	var drop := 0.0
	var shown := held()
	var stab := KnifeRules.stab(_strike_left) if _strike_left > 0.0 else 0.0
	var quick := _quick and _strike_left > 0.0
	if quick:
		drop = RELOAD_DROP * stab
	elif _switch_left > 0.0:
		var progress := 1.0 - _switch_left / WeaponRules.SWITCH_TIME
		drop = RELOAD_DROP * sin(PI * progress)
		if progress < 0.5:
			shown = _previous  # the old gun goes down, then the new one comes up
	elif _reload_left > 0.0:
		var progress := 1.0 - _reload_left / WeaponRules.reload_time(slots[hand])
		drop = RELOAD_DROP * sin(PI * progress)
	# The cup, the medical kit, the healing device, the fuel can or the network cabinet is in front.
	var lift := maxf(_player.coffees.lift(), _player.medkits.lift())
	drop = maxf(drop, RELOAD_DROP * maxf(lift, _player.healer.lift()))
	drop = RELOAD_DROP if _player.is_carrying() or _player.is_at_rack() else drop
	_model.position = HIP_POSITION.lerp(AIM_POSITION, _aim_amount) + Vector3.DOWN * drop
	_model.rotation.x = deg_to_rad(GunFeel.kick(slots[gun_hand]) if slots else 0.0) * _recoil
	var flashes := _flash_left > 0.0 and Options.flashing  # X287-A
	var scoped := aiming and _aim_amount >= 1.0 and WeaponRules.has_scope(shown)
	_scope.visible = scoped
	_crosshair.visible = not scoped
	_loaded_arrow.visible = hand < slots.size() and _ammo[hand] > 0
	for weapon in _models.size():
		var in_hand := weapon == WeaponRules.base(shown) and not scoped
		_models[weapon].visible = in_hand
		_models[weapon].get_node("Flash").visible = in_hand and flashes
		if in_hand:
			UpgradeGlow.show_on(_models[weapon], WeaponRules.is_upgraded(shown), is_boosted())
	UpgradeGlow.show_on(_knife, false, is_boosted())
	# In a quick strike, the knife comes up from below as the gun goes down.
	var knife_drop := RELOAD_DROP * (1.0 - stab) if quick else drop
	_knife.visible = _model.visible and (shown == KnifeRules.HELD or quick)
	_knife.position = (
		KNIFE_POSITION + Vector3.DOWN * knife_drop + Vector3.FORWARD * STAB_DISTANCE * stab
	)
	_hit_mark.visible = _mark_left > 0.0
	_kill_mark.visible = KillMarkRules.showing(_since_kill)
	if _kill_mark.visible:
		_kill_mark.scale = Vector2.ONE * KillMarkRules.scale_at(_since_kill)
		_kill_mark.modulate.a = KillMarkRules.alpha_at(_since_kill)
