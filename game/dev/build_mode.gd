extends Node3D
## The build mode (PES-42, F22-B): a tool for the development PC that changes the furniture of
## the map from inside the game. F2 opens and closes it, only for who plays alone (K17-A). The
## zombies go away, the player stays still, and a camera flies. A click takes the piece under
## the crosshair and another one drops it. Ctrl+S writes the map file (W35-A).
## The exported game does not have this folder, and main.gd only loads it from the project.

const BuildRules := preload("res://game/dev/build_rules.gd")
const SceneText := preload("res://game/dev/scene_text.gd")
const MapFile := preload("res://game/dev/map_file.gd")
const MapPieces := preload("res://game/dev/map_pieces.gd")
const BuildHud := preload("res://game/dev/build_hud.gd")
const BuildHistory := preload("res://game/dev/build_history.gd")

const FLY_SPEED := 4.0  # m/s
const FAST_FLY_SPEED := 10.0  # m/s, with Shift
## A piece just taken stays in its place until the camera moves or turns this much.
const STILL_DISTANCE := 0.1  # m
const STILL_TURN := 0.02  # radians, about 1 degree
const LOOK_COLOR := Color(1.0, 0.85, 0.2)
const HELD_COLOR := Color(0.3, 1.0, 0.4)
const DIGITS := "0123456789"

## What the list of pieces offers. With "scene", a new piece goes inside "parent". With
## "copy", it is a copy of the first piece of the map with that name.
const PALETTE: Array[Dictionary] = [
	{"label": "Cadeira de escritório", "scene": "office_chair", "parent": "Props", "name": "Chair"},
	{
		"label": "Cadeirinha da copa",
		"scene": "kitchen_chair",
		"parent": "Props",
		"name": "KitchenChair"
	},
	{"label": "Samambaia", "scene": "fern", "parent": "Props", "name": "Fern"},
	{"label": "Extintor", "scene": "extinguisher", "parent": "Props", "name": "Extinguisher"},
	{"label": "Computador (2 telas)", "scene": "workstation", "parent": "Decor", "name": "Station"},
	{"label": "Monitor", "scene": "monitor", "parent": "Decor", "name": "Monitor"},
	{"label": "Mesa de vidro", "copy": "Desk"},
	{"label": "Mesa redonda", "copy": "RoundTable"},
	{"label": "Mesa comprida do salão", "copy": "HallTable"},
	{"label": "Balcão curvo", "copy": "Counter"},
	{"label": "Bancada da copa", "copy": "KitchenCounter"},
	{"label": "Frigobar", "copy": "Fridge"},
	{"label": "Ar-condicionado", "copy": "AirConditionerHall"},
	{"label": "Luminária do teto", "copy": "LightWest"},
	{"label": "Mapa-múndi", "copy": "WorldMap"},
	{"label": "Logo branco", "copy": "LogoHall"},
	{"label": "Logo verde", "copy": "LogoCounter"},
]

@export var furniture: Node3D
@export var players: Node3D
@export var horde: Horde

var _active := false
var _pieces: MapPieces
var _file: MapFile
var _history := BuildHistory.new()
var _player: Player
var _hidden_huds: Array[CanvasLayer] = []

## The piece in the hand: its nodes, the main one first, then the ones on top of it, and where
## each one was in the world. Empty when there is none.
var _held: Array[Node3D] = []
var _held_from: Array[Transform3D] = []
var _held_homes: Array[Dictionary] = []  # {"parent", "index", "collides"} of each node
## {} for a piece already on the map, {"paths"} for a copy and {"scene"} for a new one.
var _held_source := {}
var _support := {}  # what it leans on: see MapPieces.support_of
var _angle := 0.0  # radians turned with the wheel
var _nudge := Vector3.ZERO  # the arrow keys
var _taken_from: Transform3D  # where the camera was when the piece was taken
var _following := false  # false while the piece just taken stays in its place

@onready var _camera: Camera3D = $Camera
@onready var _hand: Node3D = $Hand
@onready var _outline: MeshInstance3D = $Outline
@onready var _hud: BuildHud = $Hud


