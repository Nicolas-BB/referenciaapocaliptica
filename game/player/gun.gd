class_name Gun
extends Node3D
## The guns of a player, held by the camera (F8-A, F14-A): the pistol of the start and one gun
## bought on the wall, Daily or Sprint (G9-A, G12-A, G13-A).
## On the PC that owns the player: the buttons, the switch with 1, 2 and the mouse wheel
## (N30-A), the magazine and the reserve, the reload, the 3D guns, the 2D crosshair,
## hit mark and ammo count (X10-A, H14-A), and the text to buy by a wall gun (K6-A, H13-A), by
## the mystery box (K9-B, H18-Ok, H19-Ok) or to pick up a gun on the floor (K13-Ok, H20-Ok).
## Hits show right away from a local check, and the server, told "I shot from here, this way,
## with this gun", decides the damage and the money (L10-A, L12-A, G10-A, N29-A).
## The server keeps the guns each player has: it sells them and checks each shot (L15-A). With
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
## does the Deadline: its laser sticks to a zombie, in the Scanner node (N166-A).
## A gun may go through the machine that upgrades it, in the Upgrader node (PES-62): meanwhile it
## is in no slot, and she may have none, only the knife. An upgraded gun has its own number
## ([method WeaponRules.upgrade]), in the slots as in the messages.

## The sound of a shot of each [enum WeaponRules.Weapon] but the two lasers, in that order, and
## how loud it plays: the Sprint fires 10 a second, so a little lower.
const SHOT_SOUNDS: Array[AudioStream] = [
	preload("res://assets/sounds/stapler_shot.ogg"),
	preload("res://assets/sounds/daily_shot.ogg"),
	preload("res://assets/sounds/sprint_shot.ogg"),
]
const SHOT_VOLUMES_DB: Array[float] = [0.0, 0.0, -4.0]
const SHOT_MASK := 1 | 4  # physics layers 1 (world) and 3 (zombies)
const ZOMBIE_MASK := 4  # physics layer 3 (zombies): who the knife looks for
const WALL_MASK := 1  # physics layer 1 (world): a wall of the map stops the knife (G24-A)
const KNIFE_POSITION := Vector3(0.15, -0.2, -0.4)  # bottom right, a little inside the guns
const STAB_DISTANCE := 0.25  # m the knife goes forward in a strike (X25-Ok)
const HIP_POSITION := Vector3(0.22, -0.2, -0.45)  # bottom right of the screen
const AIM_POSITION := Vector3(0.0, -0.12, -0.35)  # bottom center
const RECOIL_TIME := 0.1  # s to kick up and come back (X10-A)
const RECOIL_DEG := 12.0
const FLASH_TIME := 0.05  # s
const HIT_MARK_TIME := 0.2  # s (X10-A)
const HIT_MARK_SIZE := 16.0  # px: the side of the "x", two lines crossing (H31-A)
const MARK_WIDTH := 2.0  # px: the lines of the "x", as thin as the crosshair (H31-A, H32-A)
const RELOAD_DROP := 0.35  # m the gun goes down while reloading or switching
const BODY_MARK_COLOR := Color(1, 1, 1)
const HEAD_MARK_COLOR := Color(0.95, 0.15, 0.15)
const KILL_MARK_COLOR := Color(1.0, 0.78, 0.2)  # the skull, gold (H29-A, H35-B)
const POOR_COLOR := Color(1.0, 0.35, 0.35)  # the text of a price without the money (H13-A)
const BUY_WAIT := 0.5  # s between two requests to buy, while the answer of the server comes
const BUY_SLACK := 0.5  # m the server adds to the distance: it knows the owner's position

## True while the own player holds the aim button: the player zooms, turns slower and does
## not run (G8-A).
var aiming := false
## Owner: the guns in the slots, as [enum WeaponRules.Weapon], and the slot in the hand, or
## [constant KnifeRules.HAND] with the knife (N49-A).
var slots: Array[int] = [WeaponRules.Weapon.PISTOL]
var hand := 0

