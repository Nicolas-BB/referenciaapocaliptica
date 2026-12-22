class_name PostIt
extends MeshInstance3D
## One sticky note of the Sprint (PES-36, N79-A): flies from the block to where the shot hit,
## spinning like a shuriken, sticks there open for 5 s and fades away (N73-B, N77-B, N80-A).
## It goes along with what it hit: a door that opens, or the closest bone of a zombie, also
## when it falls (N78-A). If that goes away, so does the note. Only a picture on this PC:
## nothing collides with it.

const LIFT := 0.01  # m off the surface, so the two do not flicker into each other
## m at most from the bone: the shape of a zombie that the shots see is wider than its body.
const BODY_RADIUS := 0.15

var _from := Vector3.ZERO
var _anchor: Node3D = null  # what it goes along with: a Skeleton3D, or what the shot hit
var _bone := -1  # the bone of the skeleton, or -1
var _bone_pose := Transform3D.IDENTITY  # of that bone, with the swing of a hit (N112-A)
var _place := Transform3D.IDENTITY  # where it sticks, seen from the anchor
var _distance := 0.0
var _time := 0.0  # s in the air
var _stuck := 0.0  # s stuck
var _sticks := true  # false when the shot hit nothing: it goes away at the end of the way
var _direction := Vector3.FORWARD


## A note from [param from] to [param target], turned to [param normal], rolled by
## [param roll] radians. [param collider] is what the shot hit, or null with nothing.
func throw(from: Vector3, target: Vector3, normal: Vector3, roll: float, collider: Node3D) -> void:
	_from = from
	_anchor = collider
	_sticks = collider != null
	var zombie := Zombie.hit_by(collider)
	if zombie != null:
		_anchor = zombie.skeleton()
		var skeleton := _anchor as Skeleton3D
		_bone = _closest_bone(skeleton, target)
		_follow_bone()
		skeleton.skeleton_updated.connect(_follow_bone)
		var middle := _anchor_transform().origin
		target = middle + (target - middle).limit_length(BODY_RADIUS)
	var up := Vector3.RIGHT if absf(normal.y) > 0.9 else Vector3.UP
	var turned := Basis.looking_at(-normal, up) * Basis(Vector3.BACK, roll)
	var stuck_at := Transform3D(turned, target + normal * LIFT)
	_place = _anchor_transform().affine_inverse() * stuck_at
	_distance = from.distance_to(target)
	_direction = from.direction_to(target)
	global_transform = Transform3D(PostItRules.spinning(_direction, 0.0), from)


func _process(delta: float) -> void:
	if _sticks and _anchor_is_gone():
		queue_free()
		return
	var at := _anchor_transform() * _place
	_time += delta
	var way := PaperRules.flight(_time, _distance)
	if way < 1.0:
		var turned := PostItRules.spinning(_direction, _time)
		global_transform = Transform3D(turned, _from.lerp(at.origin, way))
		return
	global_transform = Transform3D(at.basis.orthonormalized(), at.origin)
	_stuck += delta
	if not _sticks or _stuck >= PostItRules.STICK_TIME:
		queue_free()
		return
	Papers.fade(self, PaperRules.opacity(_stuck, PostItRules.STICK_TIME))


## The zombie it was on went away, or burst.
func _anchor_is_gone() -> bool:
	if not (is_instance_valid(_anchor) and _anchor.is_inside_tree()):
		return true
	return _bone >= 0 and not _anchor.is_visible_in_tree()


func _anchor_transform() -> Transform3D:
	if _anchor == null:
		return Transform3D.IDENTITY
	if _bone >= 0:
		return _anchor.global_transform * _bone_pose
	return _anchor.global_transform


## The bones only have the swing of a hit during the signal of the skeleton, so the place of
## the bone is kept from there.
func _follow_bone() -> void:
	_bone_pose = (_anchor as Skeleton3D).get_bone_global_pose(_bone)
	if _stuck > 0.0 and is_inside_tree() and _anchor.is_inside_tree():
		var at := _anchor_transform() * _place
		global_transform = Transform3D(at.basis.orthonormalized(), at.origin)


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
