class_name MenuBackdrop
extends Node3D
## The office behind the main menu (X133-C, X135-A, X136-A, X137-Ok): a camera of its own walks
## slowly through short shots of the map, with the screen going dark between them, and the
## character picked in the menu stands still in each one, with the flashlight on (X134-A). A weak
## light in front of the character keeps it visible in the dark rooms of the night.
## Only on this PC: nothing here goes through the network. It stops when the match starts.
## Until it starts, the screen stays dark: the test of the bus and the dedicated server never
## start it.

## The shots, in order (X135-A). The camera starts at "from", moves along "direction" and keeps
## looking at "look". The character stands at "stand", facing "face" (X136-A). Everything stays
## on the right of the screen: the column of the menu covers the left (X132-A).
const SHOTS: Array[Dictionary] = [
	{  # the sign of the hall
		"from": Vector3(0.3, 1.6, 8),
		"direction": Vector3(0, 0, -1),
		"look": Vector3(-0.4, 1.9, 0),
		"stand": Vector3(1.3, 0, 2.2),
		"face": Vector3(-0.6, 0, 4.5),
	},
	{  # the long table
		"from": Vector3(5.3, 1.8, 12.2),
		"direction": Vector3(0, 0, -1),
		"look": Vector3(2.4, 0.8, 4),
		"stand": Vector3(4.9, 0, 6.2),
		"face": Vector3(5.3, 0, 12),
	},
	{  # the kitchen, with its logo
		"from": Vector3(1.8, 1.2, -7.2),
		"direction": Vector3(1, 0, 0),
		"look": Vector3(1, 0.6, -11.2),
		"stand": Vector3(3.6, -0.54, -9.6),
		"face": Vector3(3.8, -0.54, -7.2),
	},
	{  # the balcony, in the rain
		"from": Vector3(-2.2, 1.6, 9.8),
		"direction": Vector3(0, 0, -1),
		"look": Vector3(-6, 1, 1.5),
		"stand": Vector3(-2.6, 0, 3.6),
		"face": Vector3(-3.8, 0, 7.5),
	},
]

const EFFECT_DISTANCE := 3.0  # m in front of the camera
const EFFECT_SCALE := 0.02
const EFFECT_TIME := 0.2  # s

var _time := 0.0  # s since the tour started
var _body: Node3D  # the model of the character

@onready var _camera: Camera3D = $Camera
@onready var _stand: Node3D = $Stand  # the character and the flashlight
@onready var _shade: ColorRect = $Shade/Rect  # the dark between the shots


func _ready() -> void:
	set_process(false)


## Starts the tour from the first shot, with [param character] (an index of
## [constant PlayerRules.CHARACTERS]).
func start(character: int) -> void:
	show_character(character)
	_time = 0.0
	_camera.current = true
	_stand.show()
	_show_time()
	set_process(true)
	_prepare_effects()


## The match started: the camera, the character and the dark leave the screen.
func stop() -> void:
	set_process(false)
	_camera.current = false
	_stand.hide()
	_shade.hide()


## Puts [param character] in the shots, in the place of the one there before (X134-A).
func show_character(character: int) -> void:
	if _body:
		_body.queue_free()
		_body = null
	if not CharacterModel.has_model(character):
		return
	var data: Dictionary = CharacterModel.MODELS[character]
	_body = (data.scene as PackedScene).instantiate() as Node3D
	_body.scale = Vector3.ONE * data.height / data.file_height
	_body.rotation.y = PI  # the file faces +Z, and the front of a node is -Z
	_stand.add_child(_body)
	var idle_name: String = data.clip_names.get(
		CharacterRules.Clip.IDLE, CharacterModel.CLIP_NAMES[CharacterRules.Clip.IDLE]
	)
	var clips := _body.get_node("AnimationPlayer") as AnimationPlayer
	clips.get_animation(idle_name).loop_mode = Animation.LOOP_LINEAR
	clips.play(idle_name)


## The first time a PC draws the [Corn], the [Mist], a [BurstCloud] or any other of these, the game
## stops for a moment while the video card gets ready for it. Draws tiny ones here, with the screen
## still dark, so that it does not happen in the first blast of a match.
func _prepare_effects() -> void:
	var glow := MeshInstance3D.new()  # the shine of an upgraded gun
	glow.mesh = BoxMesh.new()
	glow.material_overlay = UpgradeGlow.material()
	var effects: Array[Node3D] = [
		BurstCloud.new(),
		PaperBlast.new(),
		Overload.make_bar(),
		glow,
		Corn.sample(),
		WireFence.sample(),
		Mist.sample(),
		Breeze.sample(),
		Rainfall.sample(),
		FireTrap.sample(),
		RackLights.sample(),
		LureTrap.sample(),
		MuzzleFlash.sample(),
		Bullets.sample(),
		Grenades.sample(),
		HealBeam.sample(),
		RallyWave.sample(),
		StreetTree.sample(),
		RoadEdges.sample(),
		FabianoBody.sample(),
		ElectricRing.sample(),
		DangerSpot.sample(),
		DangerSpot.make_rock(),
		FabianoFlesh.sample(),
		preload("res://game/world/barrier_model.tscn").instantiate() as Node3D,
		preload("res://game/world/turret_model.tscn").instantiate() as Node3D,
	]
	for effect in effects:
		effect.position = Vector3.FORWARD * EFFECT_DISTANCE
		effect.scale = Vector3.ONE * EFFECT_SCALE
		_camera.add_child(effect)
	await get_tree().create_timer(EFFECT_TIME).timeout
	for effect in effects:
		effect.queue_free()


func _process(delta: float) -> void:
	_time = fmod(_time + delta, MenuShotRules.SHOT_SECONDS * SHOTS.size())
	_show_time()


func _show_time() -> void:
	var shot := SHOTS[MenuShotRules.shot(_time, SHOTS.size())]
	var direction: Vector3 = shot.direction
	_camera.position = shot.from + direction.normalized() * MenuShotRules.travel(_time)
	_camera.look_at(shot.look)
	_stand.position = shot.stand
	_stand.look_at(Vector3(shot.face.x, shot.stand.y, shot.face.z))
	_shade.color.a = MenuShotRules.darkness(_time)