var _ammo: Array[int] = [WeaponRules.MAGAZINE]  # owner, by slot
var _reserve: Array[int] = [WeaponRules.INFINITE]  # owner, by slot
var _owned: Array[int] = [WeaponRules.Weapon.PISTOL]  # server only: the guns she has
var _reload_left := 0.0  # s; more than 0 while reloading
var _switch_left := 0.0  # s; more than 0 while one gun goes down and the other comes up
var _previous: int = WeaponRules.Weapon.PISTOL  # what goes down in a switch, as in _held
var _gun_hand := 0  # owner: the slot of the last gun in the hand, the one a new gun takes (N47-A)
var _strike_left := 0.0  # s; more than 0 while the knife strikes (G20-A)
var _quick := false  # the strike going on came from V, with a gun in the hand (K15-A)
var _knife_shape := SphereShape3D.new()
var _time_since_shot := 10.0
var _buy_wait := 0.0
var _aim_amount := 0.0  # 0 at the hip, 1 aiming
var _recoil := 0.0  # 1 right after a shot, back to 0 in RECOIL_TIME
var _flash_left := 0.0
var _mark_left := 0.0
var _since_kill := KillMarkRules.TIME  # s since the last kill of the owner, for the skull
var _rng := RandomNumberGenerator.new()

@onready var megaphone: Megaphone = $Megaphone
@onready var scanner: Scanner = $Scanner
@onready var upgrader: Upgrader = $Upgrader

@onready var _camera: Camera3D = get_parent()
@onready var _player: Player = _camera.get_parent()
@onready var _model: Node3D = $Model
## The 3D gun of each [enum WeaponRules.Weapon], in the order of the enum.
@onready var _models: Array[Node3D] = [
	$Model/Pistol, $Model/Daily, $Model/Sprint, $Model/Deploy, $Model/Deadline
]
@onready var _knife: Node3D = $Knife
@onready var _hud: CanvasLayer = $Hud
@onready var _hit_mark: Control = $Hud/HitMark
@onready var _kill_mark: TextureRect = $Hud/KillMark
@onready var _weapon_label: WeaponName = $Hud/Ammo/Name
@onready var _magazine_label: Label = $Hud/Ammo/Count/Magazine
@onready var _reserve_label: Label = $Hud/Ammo/Count/Reserve
@onready var _prompt: KeyPrompt = $Hud/Prompt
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
	_prompt.visible = false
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
		_reserve[slot] = WeaponRules.max_reserve(slots[slot])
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
	_owned = [WeaponRules.Weapon.PISTOL]
	_player.hand.reset()
	if is_multiplayer_authority():
		_keep_only_the_pistol()
	else:
		_reset_from_server.rpc_id(get_multiplayer_authority())


## Server only: true when she can have [param held] in the hand (L24-B).
func has(held: int) -> bool:
	return KnifeRules.can_hold(held, _owned)


## Server only: her [param weapon], with the number it has now, upgraded or not, or -1.
func version_of(weapon: int) -> int:
	return owned_in(WeaponRules.find(_owned, weapon))


## Server only: the gun in [param slot], or -1 with none.
func owned_in(slot: int) -> int:
	return _owned[slot] if slot >= 0 and slot < _owned.size() else -1


## On every PC: true when the gun the others see in her hand is upgraded.
func shows_upgraded() -> bool:
	return WeaponRules.is_upgraded(_player.hand.held)


## Owner: the magazine and the reserve of the gun in [param slot], or none.
func ammo_in(slot: int) -> Vector2i:
	return Vector2i(_ammo[slot], _reserve[slot]) if slot < slots.size() else Vector2i.ZERO


