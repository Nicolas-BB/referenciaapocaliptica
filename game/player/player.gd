class_name Player
extends CharacterBody3D
## Bia: first-person body, camera and movement: walk, run, crouch, slide and jump.
## Her look is the 3D model of the character picked in the menu, in the Character node, or a
## capsule in the color of her slot while that character has no model yet (N64-A).
## Each PC moves its own player and the others only show it (L1-A).
## The node name is the peer id of the PC that owns this player (1 = server).
## The steepest slope she walks up is the CharacterBody3D default, 45° (P1-Ok).
## She holds up to two guns; while aiming she zooms, turns slower and does not run (G8-A).
## She is on physics layer 2 (players), the one the shots do not see (N8-A).
## Her Health node, which belongs to the server, says if she is standing, down or a
## spectator. Down, she lies on the floor and only turns, shoots and reloads (N12-A, X12-A);
## as a spectator, her camera follows a standing colleague (N15-A). Her Wallet node, which
## also belongs to the server, keeps her money (F13-A), and her Hand node, what she holds, for
## the others to see it (X21-A, L24-B).
##
## The Synchronizer node sends "riding", "place" and "turn" from the owner to the others every
## frame (F2-A), and "crouched" and "reviving" when they change (Q7-Ok, L14-A). It also sends
## the Flashlight of the owner: where it points and if it is on (N93-A). The name, the slot and
## the character come once, in the package the server sends to create the player (L22-A).
##
## Walking into the bus is enough to ride it (K19-Ok). Inside, the bus takes her along, the
## speed of hers is the one over its floor, and the others get her place inside the bus, not on
## the map: each PC puts her in its own bus, and she does not slip out of it.

const GROUP := &"players"  # every player, on every PC: the doors find them by it (F15-A)
const NAME_TAG_GAP := 0.35  # m between the top of the capsule and the name
const DOWN_TAG_COLOR := Color(1.0, 0.3, 0.3)  # the name of a player who is down (X12-A)
const SPECTATOR_LOOK_HEIGHT := 1.2  # m above the feet of the followed colleague
## The space a crouched player needs free above the head to stand up (Q2-Ok).
const HEADROOM_RADIUS := 0.3
const HEADROOM_BOTTOM := Movement.CROUCH_HEIGHT + 0.03
const HEADROOM_TOP := Movement.STAND_HEIGHT
## Physics layers she collides with: 1 world, 2 players, 3 zombies, 4 player blockers (W10-A).
const STANDING_MASK := 1 | 2 | 4 | 8
const DOWN_MASK := 1 | 8  # down: only the map and the blockers of the entries
const SPECTATOR_WALL_MASK := 1 | 8  # the camera stays inside the map, like the players (W23-A)

## False while the Esc menu is open: the own player ignores keys and mouse, while gravity
## goes on (U6-Ok). One value for the whole PC, and only the own player reads the input.
static var controls_enabled := true

## Shown over the head to the other players (U1-Ok, O3-A).
var player_name := PlayerRules.DEFAULT_NAME
## 0 to 3 (N1 to N4): picks the color of the capsule (O2-Ok).
var slot := 0
## The character picked in the menu (U8-A), as an index of [constant PlayerRules.CHARACTERS].
## Until the models come (PR 2 of PES-35), it only shows in the name tag (U11-A).
var character := PlayerRules.DEFAULT_CHARACTER
## Crouched or sliding: lower capsule, camera and name (Q2-Ok, Q7-Ok).
var crouched := false:
	set = _set_crouched
## True while the owner holds E standing. The server reads it to revive (N14-A, L14-A).
var reviving := false
## True while she is inside the bus (K19-Ok). Set by the owner.
var riding := false
## Where she is: on the map or, riding, inside the bus. The owner sends it; the others show it.
var place: Vector3:
	get:
		return ground().affine_inverse() * global_position
	set(value):
		_shown_place = value
## Where she looks, in radians, measured like [member place]. The last of the three to arrive.
var turn: float:
	get:
		return rotation.y - ground().basis.get_euler().y
	set(value):
		_shown_turn = value
		_show_place()
