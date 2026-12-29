class_name Zombie
extends CharacterBody3D
## A zombie: chases its target along the navigation map of the server (Z4-A).
## Only the server moves it (L10-A); the Synchronizer node sends its position and rotation
## to the others every frame, without smoothing (L11-A). The horde picks the target.
## It collides with the walls and the players (Z11-A), and goes through the other zombies, only
## opening to the side (N314); it neither jumps nor climbs. It is on physics layer 3 (zombies), the
## one the shots see (N8-A).
## Within reach of its target, it hits it (Z16-A, Z17-A).
## It appears outside, in the yard of an entry, and first walks in through it in a straight
## line, with no target (Z30-A); once inside, the horde gives it the nearest player. While
## the entry has boards, it stops in front of it and tears them off, one at a time, at its own
## pace (Z30-A, Z31-A); it never hits from outside. Under the open sky it comes out of the ground
## instead, and neither walks nor hits until it is out (N208-A).
## [ZombieBody] builds how it looks. Every PC picks the clip from what reaches it (L21-Ok): the
## walk or the stand by the speed it sees, and the attack when [member attacks] changes. When
## [member dead] turns true, it goes limp and falls: see [Ragdoll]. A shot sees the body up to
## the neck (X56-A) and, apart, a ball on the head that follows the animation (X52-A, X53-A).
## Every PC plays its sounds, in 3D (X140-A, L25-A): a moan now and then while alive, at most
## [constant SoundRules.MAX_MOANS] at once on the PC (N102-A, N103-A); a growl when
## [member attacks] changes (X152-A); and a last moan when [member dead] turns true (X153-A).
## A hit swings the part it got, on every PC, when the server tells it (N111-A): see [Flinch].
## Its [member kind] says its body, how fast it goes, how hard it hits, how fast it tears the
## boards, how much a hit swings it and how its voice sounds (PES-41). One of them bursts
## instead of hitting: see [Burster]; another one only exists in the fog: see [Stalker]; and one
## leaps over the players: see [Leaper]. The dogs come in a pack: see [Horde].
## During the photo it is a statue on every PC: it neither walks, turns, hits nor tears boards,
## and its clip and its fuse stop; then all of it goes on from there (PES-61, N184-A, N187-A).
## Inside the bus, it rides it like the players (N218-A): the others get its place inside the bus,
## and with the bus moving, where there is no navigation map, it goes straight to its target. Some
## climb in on the way, hanging from a window first (N214-A): see [BoardingRules] and [ClimbPose].

## Every zombie, on every PC: the moans count how many are moaning (N103-A).
const GROUP := &"zombies"
const MOANS: Array[AudioStream] = [
	preload("res://assets/sounds/zombie_moan_1.ogg"),
	preload("res://assets/sounds/zombie_moan_2.ogg"),
]
const GROWLS: Array[AudioStream] = [
	preload("res://assets/sounds/zombie_growl_1.ogg"),
	preload("res://assets/sounds/zombie_growl_2.ogg"),
	preload("res://assets/sounds/zombie_growl_3.ogg"),
]
## The dog barks in the place of the moans and the growls (X300-A, X301).
const BARKS: Array[AudioStream] = [
	preload("res://assets/sounds/hound_bark_1.ogg"),
	preload("res://assets/sounds/hound_bark_2.ogg"),
]
const BARK_PITCH := 0.08  # each dog is up to this much higher or lower than another
const DEATH_SOUND := preload("res://assets/sounds/zombie_death.ogg")
const SOUND_UNIT_SIZE := 5.0  # m: full volume up to here, then softer up to ZOMBIE_RANGE

const CLIP_NAMES := {
	ZombieRules.Clip.IDLE: "Zombie_idle",
	ZombieRules.Clip.WALK: "Zombie_walking",
	ZombieRules.Clip.ATTACK: "Zombie_attack",
	ZombieRules.Clip.RUN: "Running",
}
const WALK_START := 0.23  # s: the walk repeats only this slice, whose end matches its start (X49)
const WALK_END := 1.80
const BLEND := 0.25  # s of the mix from one clip into the next (X50-A, N109-A)
const SHOVE_TIME := 0.3  # s: the last shot shoves the limp body, even arriving before the death
const FALL_SPEED := 1.5  # m/s away from the bus, killed while hanging from it

