class_name CharacterModel
extends Node3D
## The 3D body of a player (PES-35): the model of the character picked in the menu, made
## with Meshy (X16-Ok), with its clips. Every PC picks the clip from what already reaches it
## (L16-Ok, N65-A): the position (still, walking, running, which way, in the air), "crouched"
## and the state (down). A character with no model yet keeps the capsule of the player
## (N64-A). Only the others see the body: the own PC does not build it (X63-A). HeldGun raises
## its right arm and puts in the hand what the player holds (X21-A, X81-C).

## The models, by index of [constant PlayerRules.CHARACTERS] (N64-A): the file, the height of
## the character (X60-A, N67-A), the height of the model in the file, in m, and the names of
## its clips that are not the ones in [constant CLIP_NAMES].
const MODELS := {
	0:
	{
		"scene": preload("res://assets/characters/bia.glb"),
		"height": 1.64,
		"file_height": 1.65,
		"clip_names": {CharacterRules.Clip.IDLE: "Idle"},
	},
	1:
	{
		"scene": preload("res://assets/characters/jobis.glb"),
		"height": 1.8,
		"file_height": 1.68,
		"clip_names": {},
	},
	2:
	{
		"scene": preload("res://assets/characters/joao.glb"),
		"height": 1.7,
		"file_height": 1.67,
		"clip_names": {CharacterRules.Clip.IDLE: "Idle"},
	},
	3:
	{
		"scene": preload("res://assets/characters/coronel.glb"),
		"height": 1.84,
		"file_height": 1.66,
		"clip_names": {CharacterRules.Clip.IDLE: "Idle"},
	},
}
## The names of the clips in the files of Meshy. Walking back is the forward walk played
## backwards (X72-A): the clip of the library walks back crouched.
const CLIP_NAMES := {
	CharacterRules.Clip.IDLE: "Idle_02",
	CharacterRules.Clip.WALK: "Walking",
	CharacterRules.Clip.WALK_BACK: "Walking",
	CharacterRules.Clip.RUN: "Running",
	CharacterRules.Clip.CROUCH_IDLE: "Cautious_Crouch_Walk_Forward",
	CharacterRules.Clip.CROUCH_WALK: "Cautious_Crouch_Walk_Forward",
	CharacterRules.Clip.JUMP: "Jump_Over_Obstacle_2",
	CharacterRules.Clip.DOWN: "SideLying_Reach_Help",
}
## m/s the feet of each moving clip ask for, measured on the Jobis (1.8 m): the clips speed
## up to the speed of the player (N63-C). The Bia (1.64 m) asks for ~4% less, which does not
## show: walking, the clips already play at the top speed.
const PACES := {
	CharacterRules.Clip.WALK: 1.31,
	CharacterRules.Clip.WALK_BACK: 1.31,
	CharacterRules.Clip.RUN: 3.4,
	CharacterRules.Clip.CROUCH_WALK: 1.1,
}
## The clips that repeat. The jump plays once; crouched still is one frame (N62-A).
const LOOPED := [
	CharacterRules.Clip.IDLE,
	CharacterRules.Clip.WALK,
	CharacterRules.Clip.WALK_BACK,
	CharacterRules.Clip.RUN,
	CharacterRules.Clip.CROUCH_WALK,
	CharacterRules.Clip.DOWN,
]
## The clips that carry the body away (root motion): they walk in place, as the zombie (X59-A).
## The jump carries the hips 3.1 m forward and 0.4 m up: the player already does both.
const IN_PLACE := [CharacterRules.Clip.CROUCH_WALK, CharacterRules.Clip.JUMP]
## The clips whose hips also keep their height (the legs still fold).
const KEEP_HEIGHT := [CharacterRules.Clip.JUMP]
const CROUCH_IDLE_TIME := 0.0  # s: the frame of the crouch walk shown crouched still (N62-A)
const HIPS_TRACK := ^"Armature/Skeleton3D:Hips"
const BLEND := 0.15  # s of the mix from one clip into the next
const HELD_GUN := preload("res://game/player/held_gun.tscn")  # the gun in the hand (X21-A)

var _player: Player
var _clips: AnimationPlayer
var _clip_names := {}  # CLIP_NAMES, with the names of this model
var _shown := -1  # the CharacterRules.Clip on the screen
var _last_position := Vector3.ZERO  # on the map or, riding, inside the bus
var _was_riding := false
var _motion := Vector3.ZERO  # m/s seen by this PC, averaged
var _jump_left := 0.0  # s of the jump still to show