## Owner only: the colleague down within reach to revive, or null (N14-A).
var revive_target: Player = null
## Owner only, as a spectator: the name of the colleague the camera follows (N15-A).
var followed_name := ""
## Server only: what she did in this match (RF-36).
var tally := Tally.new()

var _is_mine := false
var _bus: Bus = null  # the one of the map, or null
var _shown_place := Vector3.ZERO  # the others: the last place and turn that arrived
var _shown_turn := 0.0
var _has_model := false  # the character has a 3D body; the others keep the capsule (N64-A)
var _followed_id := -1  # as a spectator: the peer id of the followed colleague
var _sliding := false
var _slide_direction := Vector3.ZERO
var _slide_speed := 0.0
var _time_since_slide := Movement.SLIDE_COOLDOWN  # seconds since the last slide ended
var _fast_view := false  # the wider field of view while running or sliding (Q11-Ok)
var _aimed_fov := 0.0  # of the last aim, for the view to come back as fast as it went
var _crouch_needs_new_press := false  # after a jump, a held crouch key only counts again pressed
var _headroom := CylinderShape3D.new()
var _camera_height := Movement.STAND_CAMERA_HEIGHT  # m, before the sway
var _sway := CameraSway.new()  # how the camera follows the body (RF-59)

## Her health and her state: standing, down or spectator. Belongs to the server (L13-A).
@onready var health: Health = $Health
## Her money. Belongs to the server, like the health (F13-A).
@onready var wallet: Wallet = $Wallet
## What she holds, as the others see it. Belongs to the server too (L24-B).
@onready var hand: Hand = $Hand
## What she drank at the coffee machines. Belongs to the server too (RF-70).
@onready var coffees: Coffees = $Coffees
## The medical kit she carries. Belongs to the server too (RF-74).
@onready var medkits: Medkits = $Medkits
## The healing beam, the skill of the Support. Belongs to the server too (RF-80).
@onready var healer: Healer = $Healer
## The barrier of the Infra and the turret of the Dev. Belongs to the server too (RF-80).
@onready var builder: Builder = $Builder
## The war cry of the Sales, and its bonus, for anybody. Belongs to the server too (RF-80).
@onready var rally: Rally = $Rally
## Her guns, held by the camera (F14-A).
@onready var gun: Gun = $Camera3D/Gun
## Her flashlight, turned on and off with F (N92-A).
@onready var flashlight: Flashlight = $Flashlight
@onready var _camera: Camera3D = $Camera3D
@onready var _sounds: PlayerSounds = $Sounds
@onready var _body: MeshInstance3D = $Body
@onready var _character: CharacterModel = $Character
@onready var _name_tag: Label3D = $NameTag
@onready var _standing_shape: CollisionShape3D = $StandingShape
@onready var _crouching_shape: CollisionShape3D = $CrouchingShape


func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())
	add_to_group(GROUP)


func _ready() -> void:
	_is_mine = is_multiplayer_authority()
	_bus = get_tree().get_first_node_in_group(Bus.GROUP) as Bus
	_camera.current = _is_mine
	_camera.fov = Options.fov
	var color := StandardMaterial3D.new()
	color.albedo_color = PlayerRules.SLOT_COLORS[slot]
	_body.material_override = color
	_has_model = CharacterModel.has_model(character)
	if _has_model and not _is_mine:
		_character.build(self, character)
	_headroom.radius = HEADROOM_RADIUS
	_headroom.height = HEADROOM_TOP - HEADROOM_BOTTOM
	health.state_changed.connect(_apply_state)
	_apply_state()
	set_physics_process(_is_mine)
	set_process_unhandled_input(_is_mine)
	if _is_mine:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## The player of this PC, or null: there is none in the menu nor on the dedicated server.
static func mine(tree: SceneTree) -> Player:
	for player: Player in tree.get_nodes_in_group(GROUP):
		if player.is_multiplayer_authority():
			return player
	return null