## Which zombie it is, on every PC: it comes in the package that creates it, and never changes.
var kind := ZombieKinds.Kind.COMMON
## The player this zombie chases, or null. Set by the horde (Z10-A), on the server only.
var target: Node3D = null
## Server only (G3-B). The horde sets it by the wave (Z26-A); the others never need it.
var health := WeaponRules.ZOMBIE_HEALTH
## Server only: the health it was born with, for the damage that takes a share of it.
var full_health := WeaponRules.ZOMBIE_HEALTH
## Server only: how fast it goes, in m/s. The horde sets it by the wave (N226-A).
var speed := ZombieRules.SPEED
## Server only: what a hit takes. The horde sets it by the wave (N262-A).
var damage := 0
## How many hits it gave and boards it tore off (N58-A). The server counts them, the
## Synchronizer node sends each change, and every PC plays the attack when it changes.
var attacks := 0:
	set = _set_attacks
## True from the hit that killed it: it falls and lies, with no collision, and the server
## removes it after [constant ZombieRules.DEATH_TIME] (N57-B). Sent like [member attacks].
var dead := false:
	set = _set_dead
## The bar of the Deadline over it, and its blast (H44-A).
var overload := Overload.new()
## Server only: the entry it comes in through, while it is still outside (Z30-A); null once
## inside. Set by the horde.
var entry: Barricade = null
## s until it is out of the ground, on every PC; 0 for the ones that come in through an entry
## (N208-A). Set by the horde before it appears.
var rise_left := 0.0
## The door of the bus it climbs in by, as an index of [constant BoardingRules.DOORS], or -1. Set
## by the horde before it appears.
var board_door := -1
## True while it is in the bus, or climbing into it. The server decides it.
var riding := false
## Where it is: on the map or, riding, inside the bus. The server sends it; the others show it.
var place: Vector3:
	get:
		return ground().affine_inverse() * global_position
	set(value):
		_shown_place = value
## Where it looks, in radians, measured like [member place]. The last of the three to arrive.
var turn: float:
	get:
		return rotation.y - ground().basis.get_euler().y
	set(value):
		_shown_turn = value
		_show_place()

var _bus: Bus = null  # the one of the map, or null
var _shown_place := Vector3.ZERO  # the others: the last place and turn that arrived
var _shown_turn := 0.0
var _board_left := 0.0  # server only: s until it is inside the bus
var _fell_off := false  # server only: it died still climbing in
var _at_opening := false  # server only: reached the front of its entry, outside
var _tear_wait := BarricadeRules.TEAR_TIME  # server only: s until it tears off the next board
var _was_in_reach := false  # server only
var _attack_wait := 0.0  # server only: s until the next hit
var _slowed_at := -INF  # server only: the last physics frame in which something slowed it down
var _lured_at := -INF  # server only: the last physics frame in which a sound called it
var _lure := Vector3.ZERO  # server only: where that sound is
var _dead_left := 0.0  # server only: s until a dead zombie is removed
var _attack_left := 0.0  # s of the attack still to show
var _last_place := Vector3.ZERO  # on the map or, riding, inside the bus
var _was_riding := false
var _speed := 0.0  # m/s seen by this PC, averaged (L21-Ok)
var _shown := -1  # the ZombieRules.Clip on the screen; -1 plays the next one from its start
var _head_bone := -1
var _head_top_bone := -1
var _barrier_wait := HealthRules.FIRST_ATTACK_DELAY  # server only: s until it hits the barrier
var _moan_wait := 0.0  # s until it tries to moan again (N102-A)
var _flinch := Flinch.new()
var _ragdoll := Ragdoll.new()
var _limp_on_board := false  # dead inside the bus, which takes the body along
var _eyes := ZombieEyes.new()
var _last_parts := []  # the last shot it got: the parts, the way it was going and when, in ms
var _last_direction := Vector3.ZERO
var _last_shot := -INF
var _clips: AnimationPlayer
var _skeleton: Skeleton3D
var _arms: ArmArea = null  # only for the kinds that need it (N157-A)
var _burster: Burster = null  # only for the kind that bursts (N148-A)
var _stalker: Stalker = null  # server only: of the kind of the fog (N220-A)
var _leaper: Leaper = null  # only for the werewolf (N339-A)

