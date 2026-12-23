class_name Ragdoll
extends SkeletonModifier3D
## The body of a dead zombie, limp, in the place of a clip of dying: it falls from the pose it had,
## with its own speed and the shove of the shot, and lies on whatever is there. Each PC works out
## its own: nothing collides with it and nothing depends on it, so it never goes through the
## network, and two PCs may show it lying a little differently. The math is in [LimpBody].

const P := LimpBody.Point
## The bone of each point of [LimpBody]; the head uses its top.
const BONES := {
	P.HIPS: "Hips",
	P.NECK: "Neck",
	P.LEFT_SHOULDER: "LeftUpperArm",
	P.LEFT_ELBOW: "LeftLowerArm",
	P.LEFT_HAND: "LeftHand",
	P.RIGHT_SHOULDER: "RightUpperArm",
	P.RIGHT_ELBOW: "RightLowerArm",
	P.RIGHT_HAND: "RightHand",
	P.LEFT_HIP: "LeftUpperLeg",
	P.LEFT_KNEE: "LeftLowerLeg",
	P.LEFT_FOOT: "LeftFoot",
	P.RIGHT_HIP: "RightUpperLeg",
	P.RIGHT_KNEE: "RightLowerLeg",
	P.RIGHT_FOOT: "RightFoot",
}
## The bones that go from a point to another one, from the body out.
const LIMBS := [
	[P.NECK, P.HEAD],
	[P.LEFT_SHOULDER, P.LEFT_ELBOW],
	[P.LEFT_ELBOW, P.LEFT_HAND],
	[P.RIGHT_SHOULDER, P.RIGHT_ELBOW],
	[P.RIGHT_ELBOW, P.RIGHT_HAND],
	[P.LEFT_HIP, P.LEFT_KNEE],
	[P.LEFT_KNEE, P.LEFT_FOOT],
	[P.RIGHT_HIP, P.RIGHT_KNEE],
	[P.RIGHT_KNEE, P.RIGHT_FOOT],
]
## The points a shot to each part shoves.
const PUSHED := {
	FlinchRules.Part.BODY: [P.NECK, P.LEFT_SHOULDER, P.RIGHT_SHOULDER, P.HIPS],
	FlinchRules.Part.HEAD: [P.HEAD, P.NECK],
	FlinchRules.Part.LEFT_ARM: [P.LEFT_ELBOW, P.LEFT_HAND, P.LEFT_SHOULDER],
	FlinchRules.Part.RIGHT_ARM: [P.RIGHT_ELBOW, P.RIGHT_HAND, P.RIGHT_SHOULDER],
	FlinchRules.Part.LEFT_LEG: [P.LEFT_KNEE, P.LEFT_FOOT],
	FlinchRules.Part.RIGHT_LEG: [P.RIGHT_KNEE, P.RIGHT_FOOT],
}
const PART_PUSH := 4.0  # m/s on the part that was hit
const BODY_PUSH := 1.5  # m/s on the whole body
const MASK := 17  # the world and the boards of the entries
const STEP_UP := 0.25  # m over a point where the floor is looked for
const RISE := 0.04  # m in a step: killed coming out of the ground, it goes on up to it
const STILL_TIME := 0.3  # s lying still before it stops for good
const MAX_TIME := 2.5  # s: from then on it stays as it is

static var _frame := 0  # the last physics frame with a body falling
static var _falling := 0  # how many were falling in the frame before it
static var _counted := 0  # how many so far in this one

var _body: LimpBody = null
var _head_top := -1
var _bones := {}  # LimpBody.Point -> its bone
var _chest := -1
var _hips_turn: Basis  # from the way the trunk points to the bone, at the start
var _chest_turn: Basis
var _lowest := -INF  # m: the ground, for one killed coming out of it
var _time := 0.0
var _still := 0.0
var _query := PhysicsRayQueryParameters3D.new()


func _init() -> void:
	name = "Ragdoll"
	active = false
	_query.collision_mask = MASK


func _ready() -> void:
	set_physics_process(is_limp())  # it may join a match with the zombie already dead


## The body goes limp from the pose it has now, going at [param velocity]. [param lowest] is the
## height of the ground for one still coming out of it, or -INF.
func start(head_top: int, velocity: Vector3, lowest: float) -> void:
	var skeleton := get_skeleton()
	_head_top = head_top
	_lowest = lowest
	var at := PackedVector3Array()
	at.resize(P.size())
	for point: P in BONES:
		_bones[point] = skeleton.find_bone(BONES[point])
		at[point] = _place(_bones[point])
	at[P.HEAD] = _place(head_top)
	_chest = skeleton.find_bone("Chest")
	_body = LimpBody.new(at, velocity, get_physics_process_delta_time())
	_hips_turn = _trunk(P.LEFT_HIP, P.RIGHT_HIP).inverse() * _turn_of(_bones[P.HIPS])
	_chest_turn = _trunk(P.LEFT_SHOULDER, P.RIGHT_SHOULDER).inverse() * _turn_of(_chest)
	active = true
	set_physics_process(true)


