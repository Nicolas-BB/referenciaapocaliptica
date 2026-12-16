extends Node3D
## The ping mode (PES-45, K18-A): a tool for the development PC to mark places of the map and
## write what has to change there. F2 opens and closes it, only for who plays alone. The zombies
## go away, the player stays still, and a camera flies. A click puts a ping, or opens the one
## under the crosshair. The pings stay in a folder of this PC, out of the project (W39-A).
## The exported game does not have this folder, and main.gd only loads it from the project.

const PingRules := preload("res://game/dev/ping_rules.gd")
const PingStore := preload("res://game/dev/ping_store.gd")
const PingHud := preload("res://game/dev/ping_hud.gd")
const PingMarker := preload("res://game/dev/ping_marker.gd")
const MapAim := preload("res://game/dev/map_aim.gd")
const MARKER_SCENE := preload("res://game/dev/ping_marker.tscn")

const FLY_SPEED := 4.0  # m/s
const FAST_FLY_SPEED := 10.0  # m/s, with Shift
const IN_SIGHT := 0.2  # m: a ping this much behind a wall is out of reach of the click
const NEW := -1  # the ping being written is not in the store yet

@export var world: Node3D
@export var players: Node3D
@export var horde: Horde

var _active := false
var _busy := false  # true while the picture is taken
var _store := PingStore.new()
var _aim: MapAim
var _player: Player
var _hidden_huds: Array[Node] = []
var _target := {}  # what the crosshair is on: see MapAim.at
var _aimed := -1  # the ping under the crosshair, or -1
var _writing := NEW  # the ping in the text box
var _draft := {}  # the new ping, before the text
var _draft_photo: Image

@onready var _camera: Camera3D = $Camera
@onready var _markers: Node3D = $Markers
@onready var _hud: PingHud = $Hud


func _ready() -> void:
	_hud.show_tools(false)
	_set_running(false)