## The player of the PC [param peer_id], or null.
static func of_peer(tree: SceneTree, peer_id: int) -> Player:
	for player: Player in tree.get_nodes_in_group(GROUP):
		if player.name.to_int() == peer_id:
			return player
	return null


## The middle of the name over her head, in the world.
func tag_position() -> Vector3:
	return _name_tag.global_position


## Server only: back to [param at], standing, with full ammo, at the start of a new match or
## back from spectator (N17-A, N22-A, N31-A). Each PC moves its own player (L1-A), so the
## server asks the owner.
func respawn(at: Transform3D) -> void:
	if _is_mine:
		_go_to(at)
	else:
		_respawn_at.rpc_id(get_multiplayer_authority(), at)


@rpc("any_peer", "call_remote", "reliable")
func _respawn_at(at: Transform3D) -> void:
	if multiplayer.get_remote_sender_id() == 1:  # only the server sends players back
		_go_to(at)


func _go_to(at: Transform3D) -> void:
	riding = false
	global_transform = at
	velocity = Vector3.ZERO
	_end_slide()
	crouched = false
	_camera.rotation.x = 0.0
	flashlight.on = true  # a match starts with the light on (N92-A)
	gun.refill()


## What she stands on: the bus while she rides it, or the map, which never moves.
func ground() -> Transform3D:
	return _bus.global_transform if riding and _bus else Transform3D.IDENTITY


## Called on every PC by the bus, after it moved by [param step]. The owner goes along, turning
## with it; the others stay in the place inside the bus that arrived last.
func ride_along(step: Transform3D) -> void:
	if not riding:
		return
	if not _is_mine:
		_show_place()
		return
	global_position = step * global_position
	rotation.y = wrapf(rotation.y + step.basis.get_euler().y, -PI, PI)
	velocity = step.basis * velocity
	_slide_direction = step.basis * _slide_direction


func _show_place() -> void:
	var under := ground()
	global_position = under * _shown_place
	rotation.y = under.basis.get_euler().y + _shown_turn


## Owner only, after moving: inside the bus she rides it, with no key (K19-Ok). Her speed
## changes from the one over the map to the one over the floor of the bus, and back: who jumps
## off a moving bus keeps going for a moment.
func _update_riding() -> void:
	if _bus == null:
		return
	var inside := BusRules.is_inside(_bus.to_local(global_position))
	if inside == riding:
		return
	riding = inside
	var bus_velocity := _bus.velocity_at(global_position)
	if bus_velocity.length() > Movement.CROUCH_SPEED:
		_end_slide()  # a slide keeps its own speed, which is not the one over the new floor
	velocity += -bus_velocity if inside else bus_velocity


## True while she drinks a coffee (N252-A), uses a medical kit (N266-A), heals (N320-A) or carries a
## fuel can (N277-A): she only walks. Also at the network cabinet, where she does not even walk.
func has_hands_busy() -> bool:
	var using := coffees.is_drinking() or medkits.is_using() or healer.is_healing()
	return using or is_carrying() or is_at_rack()


## True while she turns the internet back on, on every PC (N281-A).
func is_at_rack() -> bool:
	return InternetRack.is_used_by(get_tree(), name.to_int())


## Owner: true in the frame of a tap on the key of her skill (K25-A), unless it was an answer to
## the network cabinet, which may ask for the same key (N282-A).
func taps_skill() -> bool:
	var tapped := controls_enabled and Input.is_action_just_pressed("use_skill")
	return tapped and not InternetRack.took_key()


## True while she carries a fuel can, on every PC.
func is_carrying() -> bool:
	return FuelGenerator.is_carried_by(get_tree(), name.to_int())


func _unhandled_input(event: InputEvent) -> void:
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	var watching := health.state == DownRules.State.SPECTATOR  # the camera follows a colleague
	if event is InputEventMouseMotion and controls_enabled and captured and not watching:
		var motion := (event as InputEventMouseMotion).relative * Options.sensitivity
		if gun.aiming:
			motion *= WeaponRules.aim_zoom(gun.held())
		var look := Movement.look_angles(Vector2(rotation.y, _camera.rotation.x), motion)
		rotation.y = look.x
		_camera.rotation.x = look.y