## Owner: true on a tap on E that may ask something of the server: not while the answer of the
## last one is on the way.
func taps() -> bool:
	if not Input.is_action_just_pressed("interact") or _buy_wait > 0.0:
		return false
	_buy_wait = BUY_WAIT
	return true


## In a message: true on the server, when it came from the owner of this player (L12-A).
func from_owner() -> bool:
	return (
		multiplayer.is_server()
		and multiplayer.get_remote_sender_id() == get_multiplayer_authority()
	)


## Server only: the gun in [param slot] leaves her, for the machine. The PC of the owner does the
## same with [method lose].
func release(slot: int) -> int:
	return _owned.pop_at(slot)


## Owner: the gun in [param slot] went into the machine: the other one comes to the hand, or the
## knife with no other (N197-A).
func lose(slot: int) -> void:
	if slot < 0 or slot >= slots.size():
		return
	var before := _held()
	var next := KnifeRules.HAND if hand == KnifeRules.HAND or slots.size() == 1 else 0
	megaphone.stop()
	slots.remove_at(slot)
	_ammo.remove_at(slot)
	_reserve.remove_at(slot)
	_gun_hand = 0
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
	var free := playing and not _player.coffees.is_drinking()  # N252-A
	# No aim with the knife, nor in a quick strike (G26-Ok).
	aiming = free and not knife and _strike_left <= 0.0 and Input.is_action_pressed("aim")
	_time_since_shot += delta
	_buy_wait -= delta
	_switch_left = maxf(0.0, _switch_left - delta)
	_strike_left = maxf(0.0, _strike_left - delta)
	if knife and _player.health.state == DownRules.State.DOWN:
		_switch_to(_gun_hand)  # down, she only shoots: the last gun comes back (N48-A, N51-A)
	_update_reload(delta)
	# No shot, reload or strike while switching or striking (N30-A, G20-A, G25-A).
	var can_act := free and _switch_left <= 0.0 and _strike_left <= 0.0
	if megaphone.is_on() and megaphone.advance(delta, Input.is_action_pressed("shoot"), can_act):
		_spend_shot()
	if scanner.advance(delta, can_act and not knife and _scans()):
		_ammo[hand] -= 1
		_show_ammo()
	if can_act and _player.health.is_standing() and _strikes(knife):
		_strike(not knife)
	elif can_act and not knife and megaphone.voice != DeployRules.Voice.SCREAM:
		_use_gun()
	_update_prompt(playing)
	_player.hand.report(_held())  # the others see it in her hand (X21-A, L24-B)
	_update_view(delta)


## Owner, with a gun in the hand: R reloads, and the trigger shoots, or reloads an empty gun.
func _use_gun() -> void:
	var weapon := slots[hand]
	var reloading := _reload_left > 0.0
	if Input.is_action_just_pressed("reload"):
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
	var own := CoffeeRules.reload_pace(_player.coffees.levels)  # N237-A
	_reload_left -= delta * own * PowerUpRules.pace(PowerUps.coffee_on(get_tree()))  # N189-A
	if _reload_left <= 0.0:
		var after := WeaponRules.after_reload(_ammo[hand], _reserve[hand], slots[hand])
		_ammo[hand] = after.x
		_reserve[hand] = after.y
		_show_ammo()


func _start_reload() -> void:
	megaphone.stop()
	_reload_left = WeaponRules.reload_time(slots[hand])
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
	_previous = _held()
	hand = slot
	if slot != KnifeRules.HAND:
		_gun_hand = slot
	_reload_left = 0.0
	_switch_left = WeaponRules.SWITCH_TIME
	_show_ammo()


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
	_play_shot(weapon)
	var origin := _camera.global_position
	var forward := -_camera.global_basis.z
	var spread := WeaponRules.spread_degrees(aiming, weapon)
	var directions := PackedVector3Array()
	for pellet in WeaponRules.pellets(weapon):
		directions.append(WeaponRules.spread_direction(forward, spread, _rng.randf(), _rng.randf()))
	var hit_any := false
	var head_any := false
	for direction in directions:
		var hit := _cast(origin, direction)
		if Zombie.hit_by(hit.collider) != null:
			hit_any = true
			head_any = head_any or Zombie.is_head(hit.collider)
	if hit_any:
		show_hit_mark(head_any)
	_show_shot(origin, directions, weapon)
	if multiplayer.is_server():
		_apply_shot(origin, directions, weapon)
	else:
		_report_shot.rpc_id(1, origin, directions, weapon)


