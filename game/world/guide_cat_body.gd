class_name GuideCatBody
extends Node3D
## How the [GuideCat] looks, on every PC: see-through and bluish, with a weak glow (X268-A). It
## faces +Z, with the feet on the origin.
## Its model has no clip only to sit: it sits in the middle of [constant SIT_CLIP], and then licks
## a paw. So the body goes straight to that moment, stays there, and licks the paw now and then.

const MODEL := preload("res://assets/cat/cat.glb")
const SOUL := preload("res://game/world/cat_soul.gdshader")
const SIZE := 0.65  # of the model, which is 1 m long with the tail
const FEET := 0.386  # m from the middle of the model, its origin, to its feet
const RUN_CLIP := &"Running"  # at the speed it goes, the clip that walks looks slow
const WAIT_CLIP := &"cat_idle"
const SIT_CLIP := &"cat_idle1"
const SIT_AT := 3.6  # s of the clip: sitting up
const LICK_END := 5.6  # s: before it gets up
const STILL_TIME := 4.0  # s sitting still before each time it licks the paw
const BLEND := 0.35  # s from one pose into the next

var _soul := ShaderMaterial.new()
var _clips: AnimationPlayer
var _mood := GuideRules.Mood.HIDDEN
var _still := 0.0  # s sitting still
var _licking := false


func _ready() -> void:
	var model := MODEL.instantiate() as Node3D
	model.scale = Vector3.ONE * SIZE
	model.position.y = FEET * SIZE
	add_child(model)
	_clips = model.find_child("AnimationPlayer")
	for clip: StringName in [RUN_CLIP, WAIT_CLIP]:
		_clips.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	_soul.shader = SOUL
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var skin := mesh.mesh.surface_get_material(0) as BaseMaterial3D
		_soul.set_shader_parameter("skin", skin.albedo_texture)
		mesh.material_override = _soul
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func act(mood: GuideRules.Mood) -> void:
	if mood == _mood:
		return
	_mood = mood
	match mood:
		GuideRules.Mood.WALKING:
			_clips.play(RUN_CLIP, BLEND)
		GuideRules.Mood.WAITING:
			_clips.play(WAIT_CLIP, BLEND)
		GuideRules.Mood.SITTING:
			_sit()


func fade(alpha: float) -> void:
	_soul.set_shader_parameter("strength", alpha)


func _process(delta: float) -> void:
	if _mood != GuideRules.Mood.SITTING:
		return
	if _licking:
		if not _clips.is_playing():
			_sit()
		return
	_still += delta
	if _still >= STILL_TIME:
		_licking = true
		_clips.play_section(SIT_CLIP, SIT_AT, LICK_END)


## Speed 0 holds the pose, and the blend into it still runs.
func _sit() -> void:
	_licking = false
	_still = 0.0
	_clips.play_section(SIT_CLIP, SIT_AT, LICK_END, BLEND, 0.0)