func _ready() -> void:
	_pieces = MapPieces.new(furniture)
	_outline.mesh = ImmediateMesh.new()
	_hud.picked.connect(_on_picked)
	_hud.show_tools(false)
	_set_running(false)


## The pieces taken out of the map are only in the history: nobody else frees them.
func _exit_tree() -> void:
	_history.free_removed()


func _input(event: InputEvent) -> void:
	if _is_key(event, KEY_F2):
		_toggle()
		get_viewport().set_input_as_handled()
		return
	if not _active or not Player.controls_enabled:
		return  # with the Esc menu open, everything is for the menu
	if _hud.is_palette_open():
		if _is_key(event, KEY_ESCAPE) or _is_key(event, KEY_TAB):
			_hud.close_palette()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseMotion:
		var turn := Vector2(_camera.rotation.y, _camera.rotation.x)
		var look := Movement.look_angles(turn, (event as InputEventMouseMotion).relative)
		_camera.rotation = Vector3(look.y, look.x, 0.0)
	elif event is InputEventMouseButton and event.is_pressed():
		_on_button((event as InputEventMouseButton).button_index)
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.is_pressed():
		if _on_key(event as InputEventKey):
			get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if Player.controls_enabled and not _hud.is_palette_open():
		_fly(delta)


func _physics_process(_delta: float) -> void:
	_hud.show_state(_file.has_changes())
	if not _held.is_empty():
		if Player.controls_enabled and not _hud.is_palette_open():
			_carry()
		_hud.show_piece("%s (na mão)" % _held[0].name)
		_draw_boxes(_held, HELD_COLOR)
		return
	var main := _looked_at()
	var nodes: Array[Node3D] = []
	if main != null:
		nodes = _pieces.nodes_of(main)
	_hud.show_piece("" if main == null else str(main.name))
	_draw_boxes(nodes, LOOK_COLOR)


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
		_open()
	else:
		_hud.tell(problem)


## Why it cannot open now, or "" when it can (K17-A).
func _cannot_open() -> String:
	if not multiplayer.is_server():
		return "O modo construção só abre para quem hospeda a partida."
	if not multiplayer.get_peers().is_empty():
		return "O modo construção só abre jogando sozinho."
	if not _player.health.is_standing():
		return "Espere a próxima partida para construir."
	return ""


func _open() -> void:
	if _file == null:
		_file = MapFile.new()
	_active = true
	horde.halt()
	multiplayer.multiplayer_peer.refuse_new_connections = true
	for prop in _props():
		prop.restore()
		_hold_still(prop, true)
	_camera.global_transform = get_viewport().get_camera_3d().global_transform
	_camera.rotation.z = 0.0
	_player.hide()
	_player.process_mode = Node.PROCESS_MODE_DISABLED
	for hud: CanvasLayer in get_parent().find_children("*", "CanvasLayer", true, false):
		if hud != _hud and hud.visible:
			hud.hide()
			_hidden_huds.append(hud)
	_camera.current = true
	_hud.show_tools(true)
	_set_running(true)


## Back to the game: the zombies learn the new map, and the waves start again.
func _close() -> void:
	_cancel()
	if _hud.is_palette_open():
		_hud.close_palette()
	_active = false
	_set_running(false)
	_hud.show_tools(false)
	_draw_boxes([], LOOK_COLOR)
	for prop in _props():
		prop.settle()
		_hold_still(prop, false)
	for hud in _hidden_huds:
		hud.show()
	_hidden_huds.clear()
	_player.process_mode = Node.PROCESS_MODE_INHERIT
	_player.show()
	(_player.get_node("Camera3D") as Camera3D).current = true
	horde.navigation.bake_navigation_mesh(false)
	horde.resume()
	# Whoever joins builds the map from the file: it has to be the same as this one.
	multiplayer.multiplayer_peer.refuse_new_connections = _file.has_changes()
	if _file.has_changes():
		_hud.tell("Há mudanças não salvas: F2 para voltar e Ctrl+S para salvar.")