## Owner: the sound of a shot of [param weapon]. The shots of the Sprint overlap, up to the
## [member AudioStreamPlayer.max_polyphony] of the player; a new stream only on a new gun, since
## setting it stops what plays.
func _play_shot(weapon: int) -> void:
	var sound := SHOT_SOUNDS[WeaponRules.base(weapon)]
	if _shot_sound.stream != sound:
		_shot_sound.stream = sound
	_shot_sound.volume_db = SHOT_VOLUMES_DB[WeaponRules.base(weapon)]
	_shot_sound.play()


## Owner: the flash of the gun, or the papers that leave the Daily and the Sprint (N79-A,
## X94-A).
func _show_shot(origin: Vector3, directions: PackedVector3Array, weapon: int) -> void:
	var papers := get_tree().get_first_node_in_group(Papers.GROUP) as Papers
	var base := WeaponRules.base(weapon)
	if not PaperRules.throws(base):
		_flash_left = FLASH_TIME
	elif papers != null:
		var mouth := _models[base].get_node("Flash") as Node3D
		papers.throw(base, mouth.global_position, origin, directions)


## Sent by the PC of the player to the server: "I shot from here, this way, with this gun"
## (L10-A). The server checks that it came from the owner of this player (L12-A) and that she
## has the gun (L15-A).
@rpc("any_peer", "call_remote", "reliable")
func _report_shot(origin: Vector3, directions: PackedVector3Array, weapon: int) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() != get_multiplayer_authority():
		return
	if not (weapon in _owned) or not origin.is_finite():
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
func _apply_shot(origin: Vector3, directions: PackedVector3Array, weapon: int) -> void:
	_player.hand.tell_shot(WeaponRules.base(weapon), origin, directions)
	var damage := {}  # Zombie -> the damage of all its pellets
	var head := {}  # Zombie -> true if a pellet hit the head
	var parts := {}  # Zombie -> the parts its pellets got, each one once
	var space := get_world_3d().direct_space_state
	for direction in directions:
		var hit := _cast(origin, direction)
		var end: Vector3 = hit.get("position", origin + direction * WeaponRules.RANGE)
		Prop.shove_line(space, origin, end, PropRules.pellet_push(weapon))
		var zombie := Zombie.hit_by(hit.collider)
		if zombie == null:
			continue
		if not zombie.is_alive():
			continue  # already dead, lying on the floor: no money
		var headshot := Zombie.is_head(hit.collider)
		damage[zombie] = damage.get(zombie, 0) + WeaponRules.damage(headshot, weapon)
		head[zombie] = head.get(zombie, false) or headshot
		var part := zombie.part_hit(hit.collider, origin, origin + direction * WeaponRules.RANGE)
		if not part in parts.get_or_add(zombie, []):
			parts[zombie].append(part)
	for zombie: Zombie in damage:
		zombie.flinch.rpc(parts[zombie], directions[0])
		hit(zombie, damage[zombie], head[zombie])


## Owner: one strike of the knife, with the knife in the hand or quick on V (K15-A). The hit
## shows right away from a local check, and the server decides it from the same press
## (L18-A, G26-Ok).
func _strike(quick: bool) -> void:
	_strike_left = KnifeRules.STRIKE_TIME
	_quick = quick
	_reload_left = 0.0  # V stops a reload (G25-A)
	megaphone.stop()  # and the Deploy (N170-A, N177-A)
	_show_ammo()
	var origin := _player.global_position
	var forward := -_camera.global_basis.z
	_swing_sound.play()
	if _knife_target(origin, forward) != null:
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