func is_limp() -> bool:
	return _body != null


## The shove of a shot to [param part], going [param direction], times [param strength].
func push(part: FlinchRules.Part, direction: Vector3, strength: float) -> void:
	var delta := get_physics_process_delta_time()
	var way := direction.normalized() * strength
	var part_points: Array[LimpBody.Point] = []
	part_points.assign(PUSHED[part])
	fling(way * BODY_PUSH)
	_body.push(part_points, way * PART_PUSH, delta)


## The whole body gets [param velocity] m/s more.
func fling(velocity: Vector3) -> void:
	var all_points: Array[LimpBody.Point] = []
	all_points.assign(P.values())
	_body.push(all_points, velocity, get_physics_process_delta_time())
	_time = 0.0
	_still = 0.0
	set_physics_process(true)


## Where the hips of the body are, on the map.
func middle() -> Vector3:
	return _body.points[P.HIPS]


## The bus took it along by [param move].
func carry(move: Transform3D) -> void:
	_body.carry(move)


func _physics_process(delta: float) -> void:
	var frame := Engine.get_physics_frames()
	if frame != _frame:
		_frame = frame
		_falling = _counted
		_counted = 0
	_counted += 1
	_time += delta
	var moving := _body.step(delta, Movement.GRAVITY, _stop, _falling)
	_still = 0.0 if moving else _still + delta
	if _still >= STILL_TIME or _time >= MAX_TIME:
		set_physics_process(false)


func _process_modification_with_delta(_delta: float) -> void:
	if _body == null:
		return
	var skeleton := get_skeleton()
	var to_skeleton := skeleton.global_transform.affine_inverse()
	var from_world := skeleton.global_basis.orthonormalized().inverse()
	var hips: int = _bones[P.HIPS]
	var pose := skeleton.get_bone_global_pose(hips)
	var size := pose.basis.get_scale()
	pose.basis = (from_world * _trunk(P.LEFT_HIP, P.RIGHT_HIP) * _hips_turn).scaled_local(size)
	pose.origin = to_skeleton * _body.points[P.HIPS]
	skeleton.set_bone_global_pose(hips, pose)
	pose = skeleton.get_bone_global_pose(_chest)
	size = pose.basis.get_scale()
	var chest := from_world * _trunk(P.LEFT_SHOULDER, P.RIGHT_SHOULDER) * _chest_turn
	pose.basis = chest.scaled_local(size)
	skeleton.set_bone_global_pose(_chest, pose)
	for limb: Array in LIMBS:
		var from: int = _bones[limb[0]]
		var to: int = _bones.get(limb[1], _head_top)
		pose = skeleton.get_bone_global_pose(from)
		var now := skeleton.get_bone_global_pose(to).origin - pose.origin
		var way := from_world * (_body.points[limb[1]] - _body.points[limb[0]])
		pose.basis = Basis(Quaternion(now.normalized(), way.normalized())) * pose.basis
		skeleton.set_bone_global_pose(from, pose)


## Where a point may go: up to the walls, and over the floor.
func _stop(from: Vector3, to: Vector3, radius: float) -> Vector3:
	var space := get_skeleton().get_world_3d().direct_space_state
	var free := to
	var aside := Vector3(to.x - from.x, 0.0, to.z - from.z)
	if aside.length_squared() > 0.0001:
		_query.from = from
		_query.to = from + aside + aside.normalized() * radius
		var wall := space.intersect_ray(_query)
		if wall:
			var hit: Vector3 = wall.position - aside.normalized() * radius
			free = Vector3(hit.x, to.y, hit.z)
	_query.from = free + Vector3.UP * STEP_UP
	_query.to = free + Vector3.DOWN * radius
	var floor_hit := space.intersect_ray(_query)
	if floor_hit:
		free.y = floor_hit.position.y + radius
	if free.y < _lowest + radius:
		free.y = minf(from.y + RISE, _lowest + radius)
	return free


## The way the trunk points, from two points of its sides.
func _trunk(left: P, right: P) -> Basis:
	var up := (_body.points[P.NECK] - _body.points[P.HIPS]).normalized()
	var ahead := (_body.points[left] - _body.points[right]).cross(up).normalized()
	return Basis(up.cross(ahead), up, ahead)


## Where a bone is in the world.
func _place(bone: int) -> Vector3:
	var skeleton := get_skeleton()
	return skeleton.global_transform * skeleton.get_bone_global_pose(bone).origin


func _turn_of(bone: int) -> Basis:
	var skeleton := get_skeleton()
	return (skeleton.global_basis * skeleton.get_bone_global_pose(bone).basis).orthonormalized()
