class_name GuideCat
extends Node3D
## The soul of a cat that guides the group to the next clue of a puzzle (RF-30, N285-A). There is
## one for the whole match, and it knows nothing of the map: it finds the [RegionPuzzle]s by their
## group, and each one says where its clues are. It has no collision: the shots go through it, and
## the zombies ignore it (N286-A). The origin of this node stays at the origin of the map.
## On the server: when it comes, the way and the steps, along the navigation map of the zombies.
## The Synchronizer sends where it is and what it is doing.
## On every PC: the body follows that place smoothly; the fade and the meows are its own.

const GROUP := &"guide_cats"
const LOOK_AGAIN := 1.0  # s between two looks at the way: a door may have opened
const WAY_CHANGED := 1.5  # m: sitting, it gets up only for a way longer than this
const FLOOR_MASK := 1  # physics layer 1 (world)
const FOLLOW := 12.0  # how fast the body goes after its place
const TURN_SPEED := 9.0
const FADE_TIME := 0.8  # s to appear and to vanish

## Set by the server only. They come before the mood, so that it appears in the right place.
var place := Vector3.ZERO
var turn := 0.0
var mood := GuideRules.Mood.HIDDEN:
	set = _set_mood

var _puzzle: RegionPuzzle  # server only, like all the ones below
var _steps := 0
var _still := 0.0  # s with nothing new in the puzzle
var _goal := Vector3.INF  # the clue it goes to
var _shown: Array[Vector3] = []
var _seen := 0.0  # s with a player by the clue
var _path := PackedVector3Array()
var _look_wait := 0.0

var _alpha := 0.0
var _meow_wait := 0.0

@onready var _body: GuideCatBody = $Body
@onready var _meow: AudioStreamPlayer3D = $Body/Meow


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	_meow.unit_size = WorldSoundRules.UNIT_SIZE
	_meow.max_distance = WorldSoundRules.RANGE
	_body.visible = false


## Server only, at a new match.
func clear() -> void:
	_puzzle = null
	_forget(0.0)


func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		_guide(delta)


func _guide(delta: float) -> void:
	var people := _people()
	_choose_puzzle(people)
	if _puzzle == null:
		return
	var clues := _puzzle.clues()
	var steps := _puzzle.steps()
	if mood == GuideRules.Mood.HIDDEN:
		_still = 0.0 if steps > _steps else _still + delta
		if _still >= GuideRules.PATIENCE:
			_come(people, clues)
	elif GuideRules.closest(place, people) > GuideRules.LOST:
		_forget(GuideRules.PATIENCE - GuideRules.LOST_TIME)
	else:
		_check_clue(people, clues, delta)
		_move(people, delta)
	_steps = steps


## The players it may guide: standing, and not in the bus.
func _people() -> Array[Vector3]:
	var people: Array[Vector3] = []
	for player: Player in get_tree().get_nodes_in_group(Player.GROUP):
		if player.health.is_standing() and not player.riding:
			people.append(player.global_position)
	return people


## Who is where there is nothing to do now does not count: the cat goes with the others.
func _choose_puzzle(people: Array[Vector3]) -> void:
	var puzzles: Array[RegionPuzzle] = []
	var middles: Array[Vector3] = []
	for puzzle: RegionPuzzle in get_tree().get_nodes_in_group(RegionPuzzle.GROUP):
		puzzles.append(puzzle)
		middles.append(puzzle.global_position)
	var regions: Array[int] = []
	for person in people:
		var region := GuideRules.region_of(person, middles)
		if region >= 0 and not puzzles[region].clues().is_empty():
			regions.append(region)
	var best := GuideRules.busiest(regions, puzzles.find(_puzzle))
	var chosen: RegionPuzzle = puzzles[best] if best >= 0 else null
	if chosen == _puzzle:
		return
	_puzzle = chosen
	_forget(0.0)


## It vanishes. [param still] says how much of the wait to come back is already over.
func _forget(still: float) -> void:
	mood = GuideRules.Mood.HIDDEN
	_still = still
	_goal = Vector3.INF
	_shown.clear()
	_path.clear()


## It appears a little ahead of the player who is closest to a clue, already on the way.
func _come(people: Array[Vector3], clues: Array[Vector3]) -> void:
	var from := people[0]
	for person in people:
		if GuideRules.closest(person, clues) < GuideRules.closest(from, clues):
			from = person
	var goal := clues[GuideRules.next_clue(clues, [], from)]
	var way := _way(from, goal)
	if way.is_empty():
		_still = GuideRules.PATIENCE - GuideRules.LOST_TIME  # no way there now: it tries again
		return
	way = GuideRules.advance(way, GuideRules.COMES_AT)
	_goal = goal
	_seen = 0.0
	_path = way
	_look_wait = LOOK_AGAIN
	_stand(way[0])
	mood = GuideRules.Mood.WALKING


