class_name Player
extends CharacterBody3D
## Bia: first-person body, camera and movement.
## Each PC moves its own player and the others only show it (L1-A).
## The node name is the peer id of the PC that owns this player (1 = server).
## The steepest slope she walks up is the CharacterBody3D default, 45° (P1-Ok).
##
## The Synchronizer node sends position and rotation from the owner to the others every frame
## (F2-A). The name and the slot come once, in the package the server sends to create it.

## Shown over the head to the other players (U1-Ok, O3-A).
var player_name := PlayerRules.DEFAULT_NAME
## 0 to 3 (N1 to N4): picks the color of the capsule (O2-Ok).
var slot := 0

@onready var _camera: Camera3D = $Camera3D
@onready var _body: MeshInstance3D = $Body
@onready var _name_tag: Label3D = $NameTag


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
	set_physics_process(is_mine)
	set_process_unhandled_input(is_mine)
	if is_mine:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and captured:
		var motion := event as InputEventMouseMotion
		var look := Movement.look_angles(Vector2(rotation.y, _camera.rotation.x), motion.relative)
		rotation.y = look.x
		_camera.rotation.x = look.y
	elif event.is_action_pressed("open_menu"):
		# Until the Esc menu exists (PES-13), Esc only frees the mouse (J2-Ok).
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.is_pressed() and not captured:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= Movement.GRAVITY * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = Movement.jump_velocity(Movement.JUMP_HEIGHT, Movement.GRAVITY)

	var keys := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var wish := transform.basis * Vector3(keys.x, 0.0, keys.y)
	var horizontal := Movement.horizontal_velocity(
		Vector2(velocity.x, velocity.z),
		Vector2(wish.x, wish.z),
		Movement.WALK_SPEED,
		is_on_floor(),
		delta
	)
	velocity.x = horizontal.x
	velocity.z = horizontal.y
	move_and_slide()