@onready var _agent: NavigationAgent3D = $NavigationAgent3D
@onready var _head: Area3D = $Head
@onready var _moan: AudioStreamPlayer3D = $Moan
@onready var _voice: AudioStreamPlayer3D = $Voice  # the growl and the last moan


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	set_physics_process(multiplayer.is_server())
	for sound in [_moan, _voice]:
		sound.max_distance = SoundRules.ZOMBIE_RANGE
		sound.unit_size = SOUND_UNIT_SIZE
		sound.pitch_scale = ZombieKinds.pitch(kind)  # X188-A
	if ZombieKinds.hunts_in_pack(kind):
		_moan.pitch_scale *= randf_range(1.0 - BARK_PITCH, 1.0 + BARK_PITCH)
	_moan_wait = SoundRules.moan_wait(randf())  # not all of a wave at the same time
	var body: CapsuleShape3D = ZombieBody.body_shape(kind)
	$Shape.shape = body
	$Shape.position.y = body.height / 2.0
	$Head/Shape.shape = ZombieBody.head_shape(kind)
	var model := ZombieBody.build(kind)
	add_child(model)
	_clips = model.get_node("AnimationPlayer") as AnimationPlayer
	_skeleton = model.get_node("Armature/Skeleton3D") as Skeleton3D
	for clip in [ZombieRules.Clip.WALK, ZombieRules.Clip.IDLE, ZombieRules.Clip.RUN]:
		_clips.get_animation(CLIP_NAMES[clip]).loop_mode = Animation.LOOP_LINEAR
	_walk_in_place()
	_head_bone = _skeleton.find_bone("Head")
	_head_top_bone = ZombieBody.head_top(_skeleton)
	_flinch.strength = ZombieKinds.flinch(kind)
	_skeleton.add_child(_flinch)
	if ZombieBody.has_arm_area(kind):
		_arms = ArmArea.new()
		add_child(_arms)
		var data: Dictionary = ZombieBody.MODELS[kind]
		_arms.build(_skeleton, data.arm_area, data.get("limbs", ArmArea.LIMBS))
	if ZombieKinds.bursts(kind):
		_burster = Burster.new()
		_burster.name = "Burster"  # the same on every PC, for its messages
		add_child(_burster)
		_burster.build(self, _skeleton)
	if ZombieKinds.is_extra(kind) and multiplayer.is_server():
		_stalker = Stalker.new(self, get_tree().get_first_node_in_group(Fog.GROUP) as Fog)
	if ZombieKinds.leaps(kind):
		_leaper = Leaper.new()
		_leaper.name = "Leaper"  # the same on every PC, for its messages
		add_child(_leaper)
		_leaper.build(self)
	_eyes.build(kind, _skeleton)  # after the belly, which paints the whole body
	overload.name = "Overload"  # the same on every PC, for its message
	overload.build(self, _head)
	add_child(overload)
	# The bones only have the swing of a hit during this signal, after the clip and the swing.
	_skeleton.skeleton_updated.connect(_follow_bones)
	_bus = get_tree().get_first_node_in_group(Bus.GROUP) as Bus
	if entry != null:  # server only: it appears already facing its way in
		rotation.y = ZombieRules.facing(entry.inside_position() - global_position)
	if board_door >= 0 and _bus != null:
		var pose := ClimbPose.new()
		pose.build(self, _bus)
		_skeleton.add_child(pose)
		_hold_on()
	_skeleton.add_child(_ragdoll)  # the last one: over the clip and the other poses
	_last_place = place
	_was_riding = riding
	if rise_left > 0.0:
		_sink()
		if _leaper == null:  # that one howls
			growl()
	if dead:
		_lie_down()


func _process(delta: float) -> void:
	# Inside the bus, what counts is how it moves over its floor.
	var now := place
	if riding != _was_riding:
		_was_riding = riding
		_last_place = now  # measured from somewhere else: not a real move
	var moved := now - _last_place
	moved.y = 0.0
	_last_place = now
	var still := is_still()
	if still:
		_clips.speed_scale = 0.0
		return
	if rise_left > 0.0:
		rise_left -= delta  # a dead one too, to fall on the ground
		_sink()
	_speed = ZombieRules.average_speed(_speed, moved.length() / maxf(delta, 0.001), delta)
	_attack_left = maxf(0.0, _attack_left - delta)
	var clip := ZombieRules.clip(dead, _attack_left, _speed, ZombieKinds.run_from(kind))
	if _leaper != null and _leaper.clip() != -1:
		clip = _leaper.clip() as ZombieRules.Clip
	if clip != _shown:
		_play(clip)
	_clips.speed_scale = _leg_speed(clip)
	if not dead and not ZombieKinds.is_extra(kind):  # the 404 comes with no sound (N220-A)
		_moan_now_and_then(delta)