## Server only: [param zombie] takes [param amount], or dies with the one-shot kills (G32-Ok),
## and she earns the hit or the kill, doubled while the double money lasts (G10-A, G31-A). A
## kill may leave a power-up (N52-A), and plays the stamp on her PC (X161-A). When
## [param only_kill], a hit that does not kill pays nothing (G40-A). The 404 gives nothing (N221-A).
func hit(zombie: Zombie, amount: int, headshot: bool, only_kill := false) -> void:
	var power_ups := get_tree().get_first_node_in_group(PowerUps.GROUP) as PowerUps
	var overclock := power_ups != null and power_ups.overclock()
	var doubled := power_ups != null and power_ups.doubled()
	var killed := zombie.take_damage(PowerUpRules.damage(amount, zombie.health, overclock))
	var extra := ZombieKinds.is_extra(zombie.kind)
	if (killed or not only_kill) and not extra:
		_player.wallet.earn(PowerUpRules.money(MoneyRules.reward(killed, headshot), doubled))
	if not killed:
		return
	if power_ups != null and not extra:
		power_ups.on_kill(zombie)
	if is_multiplayer_authority():
		_show_kill()
	else:
		_kill_from_server.rpc_id(get_multiplayer_authority())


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


## The first wall, zombie body or zombie head on the line of the shot, or an empty answer. The
## head is an area, so the line looks for areas too (X52-A).
func _cast(origin: Vector3, direction: Vector3) -> Dictionary:
	var target := origin + direction * WeaponRules.RANGE
	var query := PhysicsRayQueryParameters3D.create(origin, target, SHOT_MASK)
	query.collide_with_areas = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		hit.collider = null
	return hit


## Owner: the text by the closest wall gun, box, upgrade or coffee machine or gun on the floor
## within reach, and a tap on E (K6-A, K9-B, K13-Ok). Only standing; a colleague down within reach
## comes first, and E revives her.
func _update_prompt(playing: bool) -> void:
	var nearest: Node3D = null
	if playing and _player.health.is_standing() and _player.revive_target == null:
		var wall := closest(WallWeapon.GROUP, WeaponRules.can_buy)
		var coffee := _player.coffees.looked()
		nearest = _nearest([wall, coffee, _closest_box(), upgrader.closest(), _closest_drop()])
	_prompt.visible = nearest != null
	_player.coffees.update(nearest as CoffeeMachine)
	if nearest is WallWeapon:
		_update_wall(nearest as WallWeapon)
	elif nearest is MysteryBox:
		_update_box(nearest as MysteryBox)
	elif nearest is UpgradeMachine:
		upgrader.update(nearest as UpgradeMachine, _gun_hand)
	elif nearest is DroppedWeapon:
		_update_drop(nearest as DroppedWeapon)


## The closest place of [param group] that she reaches, or null. [param reaches] takes the position
## of the place, hers and the [param slack], which only the server passes.
func closest(group: StringName, reaches: Callable, slack := 0.0) -> Node3D:
	var places: Array[Node] = []
	for place: Node3D in get_tree().get_nodes_in_group(group):
		if place.is_queued_for_deletion():
			continue
		if reaches.call(place.global_position, _player.global_position, slack):
			places.append(place)
	return _nearest(places)


## The closest of [param places] to the player, leaving out the nulls.
func _nearest(places: Array) -> Node3D:
	var best: Node3D = null
	var best_distance := INF
	for place: Node3D in places:
		if place == null:
			continue
		var distance := place.global_position.distance_to(_player.global_position)
		if distance < best_distance:
			best = place
			best_distance = distance
	return best


