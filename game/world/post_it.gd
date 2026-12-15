class_name PostIt
extends MeshInstance3D
## One sticky note of the Daily (PES-36, N72-C): flies from the gun to where its pellet hit,
## sticks there for 5 s and fades away (N73-B, N77-B). It goes along with what it hit: a door
## that opens, or the closest bone of a zombie, also when it falls (N74-A). If that goes away,
## so does the note. Only a picture on this PC: nothing collides with it.

const LIFT := 0.01  # m off the surface, so the two do not flicker into each other
## m at most from the bone: the shape of a zombie that the shots see is wider than its body.
const BODY_RADIUS := 0.15

var _from := Vector3.ZERO
var _anchor: Node3D = null  # what it goes along with: a Skeleton3D, or what the pellet hit
var _bone := -1  # the bone of the skeleton, or -1
var _place := Transform3D.IDENTITY  # where it sticks, seen from the anchor
var _distance := 0.0
var _time := 0.0  # s in the air
var _stuck := 0.0  # s stuck
var _sticks := true  # false when the pellet hit nothing: it goes away at the end of the way


## A note from [param from] to [param target], turned to [param normal], rolled by
## [param roll] radians. [param collider] is what the pellet hit, or null with nothing.
func throw(from: Vector3, target: Vector3, normal: Vector3, roll: float, collider: Node3D) -> void:
	_from = from
	_anchor = collider
	_sticks = collider != null
	var zombie := Zombie.hit_by(collider)
	if zombie != null:
		_anchor = zombie.skeleton()
		_bone = _closest_bone(_anchor as Skeleton3D, target)
		var middle := _anchor_transform().origin
		target = middle + (target - middle).limit_length(BODY_RADIUS)
	var up := Vector3.RIGHT if absf(normal.y) > 0.9 else Vector3.UP
	var turned := Basis.looking_at(-normal, up) * Basis(Vector3.BACK, roll)
	var stuck_at := Transform3D(turned, target + normal * LIFT)
	_place = _anchor_transform().affine_inverse() * stuck_at
	_distance = from.distance_to(target)
	global_transform = Transform3D(turned, from)


func _process(delta: float) -> void:
	if _sticks and not is_instance_valid(_anchor):
		queue_free()  # the zombie it was on went away
		return
	var at := _anchor_transform() * _place
	_time += delta
	var way := PostItRules.flight(_time, _distance)
	global_transform = Transform3D(at.basis.orthonormalized(), _from.lerp(at.origin, way))
	if way < 1.0:
		return
	_stuck += delta
	if not _sticks or _stuck >= PostItRules.STICK_TIME:
		queue_free()
		return
	var opacity := PostItRules.opacity(_stuck)
	if opacity < 1.0:
		_fade(opacity)


## The material is the same for every note of its color until this one starts to fade.
func _fade(opacity: float) -> void:
	var own := material_override as StandardMaterial3D
	if own.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
		own = own.duplicate()
		own.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material_override = own
	own.albedo_color.a = opacity


func _anchor_transform() -> Transform3D:
	if _anchor == null:
		return Transform3D.IDENTITY
	if _bone >= 0:
		return _anchor.global_transform * (_anchor as Skeleton3D).get_bone_global_pose(_bone)
	return _anchor.global_transform


func _closest_bone(skeleton: Skeleton3D, point: Vector3) -> int:
	var local := skeleton.global_transform.affine_inverse() * point
	var best := -1
	var best_distance := INF
	for bone in skeleton.get_bone_count():
		var distance := local.distance_to(skeleton.get_bone_global_pose(bone).origin)
		if distance < best_distance:
			best = bone
			best_distance = distance
	return best