## Server only. With no health left, the zombie falls on every PC, and the server removes it
## after [constant ZombieRules.DEATH_TIME] (N57-B; was at once, Z15-A). The horde brings the
## next one of the wave, if there is one (Z25-A).
## With [param bursts] false, the kind that bursts when it dies just falls (N160-A).
## Returns true when this hit killed it, for the money of the shot (G10-A).
func take_damage(amount: int, bursts := true) -> bool:
	if not is_alive():
		return false  # already dead, lying on the floor
	health -= amount
	if health <= 0:
		if _burster != null and not bursts:
			_burster.defuse()
		dead = true
		_dead_left = ZombieRules.DEATH_TIME
		if _board_left > 0.0:
			_fall_off()
		return true
	return false


## Server only, at every physics frame in which it is in the gas (N267-A, N268-A): it walks and hits
## slower. Out of there, it is back to normal at once (N270-A).
func slow_down() -> void:
	_slowed_at = Engine.get_physics_frames()


## Server only, at every physics frame in which the sound at [param point] calls it (N271-A): it
## leaves the players and goes there. Without the calls, the horde soon gives it a target again
## (N274-A).
func lure(point: Vector3) -> void:
	_lured_at = Engine.get_physics_frames()
	_lure = point


## Server only: true while nobody walks to where it is, or where it died: in the yard of its entry,
## or hanging on to the bus. A power-up left there would be lost (W17-A).
func is_outside() -> bool:
	return entry != null or is_climbing() or _fell_off


## Server only: where what it leaves when it dies falls: on the floor under it or, still in the
## yard, inside its entry, where the players get to it.
func prize_place() -> Vector3:
	if entry != null:
		return entry.inside_position()
	return _leaper.floor_place() if _leaper != null else global_position


## Server only, once per physics frame: turns to [param point], little by little.
func look_to(point: Vector3) -> void:
	var way := point - global_position
	_face(Vector3(way.x, 0.0, way.z))


## Server only: true from the moment it grabs the bus until it stands inside.
func is_climbing() -> bool:
	return _board_left > 0.0


## What it stands on: the bus while it rides it, or the map, which never moves.
func ground() -> Transform3D:
	return _bus.global_transform if riding and _bus else Transform3D.IDENTITY


## Called on every PC by the bus, after it moved by [param step]. The server takes it along,
## turning with it; the others keep it in the place inside the bus that arrived last.
func ride_along(step: Transform3D) -> void:
	if not riding:
		return
	if _limp_on_board:
		_limp_on_board = BusRules.is_inside(_bus.to_local(_ragdoll.middle()))
		if _limp_on_board:
			_ragdoll.carry(step)
		else:  # it fell out by a door, and stays on the road
			_ragdoll.fling(_bus.velocity_at(_ragdoll.middle()))
	if not multiplayer.is_server():
		_show_place()
		return
	global_position = step * global_position
	rotation.y = wrapf(rotation.y + step.basis.get_euler().y, -PI, PI)


## Server only: false once its health is over, while it lies on the floor. A dead zombie
## does not count as alive for the wave (N57-B).
func is_alive() -> bool:
	return health > 0


## On every PC: true while the photo holds it. A dead one falls all the same (N185-A).
func is_still() -> bool:
	return not dead and PowerUps.photo_on(get_tree())


## Server only: the [enum FlinchRules.Part] that the line of a shot got, when it hit
## [param collider], the body or the ball of the head of this zombie.
func part_hit(collider: Object, from: Vector3, to: Vector3) -> int:
	return FlinchRules.Part.HEAD if is_head(collider) else _flinch.part_at(from, to)


## From the server to every PC, once per shot: the [param parts] it got, each one a
## [enum FlinchRules.Part], swing the way of the shot (N111-A, N130-A). Whoever shot waits for
## it too (L26-A).
@rpc("authority", "call_local", "reliable")
func flinch(parts: Array, direction: Vector3) -> void:
	if _ragdoll.is_limp():
		_shove(parts, direction)
		return
	_last_parts = parts
	_last_direction = direction
	_last_shot = Time.get_ticks_msec()
	for part: int in parts:
		_flinch.hit(part, direction)