func _ready() -> void:
	set_process(false)


## True when [param character] has a 3D body. The others keep the capsule (N64-A).
static func has_model(character: int) -> bool:
	return MODELS.has(character)


## Builds the model of [param character], which [method has_model], for [param player].
func build(player: Player, character: int) -> void:
	_player = player
	var data: Dictionary = MODELS[character]
	_clip_names = CLIP_NAMES.merged(data.clip_names, true)
	var model := (data.scene as PackedScene).instantiate() as Node3D
	model.scale = Vector3.ONE * data.height / data.file_height
	model.rotation.y = PI  # the file faces +Z, and the front of a node is -Z
	add_child(model)
	_clips = model.get_node("AnimationPlayer") as AnimationPlayer
	var skeleton := model.get_node("Armature/Skeleton3D") as Skeleton3D
	for clip in LOOPED:
		_animation(clip).loop_mode = Animation.LOOP_LINEAR
	for clip in IN_PLACE:
		_walk_in_place(_animation(clip), skeleton, KEEP_HEIGHT.has(clip))
	var held_gun := HELD_GUN.instantiate() as HeldGun
	add_child(held_gun)
	held_gun.build(player, skeleton, data.height)
	_last_position = player.global_position
	set_process(true)


func _process(delta: float) -> void:
	# Inside the bus, what counts is how she moves over its floor (K19-Ok).
	var ground := _player.ground()
	var place := ground.affine_inverse() * _player.global_position
	if _player.riding != _was_riding:
		_was_riding = _player.riding
		_last_position = place  # measured from somewhere else: not a real move
	var seen := ground.basis * (place - _last_position) / maxf(delta, 0.001)
	_last_position = place
	_motion = CharacterRules.average(_motion, seen, delta)
	var airborne := absf(_motion.y) > CharacterRules.AIR_SPEED
	if airborne and _shown != CharacterRules.Clip.JUMP:
		_jump_left = CharacterRules.JUMP_TIME
	_jump_left = maxf(0.0, _jump_left - delta)
	var facing := _player.global_basis
	var forward := _motion.dot(-facing.z)
	var side := _motion.dot(facing.x)
	var clip := CharacterRules.clip(
		_player.health.state == DownRules.State.DOWN,
		airborne,
		_jump_left,
		_player.crouched,
		forward,
		side
	)
	if clip != _shown:
		_play(clip)
	if PACES.has(clip):
		_clips.speed_scale = CharacterRules.play_speed(Vector2(forward, side).length(), PACES[clip])


func _play(clip: CharacterRules.Clip) -> void:
	var clip_name: String = _clip_names[clip]
	_clips.speed_scale = 1.0
	match clip:
		CharacterRules.Clip.CROUCH_IDLE:
			# Playing at speed 0, not paused: a paused clip stops the blend too, and the body
			# would keep the pose it had before crouching.
			_clips.play(clip_name, BLEND, 0.0)
			_clips.seek(CROUCH_IDLE_TIME, true)
		CharacterRules.Clip.WALK_BACK:
			_clips.play_backwards(clip_name, BLEND)
		CharacterRules.Clip.JUMP:
			_clips.play(clip_name, BLEND)
			_clips.speed_scale = _animation(clip).length / CharacterRules.JUMP_TIME
		_:
			_clips.play(clip_name, BLEND)
	_shown = clip


func _animation(clip: CharacterRules.Clip) -> Animation:
	return _clips.get_animation(_clip_names[clip])


## Takes off the hips the drift of a clip that carries the body away, along the floor, and
## with [param keep_height] also what they go up or down. The clip is the same for every
## player with this model: the first one fixes it, and the next ones find nothing left.
func _walk_in_place(animation: Animation, skeleton: Skeleton3D, keep_height: bool) -> void:
	var track := animation.find_track(HIPS_TRACK, Animation.TYPE_POSITION_3D)
	if track == -1:
		return
	var length := animation.length
	var start := animation.position_track_interpolate(track, 0.0)
	var drift := animation.position_track_interpolate(track, length) - start
	var up := (skeleton.global_basis.inverse() * Vector3.UP).normalized()  # in the skeleton
	for key in animation.track_get_key_count(track):
		var time := animation.track_get_key_time(track, key)
		var hips: Vector3 = animation.track_get_key_value(track, key)
		hips -= CharacterRules.clip_drift(drift, up, time, 0.0, length)
		if keep_height:
			hips -= CharacterRules.clip_rise(hips, start, up)
		animation.track_set_key_value(track, key, hips)