func _physics_process(delta: float) -> void:
	if health.state == DownRules.State.SPECTATOR:
		reviving = false
		revive_target = null
		_watch()
		return
	var standing := health.is_standing()
	# Down, she only turns and shoots (N12-A); at the network cabinet, the keys are for it (N281-A).
	var playing := controls_enabled and standing and not is_at_rack()
	reviving = playing and Input.is_action_pressed("interact")
	revive_target = _nearest_down() if standing else null
	_time_since_slide += delta
	var on_floor := is_on_floor()
	var keys := Vector2.ZERO
	if playing:
		keys = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	# No running while aiming, with the voice of the Deploy or the laser on (G8-A, N170-A, N179-A),
	# nor while drinking (N252-A), using a medical kit (N266-A) or healing (N320-A).
	var gun_busy := gun.aiming or gun.megaphone.is_on() or gun.scanner.on
	var walk_only := gun_busy or has_hands_busy()
	var sprint_held := playing and Input.is_action_pressed("sprint") and not walk_only
	var crouch_held := playing and Input.is_action_pressed("crouch")
	var crouch_pressed := playing and Input.is_action_just_pressed("crouch")
	var jump_pressed := playing and Input.is_action_just_pressed("jump")
	var speed := Vector2(velocity.x, velocity.z).length()

	if on_floor and jump_pressed and _can_stand():
		_jump()
		on_floor = false  # from now on the keys only steer, so a slide jump keeps its speed
	elif (
		not _sliding
		and crouch_pressed
		and Movement.can_start_slide(on_floor, sprint_held, speed, _time_since_slide)
	):
		_start_slide()

	if _sliding:
		_update_slide(crouch_held, on_floor, delta)
	var sprinting := false
	if not _sliding:
		_update_crouch(crouch_held, crouch_pressed)
		sprinting = sprint_held and Movement.can_sprint(keys) and not crouched
		_walk(keys, sprinting, on_floor, delta)
	if not on_floor:
		velocity.y -= Movement.GRAVITY * delta
	move_and_slide()
	_update_riding()
	_update_view(on_floor, sprinting, delta)


## Jumping stands up, and out of a slide keeps the slide speed (Q3-A, Q6-Ok).
## The crouch key is usually still held after a slide jump: it only crouches again when
## pressed again, which is also how a new slide starts after landing.
func _jump() -> void:
	_end_slide()
	crouched = false
	_crouch_needs_new_press = true
	velocity.y = Movement.jump_velocity(Movement.JUMP_HEIGHT, Movement.GRAVITY)


## The slide keeps the direction the player was going (Q4-Ok).
func _start_slide() -> void:
	_sliding = true
	_slide_speed = Movement.SLIDE_START_SPEED
	_slide_direction = Vector3(velocity.x, 0.0, velocity.z).normalized()
	crouched = true


func _update_slide(crouch_held: bool, on_floor: bool, delta: float) -> void:
	if not crouch_held or not on_floor:
		_end_slide()  # let go of the key, or slid off a ledge: the momentum stays
		return
	var slope_push := Movement.slope_acceleration(get_floor_normal(), _slide_direction)
	_slide_speed = Movement.slide_speed(_slide_speed, slope_push, delta)
	if Movement.slide_finished(_slide_speed):
		_end_slide()  # ends crouched, at the crouched speed
		return
	velocity.x = _slide_direction.x * _slide_speed
	velocity.z = _slide_direction.z * _slide_speed


func _end_slide() -> void:
	if _sliding:
		_sliding = false
		_time_since_slide = 0.0


## Crouch while the key is held; stand up when it is released and there is room (K2-A, Q2-Ok).
func _update_crouch(crouch_held: bool, crouch_pressed: bool) -> void:
	if not crouch_held or crouch_pressed:
		_crouch_needs_new_press = false
	if crouch_held and not _crouch_needs_new_press:
		crouched = true
	elif crouched and _can_stand():
		crouched = false