func _set_running(value: bool) -> void:
	set_process(value)
	set_physics_process(value)


func _props() -> Array[Prop]:
	var props: Array[Prop] = []
	for node in get_tree().get_nodes_in_group(Prop.GROUP):
		props.append(node as Prop)
	return props


## The objects with physics stay where they are put while the mode is open.
static func _hold_still(node: Node, still: bool) -> void:
	if node is Prop:
		node.set_physics_process(not still)
		(node as Prop).freeze = still


func _fly(delta: float) -> void:
	if Input.is_key_pressed(KEY_CTRL):
		return  # Ctrl+S saves, it does not fly back
	var keys := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var rise := 0.0
	if Input.is_physical_key_pressed(KEY_E) or Input.is_physical_key_pressed(KEY_SPACE):
		rise += 1.0
	if Input.is_physical_key_pressed(KEY_Q):
		rise -= 1.0
	var way := _camera.global_basis * Vector3(keys.x, 0.0, keys.y) + Vector3.UP * rise
	var speed := FAST_FLY_SPEED if Input.is_key_pressed(KEY_SHIFT) else FLY_SPEED
	_camera.global_position += way.limit_length() * speed * delta


func _on_button(button: MouseButton) -> void:
	match button:
		MOUSE_BUTTON_LEFT:
			if _held.is_empty():
				_take(_looked_at())
			else:
				_drop()
		MOUSE_BUTTON_RIGHT:
			_cancel()
		MOUSE_BUTTON_WHEEL_UP:
			_turn(1.0)
		MOUSE_BUTTON_WHEEL_DOWN:
			_turn(-1.0)


## True when the key means something here.
func _on_key(key: InputEventKey) -> bool:
	if not _held.is_empty() and _nudged(key.keycode):
		return true
	if key.echo:
		return false  # only the arrows repeat while held
	if key.ctrl_pressed:
		return _on_ctrl_key(key.keycode)
	match key.keycode:
		KEY_TAB:
			_open_palette()
		KEY_DELETE:
			_delete()
		KEY_ESCAPE:
			if _held.is_empty():
				return false  # the Esc menu
			_cancel()
		_:
			return false
	return true


func _on_ctrl_key(keycode: Key) -> bool:
	match keycode:
		KEY_S:
			_drop()
			_hud.tell(_file.save())
		KEY_Z:
			_undo()
		KEY_Y:
			_redo()
		KEY_D:
			if _held.is_empty():
				_take_copy(_looked_at())
		_:
			return false
	return true


## The arrows move the piece 1 cm, seen from the camera, and Page Up and Down change its height.
func _nudged(keycode: Key) -> bool:
	var ways := {
		KEY_UP: Vector3.FORWARD,
		KEY_DOWN: Vector3.BACK,
		KEY_LEFT: Vector3.LEFT,
		KEY_RIGHT: Vector3.RIGHT,
		KEY_PAGEUP: Vector3.UP,
		KEY_PAGEDOWN: Vector3.DOWN,
	}
	if not ways.has(keycode):
		return false
	var flat := Basis(Vector3.UP, snappedf(_camera.rotation.y, PI / 2.0))
	_nudge += flat * (ways[keycode] as Vector3) * BuildRules.FINE_STEP
	return true


func _turn(steps: float) -> void:
	if _held.is_empty():
		return
	if _support.support == MapPieces.Support.WALL:
		_hud.tell("Peça de parede gira sozinha, para ficar de costas para a parede.")
		return
	var step := BuildRules.FINE_TURN if Input.is_key_pressed(KEY_ALT) else BuildRules.TURN
	_angle += deg_to_rad(step) * steps


func _looked_at() -> Node3D:
	return _pieces.looked_at(_camera.global_position, -_camera.global_basis.z)


func _open_palette() -> void:
	_cancel()
	var labels := PackedStringArray()
	for entry in PALETTE:
		labels.append(entry.label)
	_hud.open_palette(labels)


