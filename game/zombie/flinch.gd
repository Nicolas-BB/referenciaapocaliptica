class_name Flinch
extends SkeletonModifier3D
## The swing of the parts of a zombie that were hit (RF-58), on top of whatever clip plays: the
## Godot calls it after the clip and before drawing. The zombie adds it to its skeleton, and
## it only works while something swings. The values are in [FlinchRules].

## The bone each part turns around and, on an arm or a leg, the bone at its end. The body and
## the head always topple back from the floor up: the zombie walks bent, with the head hanging
## forward, and going by its own line a shot would only push it further down.
const JOINTS := {
	FlinchRules.Part.BODY: ["Spine"],
	FlinchRules.Part.HEAD: ["Neck"],
	FlinchRules.Part.LEFT_ARM: ["LeftUpperArm", "LeftHand"],
	FlinchRules.Part.RIGHT_ARM: ["RightUpperArm", "RightHand"],
	FlinchRules.Part.LEFT_LEG: ["LeftUpperLeg", "LeftFoot"],
	FlinchRules.Part.RIGHT_LEG: ["RightUpperLeg", "RightFoot"],
}
## The limbs a shot to the body may hit: the part, its two ends and its thickness, in m. The
## head is not here: a shot sees it apart (X52-A).
const LIMBS := [
	[FlinchRules.Part.BODY, "Hips", "Neck", 0.15],
	[FlinchRules.Part.LEFT_ARM, "LeftUpperArm", "LeftLowerArm", 0.06],
	[FlinchRules.Part.LEFT_ARM, "LeftLowerArm", "LeftHand", 0.05],
	[FlinchRules.Part.RIGHT_ARM, "RightUpperArm", "RightLowerArm", 0.06],
	[FlinchRules.Part.RIGHT_ARM, "RightLowerArm", "RightHand", 0.05],
	[FlinchRules.Part.LEFT_LEG, "LeftUpperLeg", "LeftLowerLeg", 0.09],
	[FlinchRules.Part.LEFT_LEG, "LeftLowerLeg", "LeftFoot", 0.07],
	[FlinchRules.Part.RIGHT_LEG, "RightUpperLeg", "RightLowerLeg", 0.09],
	[FlinchRules.Part.RIGHT_LEG, "RightLowerLeg", "RightFoot", 0.07],
]

## Times the swing of a hit: less than 1 for a heavy zombie (N155-A).
var strength := 1.0

## Part -> its hits still swinging, each one Vector4(axis in the skeleton, s since the hit).
var _hits := {}


func _init() -> void:
	active = false


## The part of the body that the line of a shot passes the closest to.
func part_at(from: Vector3, to: Vector3) -> FlinchRules.Part:
	var starts := PackedVector3Array()
	var ends := PackedVector3Array()
	var thickness := PackedFloat32Array()
	for limb: Array in LIMBS:
		starts.append(_place(limb[1]))
		ends.append(_place(limb[2]))
		thickness.append(limb[3])
	return LIMBS[FlinchRules.closest_limb(from, to, starts, ends, thickness)][0]


## One more hit on [param part], from a shot going [param direction].
func hit(part: FlinchRules.Part, direction: Vector3) -> void:
	var along := Vector3.UP
	if part != FlinchRules.Part.HEAD and part != FlinchRules.Part.BODY:
		along = _place(JOINTS[part][1]) - _place(JOINTS[part][0])
	var turn := FlinchRules.axis(along, direction)
	turn = (get_skeleton().global_basis.inverse() * turn).normalized()
	_hits.get_or_add(part, []).append(Vector4(turn.x, turn.y, turn.z, 0.0))
	active = true


func _process_modification_with_delta(delta: float) -> void:
	var skeleton := get_skeleton()
	for part: FlinchRules.Part in JOINTS:  # the body first: the head and the arms hang from it
		if not _hits.has(part):
			continue
		var swings: Array[Vector3] = []
		var still := []
		for one: Vector4 in _hits[part]:
			one.w += delta
			if one.w < FlinchRules.TIME:
				still.append(one)
				swings.append(Vector3(one.x, one.y, one.z) * FlinchRules.angle_at(one.w))
		if still.is_empty():
			_hits.erase(part)
			continue
		_hits[part] = still
		var swing := FlinchRules.added(swings) * strength
		if swing.is_zero_approx():
			continue
		var bone := skeleton.find_bone(JOINTS[part][0])
		var pose := skeleton.get_bone_global_pose(bone)
		pose.basis = Basis(swing.normalized(), swing.length()) * pose.basis
		skeleton.set_bone_global_pose(bone, pose)
	if _hits.is_empty():
		set_deferred("active", false)


## Where a bone is in the world.
func _place(bone_name: String) -> Vector3:
	var skeleton := get_skeleton()
	var pose := skeleton.get_bone_global_pose(skeleton.find_bone(bone_name))
	return skeleton.global_transform * pose.origin