## Owner: the text by [param wall] and a tap on E to buy the gun or its ammo (K6-A, H13-A).
func _update_wall(wall: WallWeapon) -> void:
	var weapon: int = wall.weapon
	var slot := WeaponRules.find(slots, weapon)
	var mine := slots[slot] if slot >= 0 else weapon  # hers may be upgraded
	var full := slot >= 0 and WeaponRules.ammo_full(_ammo[slot], _reserve[slot], mine)
	var affordable := _player.wallet.money >= WeaponRules.price(weapon, slots)
	var key := Options.key_name("interact")
	_prompt.show_prompt(WeaponRules.buy_prompt(key, mine, slot >= 0, full))
	_prompt.modulate = Color.WHITE if affordable or full else POOR_COLOR
	if affordable and not full and taps():
		_player.wallet.ring_up()
		var slot_out := _gun_hand  # with the knife in the hand, the last gun held (N47-A)
		var left := ammo_in(slot_out)
		if multiplayer.is_server():
			_buy(weapon, slot_out, left.x, left.y)
		else:
			_request_buy.rpc_id(1, weapon, slot_out, left.x, left.y)


## Owner: the text by [param box], and a tap on E: to pay for a draw when it is free, or to
## take the gun waiting over it, which anybody may take (K9-B, K11-B, H18-Ok, H19-Ok).
func _update_box(box: MysteryBox) -> void:
	var slot := WeaponRules.find(slots, box.prize)
	var prize := slots[slot] if slot >= 0 else box.prize  # hers may be upgraded
	var full := slot >= 0 and WeaponRules.ammo_full(_ammo[slot], _reserve[slot], prize)
	var mine := box.buyer == multiplayer.get_unique_id()
	var key := Options.key_name("interact")
	_prompt.show_prompt(BoxRules.prompt(key, box.state, prize, mine, slot >= 0, full))
	var affordable := _player.wallet.money >= BoxRules.PRICE
	var idle := box.state == BoxRules.State.IDLE
	_prompt.modulate = Color.WHITE if affordable or not idle else POOR_COLOR
	if idle and affordable and taps():
		_player.wallet.ring_up()
		if multiplayer.is_server():
			_buy_box()
		else:
			_request_box_buy.rpc_id(1)
	elif box.state == BoxRules.State.READY and not full and taps():
		var slot_out := _gun_hand  # with the knife in the hand, the last gun held (N47-A, N49-A)
		var left := ammo_in(slot_out)
		if multiplayer.is_server():
			_take_box(slot_out, left.x, left.y)
		else:
			_request_box_take.rpc_id(1, slot_out, left.x, left.y)


## The closest mystery box within reach. The server passes its [param slack].
func _closest_box(slack := 0.0) -> MysteryBox:
	return closest(MysteryBox.GROUP, BoxRules.can_use, slack) as MysteryBox


## Sent by the PC of the player to the server: "I want to pay for a draw of this box" (L15-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_box_buy() -> void:
	if from_owner():
		_buy_box()


## Server only: if she stands by a free box with the money, takes the price and draws the gun
## (N37-A, N38-B, L16-Ok).
func _buy_box() -> void:
	var box := _closest_box(BUY_SLACK)
	if box == null or box.state != BoxRules.State.IDLE or not _player.health.is_standing():
		return
	if _player.wallet.spend(BoxRules.PRICE):
		box.start(get_multiplayer_authority(), BoxRules.pick(_rng.randf()))


## Sent by the PC of the player to the server: "I want to take the gun over this box; the gun
## in my hand is in this slot, with this ammo" (L15-A, N43-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_box_take(slot: int, hand_ammo: int, hand_reserve: int) -> void:
	if from_owner():
		_take_box(slot, hand_ammo, hand_reserve)


## Server only: if she stands by a box with a gun waiting, the box is free again and she gets
## the gun, or its ammo when she has it (K11-B, N38-B, N39).
func _take_box(slot: int, hand_ammo: int, hand_reserve: int) -> void:
	var box := _closest_box(BUY_SLACK)
	if box == null or box.state != BoxRules.State.READY or not _player.health.is_standing():
		return
	var prize := box.prize
	box.clear()
	give_full(prize, slot, hand_ammo, hand_reserve)