## The sound of an attack, on this PC. The bites come faster than a bark ends: the dog finishes the
## one it is in.
func growl() -> void:
	if not ZombieKinds.hunts_in_pack(kind):
		_say(GROWLS.pick_random())
	elif not _moan.playing:
		_moan_among(BARKS)


## It burst, on this PC: nothing of the body is left, and its voice stops. The sticky notes on
## it go away too.
func vanish() -> void:
	set_process(false)
	_clips.pause()
	$Model.hide()
	$FloorStain.queue_free()
	_moan.stop()
	_voice.stop()


## The bones of its body, for the sticky notes to go along with them (N78-A).
func skeleton() -> Skeleton3D:
	return _skeleton


## The zombie a line of a shot hit, through its body, its arms or the ball of its head, or null.
static func hit_by(collider: Object) -> Zombie:
	if collider is Zombie:
		return collider
	if collider is Area3D and (collider as Node).get_parent() is Zombie:
		return (collider as Node).get_parent()
	return null


## True when a line of a shot hit the ball of the head of a zombie (X52-A).
static func is_head(collider: Object) -> bool:
	return collider is Area3D and not collider is ArmArea and hit_by(collider) != null


func _physics_process(delta: float) -> void:
	if dead:
		if _burster != null:
			_burster.burst()  # here, and not in take_damage: the shot that killed it ends first
		_dead_left -= delta
		if _dead_left <= 0.0:
			queue_free()
		return
	if is_still() or rise_left > 0.0:
		return
	if _board_left > 0.0:
		_climb_in(delta)
		return
	var walk := Vector3.ZERO
	# The trap may work before or after it in the same frame.
	var now := Engine.get_physics_frames()
	var lured := now - _lured_at <= 1
	if lured:
		target = _player_too_close()
	if _leaper != null and _leaper.work(delta):
		_was_in_reach = false
		return
	if _burster != null and _burster.is_lit():
		if _burster.burn(delta):
			take_damage(health)  # nobody earns for it
	elif entry != null:
		walk = _come_in(delta)
	elif _stalker != null:
		walk = _walk_towards(_stalker.goal(delta))
	elif is_instance_valid(target):
		walk = _walk_towards(target.global_position)
	elif lured:
		walk = _walk_to_sound()
	var barrier := _barrier_ahead(walk)
	if barrier != null:
		walk = Vector3.ZERO
	if not _at_opening or entry == null:  # in the opening there is no room to the side
		walk += _spread()
	var pace := TrapRules.GAS_PACE if now - _slowed_at <= 1 else 1.0
	velocity.x = walk.x * pace
	velocity.z = walk.z * pace
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= Movement.GRAVITY * delta
	move_and_slide()
	riding = _bus != null and BusRules.is_inside(_bus.to_local(global_position))
	if barrier != null:
		_was_in_reach = false
		_hit_barrier(barrier, delta * pace)
	else:
		_barrier_wait = HealthRules.FIRST_ATTACK_DELAY
		_attack(delta * pace)


func _show_place() -> void:
	var under := ground()
	global_position = under * _shown_place
	rotation.y = under.basis.get_euler().y + _shown_turn


## On every PC, when it appears: under a window of the bus, facing in, with a bang on the side and
## a growl (N214-A, X233-A).
func _hold_on() -> void:
	riding = true
	_board_left = BoardingRules.TIME
	_shown_place = BoardingRules.place(board_door, _board_left)
	_shown_turn = ZombieRules.facing(Vector3.LEFT)  # the doors are on the right of the bus
	_show_place()
	_bus.bang(board_door)
	growl()


## Server only: up to the window, a while hanging from it, then in through the door. With somebody
## in the way, it waits at the door, and hits from there.
func _climb_in(delta: float) -> void:
	var left := maxf(0.0, _board_left - delta)
	if BoardingRules.is_at_door(left):
		if BoardingRules.is_taken(board_door, _bus.bodies_inside(self)):
			left = _board_left
		_attack(delta)
	_board_left = left
	global_position = _bus.to_global(BoardingRules.place(board_door, left))


## Server only: it died still outside, and stays on the road.
func _fall_off() -> void:
	_board_left = 0.0
	_fell_off = true
	riding = false
	global_position.y = _bus.global_position.y