func _on_picked(index: int) -> void:
	var entry := PALETTE[index]
	if entry.has("scene"):
		_take_scene(entry)
		return
	for main in _pieces.mains():
		if str(main.name).rstrip(DIGITS) == entry.copy:
			_take_copy(main)
			return
	_hud.tell("Não há nenhuma peça dessas no mapa para copiar.")


## Takes a piece of the map, with what is on top of it (F24-A).
func _take(main: Node3D) -> void:
	if main == null:
		return
	var nodes := _pieces.nodes_of(main)
	_support = _pieces.support_of(MapPieces.box_of(nodes))
	nodes.append_array(_pieces.on_top_of(main))
	for node in nodes:
		_held_homes.append(_home_of(node, node.get_index()))
	_hold(nodes, {})


## Takes a copy of a piece of the map, with a name of its own.
func _take_copy(main: Node3D) -> void:
	if main == null:
		return
	var originals := _pieces.nodes_of(main)
	_support = _pieces.support_of(MapPieces.box_of(originals))
	var new_name := BuildRules.copy_name(main.name, MapPieces.names_in(main.get_parent()))
	var copies: Array[Node3D] = []
	var paths := PackedStringArray()
	for original in originals:
		var twin := original.duplicate() as Node3D
		twin.name = new_name + str(original.name).trim_prefix(main.name)
		twin.transform = original.global_transform
		_hand.add_child(twin)
		copies.append(twin)
		paths.append(_pieces.path_of(original))
		_held_homes.append(_home_of(original, -1))
	_hold(copies, {"paths": paths})


## Takes a new piece made from a scene.
func _take_scene(entry: Dictionary) -> void:
	var path := "res://game/world/%s.tscn" % entry.scene
	var piece := (load(path) as PackedScene).instantiate() as Node3D
	var parent := furniture.get_node(entry.parent as String)
	piece.name = BuildRules.copy_name(entry.name + "0", MapPieces.names_in(parent))
	_hand.add_child(piece)
	_support = {"support": MapPieces.Support.FLOOR, "anchor": Vector3.ZERO, "normal": Vector3.UP}
	_held_homes.append({"parent": parent, "index": -1, "collides": false})
	_hold([piece], {"scene": path})


static func _home_of(node: Node3D, index: int) -> Dictionary:
	var collides := node is CSGShape3D and (node as CSGShape3D).use_collision
	return {"parent": node.get_parent(), "index": index, "collides": collides}


## In the hand, a piece has no collision, so the crosshair sees the floor behind it.
func _hold(nodes: Array[Node3D], source: Dictionary) -> void:
	_held = nodes
	_held_source = source
	_held_from.clear()
	_angle = 0.0
	_nudge = Vector3.ZERO
	_taken_from = _camera.global_transform
	_following = not source.is_empty()
	for node in nodes:
		_held_from.append(node.global_transform)
		if node.get_parent() != _hand:
			node.reparent(_hand)
		if node is CSGShape3D:
			(node as CSGShape3D).use_collision = false
		_hold_still(node, true)


## The piece follows the crosshair, on the grid unless Alt is held (N89-A).
func _carry() -> void:
	var from := _camera.global_position
	var way := -_camera.global_basis.z
	if not _following:
		var flown := from.distance_to(_taken_from.origin)
		var turned := way.angle_to(-_taken_from.basis.z)
		_following = flown > STILL_DISTANCE or turned > STILL_TURN
		if not _following:  # only turned or nudged, in its place
			_move_held(_support.anchor, _angle)
			return
	var hit := _pieces.cast(from, from + way * MapPieces.REACH)
	if hit.is_empty():
		return
	var spot := _pieces.place_for(_support.support, hit, MapPieces.box_of(_held))
	if spot.is_empty():
		return
	var on_wall: bool = _support.support == MapPieces.Support.WALL
	var angle := BuildRules.wall_turn(_support.normal, spot.wall) if on_wall else _angle
	_move_held(spot.place, angle)
	if not Input.is_key_pressed(KEY_ALT):
		var place := _held[0].global_position - _nudge
		var snapped := BuildRules.snapped_place(place, spot.wall)
		if on_wall:
			snapped.y = snappedf(snapped.y, BuildRules.GRID)
		for node in _held:
			node.global_position += snapped - place


