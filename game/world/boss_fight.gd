class_name BossFight
extends Node3D
## The fight against Fabiano (RF-35), after the [Siege], inside the same fence. It knows nothing of
## the map: the origin is on the ground, in the middle of the circle. He walks and hits by himself:
## see [Fabiano].
## On the server: his health in three phases (N308-A), the shield, which falls for a while when the
## three boxes are broken (N301-A, N309-A), and the prize (N312-A). The Synchronizer sends all of it
## to every PC, which shows the boxes, the shield and the bar on the screen (H74-A).

signal passed  ## Server only: he lost a phase, and another one starts.
signal fell  ## Server only: he was defeated.

const TRIES := 12  # places drawn for each box
const MAP_SLACK := 0.4  # m from the navigation map: farther, it would be inside something
const BLUE := Color(0.35, 0.65, 1.0)
const RED := Color(0.9, 0.2, 0.17)
const SHIELD_FALLS := preload("res://assets/sounds/safe_open.ogg")
const SHIELD_RISES := preload("res://assets/sounds/upgrade_ready.ogg")

## m from the middle to the fence.
@export var radius := 15.0

## Set by the server only, like all below.
var phase := 0:
	set(value):
		phase = value
		_show_bar()
var full := 1
var health := 0:
	set(value):
		health = value
		_show_bar()
var shielded := true:
	set = _set_shielded
var box_full := 1
## In the space of this node; the two are empty out of the fight, and always whole new arrays, for
## the Synchronizer to see the change.
var box_spots := PackedVector3Array():
	set(value):
		box_spots = value
		_show_boxes()
var box_health := PackedInt32Array():
	set(value):
		box_health = value
		_show_boxes()

var _shield_left := 0.0  # server only, like the one below
var _lies := 0.0

@onready var fabiano: Fabiano = $Fabiano
@onready var _boxes: Array[Node] = $Boxes.get_children()
@onready var _bar: Control = $Hud/Bar
@onready var _parts: Array[Node] = $Hud/Bar/Parts.get_children()
@onready var _hint: Control = $Hud/Bar/Hint
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	fabiano.target.hurt.connect(_on_fabiano_hurt)
	for index in _boxes.size():
		(_boxes[index] as PowerBox).hurt.connect(_on_box_hurt.bind(index))
	show_targets()
	_show_boxes()
	_show_bar()


## Server only, with [param players] in the match.
func begin(players: int) -> void:
	full = FabianoRules.full_health(players)
	box_full = FabianoRules.box_health(players)
	phase = 0
	health = full
	_lies = 0.0
	_raise_shield()
	fabiano.begin()


## Server only: out of the match at once.
func stop() -> void:
	fabiano.stop()
	_take_boxes_away()


## The players standing inside the fence.
func standing() -> Array[Player]:
	var found: Array[Player] = []
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		if player.health.is_standing():
			if SiegeRules.is_inside(to_local(player.global_position), radius):
				found.append(player)
	return found


func _physics_process(delta: float) -> void:
	if not multiplayer.is_server():
		return
	if _lies > 0.0:
		_lies -= delta
		if _lies <= 0.0:
			stop()
	if fabiano.is_fighting() and not shielded:
		_shield_left -= delta
		if _shield_left <= 0.0:
			_raise_shield()


## Server only: with three new boxes (N309-A).
func _raise_shield() -> void:
	var turn := randf() * TAU
	var spots := PackedVector3Array()
	var whole := PackedInt32Array()
	for index in FabianoRules.BOXES:
		spots.append(_free_spot(index, turn))
		whole.append(box_full)
	box_spots = spots
	box_health = whole
	shielded = true


func _free_spot(index: int, turn: float) -> Vector3:
	var map := get_world_3d().navigation_map
	var spot := FabianoRules.box_spot(index, turn, 0.5)
	for _try in TRIES:
		spot = FabianoRules.box_spot(index, turn, randf())
		if NavigationServer3D.map_get_iteration_id(map) == 0:
			break
		var at := to_global(spot)
		var near := NavigationServer3D.map_get_closest_point(map, at)
		if Vector2(near.x - at.x, near.z - at.z).length() <= MAP_SLACK:
			break
	return spot


func _take_boxes_away() -> void:
	box_health = PackedInt32Array()
	box_spots = PackedVector3Array()


func _on_box_hurt(amount: int, index: int) -> void:
	var now := box_health.duplicate()
	now[index] = maxi(0, now[index] - amount)
	box_health = now
	if box_health.count(0) == box_health.size():
		_shield_left = FabianoRules.SHIELD_DOWN
		shielded = false


## The shield comes back as soon as a phase ends (N365-A).
func _on_fabiano_hurt(amount: int) -> void:
	health = FabianoRules.after_hit(health, amount, phase, full)
	if health > FabianoRules.floor_of(phase, full):
		return
	if phase < FabianoRules.PHASES - 1:
		phase += 1
		_raise_shield()
		fabiano.rise()
		passed.emit()
		return
	_lies = FabianoRules.LIES
	fabiano.fall()
	_take_boxes_away()
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		player.wallet.earn(FabianoRules.PRIZE)
		player.gun.fill_up()
	fell.emit()


## On every PC: who the shots hurt now.
func show_targets() -> void:
	if not is_node_ready():
		return
	var fighting := fabiano.is_fighting()
	fabiano.target.open = fighting and not shielded
	fabiano.show_shield(fighting and shielded)
	_show_bar()


func _set_shielded(value: bool) -> void:
	var changed := value != shielded
	shielded = value
	show_targets()
	if changed and is_node_ready() and fabiano.is_fighting() and not Network.dedicated:
		_sound.stream = SHIELD_RISES if shielded else SHIELD_FALLS
		_sound.pitch_scale = 0.6 if shielded else 0.8
		_sound.play()


func _show_boxes() -> void:
	if not is_node_ready():
		return
	for index in _boxes.size():
		var box := _boxes[index] as PowerBox
		var here := index < mini(box_spots.size(), box_health.size())
		if here:
			box.position = box_spots[index]
			box.rotation.y = atan2(box.position.x, box.position.z)
		box.show_health(here, box_health[index] / float(box_full) if here else 0.0)


## Three parts, one for each phase, that empty from the right: blue while the shield is on (H74-A).
func _show_bar() -> void:
	if not is_node_ready():
		return
	_bar.visible = fabiano.is_fighting() and not Network.dedicated
	_hint.visible = shielded and phase == 0 and health == full
	for index in _parts.size():
		var part := _parts[index] as ProgressBar
		part.value = FabianoRules.share(health, _parts.size() - 1 - index, full)
		part.modulate = BLUE if shielded else RED