## Goes to another clue when this one was used, or was shown for long enough.
func _check_clue(people: Array[Vector3], clues: Array[Vector3], delta: float) -> void:
	# With every clue shown, it goes to the puzzle itself, and then round them again.
	var at_puzzle := GuideRules.next_clue(clues, _shown, place) < 0
	if GuideRules.has_clue(clues, _goal) or at_puzzle:
		var by_it := GuideRules.closest(place, people) <= GuideRules.NEAR
		if mood == GuideRules.Mood.SITTING and by_it:
			_seen += delta
		if _seen < _puzzle.clue_time():
			return
		_shown.append(_goal)
	if at_puzzle:
		_shown.clear()
	var next := GuideRules.next_clue(clues, _shown, place)
	_goal = clues[next] if next >= 0 else _puzzle.front()  # all of them shown
	_seen = 0.0
	_look_wait = 0.0
	mood = GuideRules.Mood.WALKING


func _move(people: Array[Vector3], delta: float) -> void:
	_look_wait -= delta
	if _look_wait <= 0.0:
		_look_wait = LOOK_AGAIN
		var way := _way(place, _goal)
		var sitting := mood == GuideRules.Mood.SITTING
		if not sitting or GuideRules.length(way) > WAY_CHANGED:
			_path = way
	if _path.size() < 2:
		_face_closest(people)
		mood = GuideRules.Mood.SITTING
		return
	var distance := GuideRules.closest(place, people)
	var ahead := GuideRules.closest(_goal, people) < _goal.distance_to(place)
	if not ahead and GuideRules.must_wait(mood == GuideRules.Mood.WAITING, distance):
		_face_closest(people)
		mood = GuideRules.Mood.WAITING
		return
	_path = GuideRules.advance(_path, GuideRules.SPEED * delta)
	_face(_path[0])
	_stand(_path[0])
	mood = GuideRules.Mood.WALKING


## The way from [param from] to just before [param goal]; empty when there is none.
func _way(from: Vector3, goal: Vector3) -> PackedVector3Array:
	var map := get_world_3d().navigation_map
	var way := NavigationServer3D.map_get_path(map, from, goal, true)
	return GuideRules.shorten(way, GuideRules.SHORT)


## The navigation map is a little over the floor: a ray finds the floor itself.
func _stand(at: Vector3) -> void:
	var query := PhysicsRayQueryParameters3D.create(
		at + Vector3.UP * 0.5, at + Vector3.DOWN * 0.5, FLOOR_MASK
	)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	place = hit.get("position", at)


func _face(point: Vector3) -> void:
	var way := point - place
	if Vector2(way.x, way.z).length() > 0.01:
		turn = atan2(way.x, way.z)


## It looks back at who follows it.
func _face_closest(people: Array[Vector3]) -> void:
	var distance := GuideRules.closest(place, people)
	for person in people:
		if person.distance_to(place) <= distance:
			_face(person)


func _set_mood(value: GuideRules.Mood) -> void:
	if value == mood:
		return
	var before := mood
	mood = value
	if not is_node_ready():
		return
	if before == GuideRules.Mood.HIDDEN:
		_body.position = place
		_body.rotation.y = turn
		_meow_wait = 0.0
	elif mood == GuideRules.Mood.SITTING:
		_meow_wait = 0.0
	if mood != GuideRules.Mood.HIDDEN:
		_body.act(mood)


func _process(delta: float) -> void:
	var here := mood != GuideRules.Mood.HIDDEN
	_alpha = move_toward(_alpha, 1.0 if here else 0.0, delta / FADE_TIME)
	_body.visible = _alpha > 0.0 and not Network.dedicated
	if not _body.visible:
		return
	_body.fade(_alpha)
	if not here:
		return
	_body.position = _body.position.lerp(place, 1.0 - exp(-FOLLOW * delta))
	_body.rotation.y = lerp_angle(_body.rotation.y, turn, 1.0 - exp(-TURN_SPEED * delta))
	_meow_wait -= delta
	if _meow_wait <= 0.0:
		_meow_wait = GuideRules.MEOW_GAP
		_meow.play()