## Server only. Hits only its target: the first hit comes
## [constant HealthRules.FIRST_ATTACK_DELAY] after it gets within reach, then one every
## [method ZombieKinds.attack_interval] while it stays there (Z16-A, Z17-A). The kind that
## bursts lights its fuse instead (N148-A).
func _attack(delta: float) -> void:
	var target_health: Health = null
	if is_instance_valid(target):
		target_health = target.get_node_or_null("Health") as Health
	# A player who is down is left alone (Z18-A); the horde picks another target soon.
	var in_reach := (
		target_health != null
		and target_health.is_standing()
		and HealthRules.can_reach(global_position, target.global_position)
		and Barrier.between(get_tree(), global_position, target.global_position) == null
	)
	if not in_reach or (_stalker != null and not _stalker.is_charging()):
		_was_in_reach = false
		return
	if _burster != null:
		_burster.light()
		return
	if not _was_in_reach:
		_was_in_reach = true
		_attack_wait = HealthRules.FIRST_ATTACK_DELAY
	_attack_wait -= delta
	if _attack_wait > 0.0:
		return
	_attack_wait += ZombieKinds.attack_interval(kind)
	target_health.take_damage(damage)
	attacks += 1
	if _stalker != null:
		_stalker.withdraw()


## Server only: the barrier within reach in the way it goes now, or null. It only goes through one
## when the way around is too long: see [Barrier] (N322-A).
func _barrier_ahead(walk: Vector3) -> Barrier:
	if walk.is_zero_approx() or riding:
		return null
	var ahead := global_position + walk.normalized() * BarrierRules.REACH
	return Barrier.between(get_tree(), global_position, ahead)


## Server only: hits [param barrier] as it would hit a player, with the same damage; the kind that
## bursts lights its fuse (N323-A).
func _hit_barrier(barrier: Barrier, delta: float) -> void:
	if _burster != null:
		_burster.light()
		return
	_barrier_wait -= delta
	if _barrier_wait > 0.0:
		return
	_barrier_wait += ZombieKinds.attack_interval(kind)
	barrier.take_damage(damage)
	attacks += 1


## The first sync of a new zombie may send the same value: that is not a hit.
func _set_attacks(value: int) -> void:
	if value == attacks:
		return
	attacks = value
	_attack_left = ZombieRules.ATTACK_TIME
	_shown = -1  # a hit while the last attack still shows plays it from the start
	if is_node_ready():
		growl()


func _set_dead(value: bool) -> void:
	if value == dead:
		return
	dead = value
	if dead and is_node_ready():
		_lie_down()
		_moan.stop()
		# Not the one that burst, nor the dog: the last moan is of a person.
		if $Model.visible and not ZombieKinds.hunts_in_pack(kind):
			_say(DEATH_SOUND, SoundRules.DEATH_DB)


## A moan every [method SoundRules.moan_wait] seconds, if not too many are moaning (N103-A).
func _moan_now_and_then(delta: float) -> void:
	_moan_wait -= delta
	if _moan_wait > 0.0:
		return
	_moan_wait = SoundRules.moan_wait(randf())
	_moan_among(BARKS if ZombieKinds.hunts_in_pack(kind) else MOANS)


## One of [param sounds], if not too many are moaning or barking (N103-A).
func _moan_among(sounds: Array[AudioStream]) -> void:
	var moaning := 0
	for zombie: Zombie in get_tree().get_nodes_in_group(GROUP):
		if zombie._moan.playing:
			moaning += 1
	if SoundRules.can_moan(moaning):
		_moan.stream = sounds.pick_random()
		_moan.play()


## The growl and the last moan: one cuts the other, as a voice does. The last moan is softer,
## for the kill sound to stand out (X172-A).
func _say(stream: AudioStream, volume_db := 0.0) -> void:
	_voice.stream = stream
	_voice.volume_db = volume_db
	_voice.play()


## Dead: nothing collides with it and no shot sees it, on every PC (N57-B). Its eyes go out and the
## body goes limp, with its own speed and the shove of the last shot.
func _lie_down() -> void:
	_eyes.hide()
	_go_limp()
	$Shape.set_deferred("disabled", true)
	$Head/Shape.set_deferred("disabled", true)
	if _arms != null:
		_arms.turn_off()