func _walk(keys: Vector2, sprinting: bool, on_floor: bool, delta: float) -> void:
	var wish := transform.basis * Vector3(keys.x, 0.0, keys.y)
	var pace := CoffeeRules.speed(coffees.levels) * WeaponRules.pace(gun.held())  # G50-A
	var horizontal := Movement.horizontal_velocity(
		Vector2(velocity.x, velocity.z),
		Vector2(wish.x, wish.z),
		Movement.top_speed(sprinting, crouched) * pace,
		on_floor,
		delta
	)
	velocity.x = horizontal.x
	velocity.z = horizontal.y


## True when nothing blocks the space between the crouched head and the standing head.
func _can_stand() -> bool:
	if not crouched:
		return true
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _headroom
	var center := (HEADROOM_BOTTOM + HEADROOM_TOP) / 2.0
	query.transform = Transform3D(Basis(), global_position + Vector3(0.0, center, 0.0))
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


## The camera goes down and up in ~0.1 s (Q2-Ok). The field of view widens while running
## forward on the floor or sliding, and keeps what it was in the air (Q8-B, Q11-Ok).
## Aiming narrows it to the zoom in ~0.15 s, over everything else (G8-A).
func _update_view(on_floor: bool, sprinting: bool, delta: float) -> void:
	if on_floor or _sliding:
		var running_fast := (
			sprinting and Vector2(velocity.x, velocity.z).length() > Movement.WALK_SPEED
		)
		_fast_view = _sliding or running_fast
	var aim_fov := WeaponRules.aim_fov(Options.fov, gun.held())
	var fov_rate := Movement.FAST_FOV_GAIN / Movement.FOV_CHANGE_TIME
	var target_fov := Options.fov + (Movement.FAST_FOV_GAIN if _fast_view else 0.0)
	if gun.aiming:
		target_fov = aim_fov
		_aimed_fov = aim_fov
	if gun.aiming or _camera.fov < Options.fov:  # into the aim, or back from it
		fov_rate = (Options.fov - _aimed_fov) / WeaponRules.AIM_TIME
	_camera.fov = move_toward(_camera.fov, target_fov, fov_rate * delta)
	var height_rate := (
		(Movement.STAND_CAMERA_HEIGHT - Movement.CROUCH_CAMERA_HEIGHT) / Movement.CROUCH_CAMERA_TIME
	)
	var target_height := Movement.CROUCH_CAMERA_HEIGHT if crouched else Movement.STAND_CAMERA_HEIGHT
	if health.state == DownRules.State.DOWN:
		target_height = DownRules.DOWN_CAMERA_HEIGHT  # X12-A
	_camera_height = move_toward(_camera_height, target_height, height_rate * delta)
	_update_sway(on_floor, sprinting, delta)


## The camera sways with the steps and tilts in the slide, only on the own PC (RF-59). Still,
## in the air, sliding, down or aiming, there is no sway (N113-A, N135-A); with the option off,
## no tilt either (N114-A). The gun goes along, so it stays still on the screen (H42-A).
func _update_sway(on_floor: bool, sprinting: bool, delta: float) -> void:
	var size := Vector2.ZERO
	if (
		Options.camera_sway
		and on_floor
		and not _sliding
		and not gun.aiming
		and health.is_standing()
	):
		var speed := Vector2(velocity.x, velocity.z).length()
		size = CameraSway.size_for(speed, sprinting, crouched)
	_sway.update(_sounds.stride(), size, _sliding and Options.camera_sway, delta)
	_camera.position = Vector3(_sway.offset.x, _camera_height + _sway.offset.y, 0.0)
	_camera.rotation.z = _sway.tilt


## Owner only: the colleague down closest to her within reach to revive, or null (N14-A).
func _nearest_down() -> Player:
	var best: Player = null
	var best_distance := INF
	for other: Player in get_parent().get_children():
		if other == self or other.health.state != DownRules.State.DOWN:
			continue
		if not DownRules.can_revive(global_position, other.global_position):
			continue
		var distance := global_position.distance_to(other.global_position)
		if distance < best_distance:
			best = other
			best_distance = distance
	return best