func _move_held(place: Vector3, angle: float) -> void:
	var target := BuildRules.moved(_held_from[0], _support.anchor, place + _nudge, angle)
	var change := target * _held_from[0].affine_inverse()
	for index in _held.size():
		_held[index].global_transform = change * _held_from[index]


## Leaves the piece where it is, and writes the change in the text of the map.
func _drop() -> void:
	if _held.is_empty():
		return
	var is_new := not _held_source.is_empty()
	if not is_new and _held[0].global_transform.is_equal_approx(_held_from[0]):
		_cancel()  # nothing changed
		return
	var scene := SceneText.new(_file.text)
	var changes: Array[Dictionary] = []
	for index in _held.size():
		var node := _held[index]
		_put_back(node, _held_homes[index])
		var path := _pieces.path_of(node)
		if _held_source.has("paths"):
			scene.copy(_held_source.paths[index], node.name, node.transform)
		elif is_new:
			scene.add_instance(path.get_base_dir(), node.name, _held_source.scene, node.transform)
		else:
			scene.set_transform(path, node.transform)
		var parent_place := (node.get_parent() as Node3D).global_transform
		var before := parent_place.affine_inverse() * _held_from[index]
		changes.append(BuildHistory.change(node, "add" if is_new else "move", before))
	_let_go()
	_record(scene.to_text(), changes)


## Nothing happened: a piece of the map goes back, and a new one goes away.
func _cancel() -> void:
	for index in _held.size():
		var node := _held[index]
		if _held_source.is_empty():
			node.global_transform = _held_from[index]
			_put_back(node, _held_homes[index])
		else:
			node.free()
	_let_go()


func _let_go() -> void:
	_held = []
	_held_homes.clear()
	_held_source = {}


static func _put_back(node: Node3D, home: Dictionary) -> void:
	node.reparent(home.parent)
	if home.index != -1:
		(home.parent as Node).move_child(node, home.index)
	if node is CSGShape3D:
		(node as CSGShape3D).use_collision = home.collides


## Takes the piece under the crosshair, or the one in the hand, out of the map.
func _delete() -> void:
	var main := _looked_at() if _held.is_empty() else _held[0]
	var was_new := not _held_source.is_empty()
	_cancel()
	if main == null or was_new:
		return
	var scene := SceneText.new(_file.text)
	var changes: Array[Dictionary] = []
	for node in _pieces.nodes_of(main):
		scene.remove(_pieces.path_of(node))
		changes.append(BuildHistory.change(node, "remove", node.transform))
	for change in changes:
		(change.parent as Node).remove_child(change.node)
	_record(scene.to_text(), changes)
	_hud.tell("Apaguei %s. Ctrl+Z desfaz." % main.name)


func _record(after: String, changes: Array[Dictionary]) -> void:
	_history.record(_file.text, after, changes)
	_file.text = after


func _undo() -> void:
	if not _held.is_empty():
		_cancel()
	elif _history.can_undo():
		_file.text = _history.undo()
	else:
		_hud.tell("Nada para desfazer.")


func _redo() -> void:
	_cancel()
	if _history.can_redo():
		_file.text = _history.redo()
	else:
		_hud.tell("Nada para refazer.")


## The lines around each part of the piece.
func _draw_boxes(nodes: Array[Node3D], color: Color) -> void:
	var lines := _outline.mesh as ImmediateMesh
	lines.clear_surfaces()
	var corners := PackedVector3Array()
	for node in nodes:
		for visual in MapPieces.visuals_of(node):
			corners.append_array(BuildRules.edges(visual.get_aabb(), visual.global_transform))
	if corners.is_empty():
		return
	lines.surface_begin(Mesh.PRIMITIVE_LINES)
	lines.surface_set_color(color)
	for corner in corners:
		lines.surface_add_vertex(corner)
	lines.surface_end()