## On every PC. The one that was still hanging from the bus falls on the road, with its speed; the
## one inside falls on the floor of the bus, which takes it along.
func _go_limp() -> void:
	if Network.dedicated or not is_inside_tree():
		return
	var velocity_now := -global_basis.z * _speed
	_limp_on_board = riding and _bus != null
	if _limp_on_board and BoardingRules.hold(place) > 0.5:
		_limp_on_board = false
		velocity_now = _bus.velocity_at(global_position) + _bus.global_basis.x * FALL_SPEED
	var ground_height := global_position.y if rise_left > 0.0 else -INF
	_ragdoll.start(_head_top_bone, velocity_now, ground_height)
	if Time.get_ticks_msec() - _last_shot < SHOVE_TIME * 1000.0:
		_shove(_last_parts, _last_direction)


func _shove(parts: Array, direction: Vector3) -> void:
	for part: FlinchRules.Part in parts:
		_ragdoll.push(part, direction, ZombieKinds.flinch(kind))


## Coming out of the ground: the body, for the eyes and for the shots, is still partly under it.
## The balls and areas that follow the bones go along.
func _sink() -> void:
	var depth := RiseRules.depth(rise_left)
	$Model.position.y = -depth
	$Shape.position.y = ($Shape.shape as CapsuleShape3D).height / 2.0 - depth


func _play(clip: ZombieRules.Clip) -> void:
	if clip == ZombieRules.Clip.DEATH:
		_clips.pause()  # limp from the pose it had
		_shown = clip
		return
	var clip_name: String = CLIP_NAMES.get(clip, Leaper.CLIP_NAMES.get(clip, ""))
	match clip:
		ZombieRules.Clip.WALK when ZombieBody.has_own_walk(kind):
			_clips.play(ZombieBody.OWN_WALK, BLEND)
		ZombieRules.Clip.IDLE when ZombieBody.has_own_stand(kind):
			_clips.play(ZombieBody.OWN_STAND, BLEND)
		ZombieRules.Clip.WALK:
			_clips.play_section(clip_name, WALK_START, WALK_END, BLEND)
		ZombieRules.Clip.ATTACK:
			# Only the first part of the clip, where the arms come down (X45-B).
			_clips.play_section(clip_name, 0.0, ZombieRules.ATTACK_TIME, BLEND)
			_clips.seek(0.0, true)  # from the start, also when the last attack still shows
		_:
			_clips.play(clip_name, BLEND)
	_shown = clip


## How fast [param clip] plays: the walk and the run follow the speed on the floor.
func _leg_speed(clip: ZombieRules.Clip) -> float:
	match clip:
		ZombieRules.Clip.WALK:
			return ZombieRules.play_speed(_speed, ZombieBody.MODELS[kind].feet)
		ZombieRules.Clip.RUN:
			return ZombieRules.play_speed(_speed, ZombieBody.run_feet(kind))
	return 1.0


## The walk clip carries the whole body forward (19 cm in its slice), so each repeat jumped
## back (X59-A). Takes that drift off the hips, along the floor, so the zombie walks in
## place and only the server moves it. The clip is the same for every zombie: the first one
## fixes it, and the next ones find no drift left.
func _walk_in_place() -> void:
	if ZombieBody.has_own_walk(kind):
		return  # it never shows this one
	var walk := _clips.get_animation(CLIP_NAMES[ZombieRules.Clip.WALK])
	var track := walk.find_track(ZombieBody.HIPS_TRACK, Animation.TYPE_POSITION_3D)
	if track == -1:
		return
	var drift := (
		walk.position_track_interpolate(track, WALK_END)
		- walk.position_track_interpolate(track, WALK_START)
	)
	var up := (_skeleton.global_basis.inverse() * global_basis.y).normalized()  # in the skeleton
	for key in walk.track_get_key_count(track):
		var time := walk.track_get_key_time(track, key)
		var hips: Vector3 = walk.track_get_key_value(track, key)
		hips -= ZombieRules.walk_drift(drift, up, time, WALK_START, WALK_END)
		walk.track_set_key_value(track, key, hips)


## Moves the ball of the head to the middle of the head of the animation, and the area of the
## arms along them, with the swing of a hit (N132-A), on every PC: the server decides the shots
## with its own (X52-A).
func _follow_bones() -> void:
	if not is_inside_tree() or not _skeleton.is_inside_tree():
		return  # the skeleton may still update once while the zombie goes away
	var bottom := _skeleton.get_bone_global_pose(_head_bone).origin
	var top := _skeleton.get_bone_global_pose(_head_top_bone).origin
	_head.global_position = _skeleton.global_transform * ((bottom + top) / 2.0)
	_eyes.follow()
	if _arms != null:
		_arms.follow()