## Owner only, as a spectator: the camera goes behind and above a standing colleague, and
## a click moves it to the next one (N15-A). With nobody standing, it stays where it is.
func _watch() -> void:
	_camera.fov = Options.fov
	var standing: Array[int] = []
	for other: Player in get_parent().get_children():
		if other.health.is_standing():
			standing.append(other.name.to_int())
	var clicked := controls_enabled and Input.is_action_just_pressed("shoot")
	if clicked or not standing.has(_followed_id):
		_followed_id = DownRules.next_followed(_followed_id, standing)
	var followed := get_parent().get_node_or_null(str(_followed_id)) as Player
	if followed == null:
		followed_name = ""
		return
	followed_name = followed.player_name
	var feet := followed.global_position
	var over := feet + Vector3.UP * DownRules.SPECTATOR_UP
	var behind := followed.global_basis.z  # the front of a node is -Z
	var place := over + behind * DownRules.SPECTATOR_BACK
	_camera.global_position = place
	_camera.look_at(feet + Vector3.UP * SPECTATOR_LOOK_HEIGHT)
	# Then closer, looking the same way, when there is a wall in between (W23-A).
	var query := PhysicsRayQueryParameters3D.create(
		over, place + behind * DownRules.SPECTATOR_WALL_GAP, SPECTATOR_WALL_MASK
	)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var wall_distance: float = INF if hit.is_empty() else over.distance_to(hit.position)
	_camera.global_position = over + behind * DownRules.spectator_back(wall_distance)


## On every PC, when the state changes: lying on the floor while down, gone as a spectator
## (X12-A, N15-A). Down, she only collides with the map; as a spectator, with nothing.
## The blockers of the entries keep her inside in both standing and down (W10-A).
## The 3D body and the capsule show only to the others: on the own PC they would block the
## camera (X63-A). The name over the head takes the color of the slot (N66-A).
func _apply_state() -> void:
	var down := health.state == DownRules.State.DOWN
	var watching := health.state == DownRules.State.SPECTATOR
	collision_layer = 2 if health.is_standing() else 0
	collision_mask = STANDING_MASK if health.is_standing() else (DOWN_MASK if down else 0)
	_body.visible = not _has_model and not _is_mine and not watching
	_character.visible = _has_model and not _is_mine and not watching
	_name_tag.visible = not _is_mine and not watching
	_name_tag.text = PlayerRules.name_tag(player_name, character, down, _has_model)
	_name_tag.modulate = DOWN_TAG_COLOR if down else PlayerRules.SLOT_COLORS[slot]
	if _is_mine and _camera.top_level != watching:
		_camera.top_level = watching
		if not watching:  # back from watching: the camera goes back to her head
			_sway.reset()
			_camera_height = Movement.STAND_CAMERA_HEIGHT
			_camera.position = Vector3(0.0, _camera_height, 0.0)
			_camera.rotation = Vector3.ZERO
	_apply_crouched()


func _set_crouched(value: bool) -> void:
	if value == crouched:
		return
	crouched = value
	if is_node_ready():
		_apply_crouched()


## Lower capsule and name while crouched, and the capsule lying while down. Runs on every PC,
## the others included (Q7-Ok, X12-A).
func _apply_crouched() -> void:
	var height := Movement.CROUCH_HEIGHT if crouched else Movement.STAND_HEIGHT
	_standing_shape.disabled = crouched
	_crouching_shape.disabled = not crouched
	_body.scale.y = height / Movement.STAND_HEIGHT
	_body.position.y = height / 2.0
	_body.rotation.x = 0.0
	_name_tag.position.y = height + NAME_TAG_GAP
	if health.state == DownRules.State.DOWN:
		var radius := (_body.mesh as CapsuleMesh).radius
		_body.scale.y = 1.0
		_body.position.y = radius
		_body.rotation.x = PI / 2.0  # the length of the capsule along the floor
		_name_tag.position.y = radius * 2.0 + NAME_TAG_GAP