## Owner: the text by [param drop], and a tap on E to pick it up, unless she has that gun
## (N41-A, N45-A, H20-Ok).
func _update_drop(drop: DroppedWeapon) -> void:
	var slot := WeaponRules.find(slots, drop.weapon)
	var shown := slots[slot] if slot >= 0 else drop.weapon  # "Você já tem..." says hers
	var key := Options.key_name("interact")
	_prompt.show_prompt(DropRules.prompt(key, shown, slot >= 0, drop.ammo, drop.reserve))
	_prompt.modulate = Color.WHITE
	if slot < 0 and taps():
		var slot_out := _gun_hand  # with the knife in the hand, the last gun held (N47-A, N49-A)
		var left := ammo_in(slot_out)
		if multiplayer.is_server():
			_pick(drop.name, slot_out, left.x, left.y)
		else:
			_request_pick.rpc_id(1, drop.name, slot_out, left.x, left.y)


## The closest gun on the floor within reach.
func _closest_drop() -> DroppedWeapon:
	return closest(DroppedWeapon.GROUP, DropRules.can_pick) as DroppedWeapon


## Sent by the PC of the player to the server: "I want to pick up this gun on the floor; the
## gun in my hand is in this slot, with this ammo" (L17-Ok, N43-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_pick(drop_name: String, slot: int, hand_ammo: int, hand_reserve: int) -> void:
	if from_owner():
		_pick(drop_name, slot, hand_ammo, hand_reserve)


## Server only: if she stands by the gun on the floor named [param drop_name], still there, and
## has no such gun, it leaves the floor for every PC and goes to her with its ammo (N41-A,
## N43-A, N45-A). With both slots full, the gun in her hand falls in its place (N46-A).
func _pick(drop_name: String, slot: int, hand_ammo: int, hand_reserve: int) -> void:
	var drops := _drops()
	if drops == null or not _player.health.is_standing():
		return
	var drop := drops.get_node_or_null(NodePath(drop_name)) as DroppedWeapon
	if drop == null or drop.is_queued_for_deletion() or version_of(drop.weapon) >= 0:
		return
	if not DropRules.can_pick(drop.global_position, _player.global_position, BUY_SLACK):
		return
	drop.queue_free()
	_give(drop.weapon, slot, Vector2i(drop.ammo, drop.reserve), hand_ammo, hand_reserve)


## Sent by the PC of the player to the server: "I want to buy this gun, or its ammo; the gun in
## my hand is in this slot, with this ammo" (L15-A, N43-A).
@rpc("any_peer", "call_remote", "reliable")
func _request_buy(weapon: int, slot: int, hand_ammo: int, hand_reserve: int) -> void:
	if from_owner():
		_buy(weapon, slot, hand_ammo, hand_reserve)


## Server only: sells [param weapon], or its ammo when she has it, if she stands by its wall
## with the money (G14-A, K6-A).
func _buy(weapon: int, slot: int, hand_ammo: int, hand_reserve: int) -> void:
	var wall := _wall_of(weapon)
	if wall == null or not _player.health.is_standing():
		return
	if not WeaponRules.can_buy(wall.global_position, _player.global_position, BUY_SLACK):
		return
	if _player.wallet.spend(WeaponRules.price(weapon, _owned)):
		give_full(weapon, slot, hand_ammo, hand_reserve)


## Server only: [param weapon] with a full magazine and reserve, from the wall, the box or the
## upgrade machine.
func give_full(weapon: int, slot: int, hand_ammo: int, hand_reserve: int) -> void:
	var full := Vector2i(WeaponRules.magazine(weapon), WeaponRules.max_reserve(weapon))
	_give(weapon, slot, full, hand_ammo, hand_reserve)