## Until it is [constant ZombieRules.STOP_DISTANCE] away from the target, returns the
## velocity towards the next corner of the path, facing where it walks; once there, stops
## facing the target (Z12-A, Z14-A). The facing picks the drawing of each side in M4 (X5-A).
func _walk_towards(goal: Vector3) -> Vector3:
	var to_goal := goal - global_position
	to_goal.y = 0.0
	var there := to_goal.length() <= ZombieRules.STOP_DISTANCE
	if there and Barrier.between(get_tree(), global_position, goal) == null:
		_face(to_goal)
		return Vector3.ZERO
	if riding and _bus.trip.is_moving():
		return _walk_straight(goal)
	_agent.target_position = goal
	var to_corner := _agent.get_next_path_position() - global_position
	to_corner.y = 0.0
	_face(to_corner)
	if to_corner.is_zero_approx():
		return Vector3.ZERO
	return to_corner.normalized() * speed


## Server only: to the side, away from the other zombies on top of it (N314). The one that is
## bursting stays where it is.
func _spread() -> Vector3:
	if _burster != null and _burster.is_lit():
		return Vector3.ZERO
	var places: Array[Vector3] = []
	var own := 0
	for zombie: Zombie in get_tree().get_nodes_in_group(GROUP):
		if zombie == self:
			own = places.size()
		elif zombie.dead or zombie.is_climbing():
			continue
		places.append(zombie.global_position)
	return ZombieRules.spread(places, own, -global_basis.z)


## Up to its own distance from the sound that calls it, then it stands there, facing it.
func _walk_to_sound() -> Vector3:
	var to_sound := _lure - global_position
	to_sound.y = 0.0
	if to_sound.length() <= TrapRules.lure_stop(get_instance_id()):
		_face(to_sound)
		return Vector3.ZERO
	return _walk_towards(_lure)


## The nearest standing player so close that the sound does not hold it (N272-A), or null.
func _player_too_close() -> Player:
	var nearest: Player = null
	var least := INF
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		var away := global_position.distance_to(player.global_position)
		if away >= least or not player.health.is_standing():
			continue
		if TrapRules.breaks_lure(global_position, player.global_position):
			nearest = player
			least = away
	return nearest


## Server only, outside: straight to the front of the entry, then through the opening to the
## inside, where it starts to chase (Z30-A). While the entry has boards, it keeps going to the
## front and, within [constant BarricadeRules.TEAR_REACH] of it, tears one off every
## [method ZombieKinds.tear_time]; a zombie stuck behind another one tears too (Z31-A).
## Returns the velocity, facing where it walks.
func _come_in(delta: float) -> Vector3:
	if entry.boards > 0:
		_at_opening = false
		_tear(delta)
		if BarricadeRules.arrived(global_position, entry.outside_position()):
			_face(entry.inside_position() - global_position)
			return Vector3.ZERO
		return _walk_straight(entry.outside_position())
	var point := entry.inside_position() if _at_opening else entry.outside_position()
	if BarricadeRules.arrived(global_position, point):
		if _at_opening:
			entry = null  # inside: from the next choice on, the horde gives it a target
			return Vector3.ZERO
		_at_opening = true
		point = entry.inside_position()
	return _walk_straight(point)


## Server only: the time to the next board runs only within reach of the front of the entry.
## Each board torn off counts as a hit, for the attack on the screen (N58-A).
func _tear(delta: float) -> void:
	if not BarricadeRules.can_tear(global_position, entry.outside_position()):
		_tear_wait = ZombieKinds.tear_time(kind)
		return
	_tear_wait -= delta
	if _tear_wait <= 0.0:
		_tear_wait += ZombieKinds.tear_time(kind)
		entry.tear_off()
		attacks += 1


## The velocity straight to [param point], on the floor, facing it.
func _walk_straight(point: Vector3) -> Vector3:
	var to_point := point - global_position
	to_point.y = 0.0
	_face(to_point)
	return to_point.normalized() * speed


## Server only, once per physics frame: turns the body little by little (N110-A). The feet
## already go the new way, and the attack does not wait for the turn (N127-A).
func _face(direction: Vector3) -> void:
	if not direction.is_zero_approx():
		var goal := ZombieRules.facing(direction)
		rotation.y = ZombieRules.turned(rotation.y, goal, get_physics_process_delta_time())