func _input(event: InputEvent) -> void:
	if _is_key(event, KEY_F2):
		if not _hud.is_writing() and not _busy:
			_toggle()
		get_viewport().set_input_as_handled()
		return
	if not _active or not Player.controls_enabled:
		return  # with the Esc menu open, everything is for the menu
	if _hud.is_writing():
		_on_writing_input(event)
	elif event is InputEventMouseMotion:
		var turn := Vector2(_camera.rotation.y, _camera.rotation.x)
		var look := Movement.look_angles(turn, (event as InputEventMouseMotion).relative)
		_camera.rotation = Vector3(look.y, look.x, 0.0)
	elif event is InputEventMouseButton and event.is_pressed():
		if (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and not _busy:
			_click()
		get_viewport().set_input_as_handled()
	elif _is_key(event, KEY_DELETE) and not _busy:
		_delete()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if Player.controls_enabled and not _hud.is_writing() and not _busy:
		_fly(delta)


func _physics_process(_delta: float) -> void:
	if _hud.is_writing() or _busy:
		return
	var from := _camera.global_position
	var way := -_camera.global_basis.z
	_target = _aim.at(from, way)
	var limit := MapAim.REACH
	if not _target.is_empty():
		limit = from.distance_to(_target.position) + IN_SIGHT
	_aimed = PingRules.aimed(from, way, _spots(), limit)
	for index in _markers.get_child_count():
		(_markers.get_child(index) as PingMarker).set_aimed(index == _aimed)
	if _aimed != -1:
		_hud.show_piece("Ping %d: %s" % [_store.pings[_aimed].id, _store.pings[_aimed].text])
	else:
		_hud.show_piece(_target.get("piece", ""))


static func _is_key(event: InputEvent, keycode: Key) -> bool:
	if not (event is InputEventKey) or not event.is_pressed() or event.is_echo():
		return false
	return (event as InputEventKey).keycode == keycode


func _toggle() -> void:
	if _active:
		_close()
		return
	_player = players.get_node_or_null(str(multiplayer.get_unique_id())) as Player
	if _player == null:
		return  # still in the menu
	var problem := _cannot_open()
	if problem.is_empty():
		problem = _store.read()
	if problem.is_empty():
		_open()
	else:
		_hud.tell(problem)


## Why it cannot open now, or "" when it can (K18-A).
func _cannot_open() -> String:
	if not Player.controls_enabled:
		return "Feche o menu para abrir o modo de pings."
	if not multiplayer.is_server():
		return "O modo de pings só abre para quem hospeda a partida."
	if not multiplayer.get_peers().is_empty():
		return "O modo de pings só abre jogando sozinho."
	if not _player.health.is_standing():
		return "Espere a próxima partida para abrir o modo de pings."
	return ""


func _open() -> void:
	_active = true
	_aim = MapAim.new(world)
	horde.halt()
	multiplayer.multiplayer_peer.refuse_new_connections = true
	for prop in get_tree().get_nodes_in_group(Prop.GROUP):
		(prop as Prop).restore()  # so a ping on a chair is where the map has it
	_camera.global_transform = get_viewport().get_camera_3d().global_transform
	_camera.rotation.z = 0.0
	_player.hide()
	_player.process_mode = Node.PROCESS_MODE_DISABLED
	_hide_huds()
	_camera.current = true
	_show_markers()
	_hud.show_tools(true)
	_set_running(true)


## Back to the game: the waves start again.
func _close() -> void:
	_active = false
	_set_running(false)
	_hud.show_tools(false)
	_clear_markers()
	for hud in _hidden_huds:
		hud.set("visible", true)
	_hidden_huds.clear()
	_player.process_mode = Node.PROCESS_MODE_INHERIT
	_player.show()
	(_player.get_node("Camera3D") as Camera3D).current = true
	multiplayer.multiplayer_peer.refuse_new_connections = false
	horde.resume()


## Only the map shows, also in the pictures: the IP of this PC is a Control of the match.
func _hide_huds() -> void:
	var huds := get_parent().find_children("*", "CanvasLayer", true, false)
	huds.append_array(get_parent().find_children("*", "Control", false, false))
	for hud in huds:
		if hud != _hud and hud.get("visible"):
			hud.set("visible", false)
			_hidden_huds.append(hud)


func _set_running(value: bool) -> void:
	set_process(value)
	set_physics_process(value)


func _fly(delta: float) -> void:
	var keys := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var rise := 0.0
	if Input.is_physical_key_pressed(KEY_E) or Input.is_physical_key_pressed(KEY_SPACE):
		rise += 1.0
	if Input.is_physical_key_pressed(KEY_Q):
		rise -= 1.0
	var way := _camera.global_basis * Vector3(keys.x, 0.0, keys.y) + Vector3.UP * rise
	var speed := FAST_FLY_SPEED if Input.is_key_pressed(KEY_SHIFT) else FLY_SPEED
	_camera.global_position += way.limit_length() * speed * delta


func _click() -> void:
	if _aimed != -1:
		var ping := _store.pings[_aimed]
		_writing = _aimed
		_hud.open_box("Ping %d · %s" % [ping.id, ping.piece], ping.text)
	elif _target.is_empty():
		_hud.tell("Mire em alguma parte do mapa para pôr um ping.")
	else:
		_start_ping()


## Puts the ball, takes the picture with it and without the screen, and asks for the text.
func _start_ping() -> void:
	_busy = true
	_writing = NEW
	_draft = {
		"id": PingRules.next_id(_store.pings),
		"text": "",
		"piece": _target.piece,
		"position": _target.position,
		"camera": _camera.global_position,
		"photo": "",
	}
	_add_marker(_draft)
	_hud.hide()
	await RenderingServer.frame_post_draw
	_draft_photo = get_viewport().get_texture().get_image()
	_hud.show()
	_busy = false
	_hud.open_box("Ping %d · %s" % [_draft.id, _draft.piece], "")


## Enter saves and Esc gives up (K18-A); everything else is for the text box.
func _on_writing_input(event: InputEvent) -> void:
	if _is_key(event, KEY_ENTER) or _is_key(event, KEY_KP_ENTER):
		_save()
		get_viewport().set_input_as_handled()
	elif _is_key(event, KEY_ESCAPE):
		_hud.close_box()
		_show_markers()  # a new ping without text goes away
		get_viewport().set_input_as_handled()


func _save() -> void:
	var text := _hud.written()
	if text.is_empty():
		_hud.tell("Escreva o que mudar, ou Esc para cancelar.")
		return
	var problem := ""
	if _writing == NEW:
		_draft.text = text
		problem = _store.add(_draft, _draft_photo)
	else:
		problem = _store.change_text(_writing, text)
	_hud.close_box()
	_show_markers()
	_hud.tell("Ping salvo." if problem.is_empty() else problem)


func _delete() -> void:
	if _aimed == -1:
		_hud.tell("Mire num ping para apagar.")
		return
	var id: int = _store.pings[_aimed].id
	var problem := _store.remove(_aimed)
	_show_markers()
	_hud.tell("Ping %d apagado." % id if problem.is_empty() else problem)


func _spots() -> PackedVector3Array:
	var spots := PackedVector3Array()
	for ping in _store.pings:
		spots.append(ping.position)
	return spots


## One ball for each ping, in the same order.
func _show_markers() -> void:
	_clear_markers()
	for ping in _store.pings:
		_add_marker(ping)
	_aimed = -1
	_hud.show_count(_store.pings.size())


func _add_marker(ping: Dictionary) -> void:
	var marker := MARKER_SCENE.instantiate() as PingMarker
	_markers.add_child(marker)
	marker.global_position = ping.position
	marker.set_text(PingRules.label(ping.id, ping.text))


func _clear_markers() -> void:
	for marker in _markers.get_children():
		marker.free()