## Server only: gives [param weapon] with [param ammo] (magazine, reserve), or fills its ammo
## when she has it (G14-A, N38-B). With both slots full, the new gun takes the place of the one
## in [param slot], the hand (G9-A), or the last gun held with the knife in the hand (N47-A),
## which falls to the floor with the ammo her PC said it had (N39, N43-A, N44-A). The PC of the
## owner then takes the gun or the ammo. An upgraded gun takes the place of the same one not
## upgraded, bought while it was in the machine.
func _give(weapon: int, slot: int, ammo: Vector2i, hand_ammo: int, hand_reserve: int) -> void:
	var mine := version_of(weapon)
	if mine >= weapon:
		if is_multiplayer_authority():
			_fill(weapon)
		else:
			_fill_from_server.rpc_id(get_multiplayer_authority(), weapon)
		return
	slot = clampi(slot, 0, maxi(0, _owned.size() - 1))
	if _owned.size() >= WeaponRules.MAX_WEAPONS and mine < 0:
		var dropped := _owned[slot]
		var left := DropRules.clean_ammo(dropped, hand_ammo, hand_reserve)
		var drops := _drops()
		if drops != null:
			drops.drop(dropped, left.x, left.y, _player)
	_owned = WeaponRules.after_buying(_owned, slot, weapon)
	var new_slot := _owned.find(weapon)
	if is_multiplayer_authority():
		_take(weapon, new_slot, ammo.x, ammo.y)
	else:
		_take_from_server.rpc_id(get_multiplayer_authority(), weapon, new_slot, ammo.x, ammo.y)


func _drops() -> Drops:
	return get_tree().get_first_node_in_group(Drops.GROUP) as Drops


func _wall_of(weapon: int) -> WallWeapon:
	var walls := get_tree().get_nodes_in_group(WallWeapon.GROUP)
	return _nearest(walls.filter(func(wall: WallWeapon) -> bool: return wall.weapon == weapon))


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
	_reserve[slot] = WeaponRules.max_reserve(slots[slot])
	if slot == hand:
		_reload_left = 0.0
	_show_ammo()


func _keep_only_the_pistol() -> void:
	megaphone.stop()
	slots = [WeaponRules.Weapon.PISTOL]
	_ammo = [WeaponRules.MAGAZINE]
	_reserve = [WeaponRules.INFINITE]
	hand = 0
	_gun_hand = 0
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
func _held() -> int:
	return KnifeRules.HELD if hand == KnifeRules.HAND else slots[hand]


## The 3D gun slides to the center while aiming, kicks up on a shot and goes down and back
## while reloading or switching; the flash and the hit mark show for a moment (X10-A, N30-A).
## The knife stabs forward and back; on V, the gun goes down while it comes up and stabs
## (X25-Ok).
func _update_view(delta: float) -> void:
	_aim_amount = move_toward(_aim_amount, 1.0 if aiming else 0.0, delta / WeaponRules.AIM_TIME)
	_recoil = move_toward(_recoil, 0.0, delta / RECOIL_TIME)
	_flash_left -= delta
	_mark_left -= delta
	_since_kill += delta
	var drop := 0.0
	var shown := _held()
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
	drop = maxf(drop, RELOAD_DROP * _player.coffees.lift())  # the cup is in front of her
	_model.position = HIP_POSITION.lerp(AIM_POSITION, _aim_amount) + Vector3.DOWN * drop
	_model.rotation.x = deg_to_rad(RECOIL_DEG) * _recoil
	for weapon in _models.size():
		var in_hand := weapon == WeaponRules.base(shown)
		_models[weapon].visible = in_hand
		_models[weapon].get_node("Flash").visible = in_hand and _flash_left > 0.0
		if in_hand:
			UpgradeGlow.show_on(_models[weapon], WeaponRules.is_upgraded(shown))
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
