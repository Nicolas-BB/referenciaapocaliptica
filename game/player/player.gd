class_name Player
extends CharacterBody3D
## Bia: first-person body, camera and movement: walk, run, crouch, slide and jump.
## Each PC moves its own player and the others only show it (L1-A).
## The node name is the peer id of the PC that owns this player (1 = server).
## The steepest slope she walks up is the CharacterBody3D default, 45° (P1-Ok).
## She holds the pistol; while aiming she zooms, turns slower and does not run (G8-A).
## She is on physics layer 2 (players), the one the shots do not see (N8-A).
##
## The Synchronizer node sends position and rotation from the owner to the others every frame
## (F2-A), and "crouched" when it changes (Q7-Ok). The name and the slot come once, in the
## package the server sends to create the player.

const NAME_TAG_GAP := 0.35  # m between the top of the capsule and the name
## The space a crouched player needs free above the head to stand up (Q2-Ok).
const HEADROOM_RADIUS := 0.3
const HEADROOM_BOTTOM := Movement.CROUCH_HEIGHT + 0.03
const HEADROOM_TOP := Movement.STAND_HEIGHT

## False while the Esc menu is open: the own player ignores keys and mouse, while gravity
## goes on (U6-Ok). One value for the whole PC, and only the own player reads the input.
static var controls_enabled := true

## Shown over the head to the other players (U1-Ok, O3-A).
var player_name := PlayerRules.DEFAULT_NAME
## 0 to 3 (N1 to N4): picks the color of the capsule (O2-Ok).
var slot := 0
## Crouched or sliding: lower capsule, camera and name (Q2-Ok, Q7-Ok).
var crouched := false:
	set = _set_crouched

var _sliding := false
var _slide_direction := Vector3.ZERO
var _slide_speed := 0.0
var _time_since_slide := Movement.SLIDE_COOLDOWN  # seconds since the last slide ended
var _fast_view := false  # the wider field of view while running or sliding (Q11-Ok)
var _crouch_needs_new_press := false  # after a jump, a held crouch key only counts again pressed
var _headroom := CylinderShape3D.new()

@onready var _camera: Camera3D = $Camera3D
@onready var _body: MeshInstance3D = $Body
@onready var _name_tag: Label3D = $NameTag
@onready var _standing_shape: CollisionShape3D = $StandingShape
@onready var _crouching_shape: CollisionShape3D = $CrouchingShape
@onready var _pistol: Pistol = $Camera3D/Pistol


func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())


func _ready() -> void:
	var is_mine := is_multiplayer_authority()
	_camera.current = is_mine
	_body.visible = not is_mine  # the own body would only block the camera
	_name_tag.visible = not is_mine
	_name_tag.text = player_name
	var color := StandardMaterial3D.new()
	color.albedo_color = PlayerRules.SLOT_COLORS[slot]
	_body.material_override = color
	_headroom.radius = HEADROOM_RADIUS
	_headroom.height = HEADROOM_TOP - HEADROOM_BOTTOM
	_apply_crouched()
	set_physics_process(is_mine)
	set_process_unhandled_input(is_mine)
	if is_mine:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and controls_enabled and captured:
		var motion := (event as InputEventMouseMotion).relative
		if _pistol.aiming:
			motion *= WeaponRules.AIM_SENSITIVITY
		var look := Movement.look_angles(Vector2(rotation.y, _camera.rotation.x), motion)
		rotation.y = look.x
		_camera.rotation.x = look.y


func _physics_process(delta: float) -> void:
	_time_since_slide += delta
	var on_floor := is_on_floor()
	var playing := controls_enabled
	var keys := Vector2.ZERO
	if playing:
		keys = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var sprint_held := playing and Input.is_action_pressed("sprint") and not _pistol.aiming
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
	var horizontal := Movement.horizontal_velocity(
		Vector2(velocity.x, velocity.z),
		Vector2(wish.x, wish.z),
		Movement.top_speed(sprinting, crouched),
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
	var fov_rate := (Movement.FAST_FOV - Movement.FOV) / Movement.FOV_CHANGE_TIME
	var target_fov := Movement.FAST_FOV if _fast_view else Movement.FOV
	if _pistol.aiming or _camera.fov < Movement.FOV:  # into the aim, or back from it
		fov_rate = (Movement.FOV - WeaponRules.AIM_FOV) / WeaponRules.AIM_TIME
	if _pistol.aiming:
		target_fov = WeaponRules.AIM_FOV
	_camera.fov = move_toward(_camera.fov, target_fov, fov_rate * delta)
	var height_rate := (
		(Movement.STAND_CAMERA_HEIGHT - Movement.CROUCH_CAMERA_HEIGHT) / Movement.CROUCH_CAMERA_TIME
	)
	var target_height := Movement.CROUCH_CAMERA_HEIGHT if crouched else Movement.STAND_CAMERA_HEIGHT
	_camera.position.y = move_toward(_camera.position.y, target_height, height_rate * delta)


func _set_crouched(value: bool) -> void:
	if value == crouched:
		return
	crouched = value
	if is_node_ready():
		_apply_crouched()


## Lower capsule and name while crouched. Runs on every PC, the others included (Q7-Ok).
func _apply_crouched() -> void:
	var height := Movement.CROUCH_HEIGHT if crouched else Movement.STAND_HEIGHT
	_standing_shape.disabled = crouched
	_crouching_shape.disabled = not crouched
	_body.scale.y = height / Movement.STAND_HEIGHT
	_body.position.y = height / 2.0
	_name_tag.position.y = height + NAME_TAG_GAP
