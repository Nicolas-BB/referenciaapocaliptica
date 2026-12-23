class_name ClimbPose
extends SkeletonModifier3D
## The pose of a zombie hanging from a window of the bus, on every PC, made by code on top of
## whatever clip plays: the hands hold the bars and go from one to the next, and the legs hang and
## swing with the wind. It comes only from where the zombie is in the bus, so nothing of it goes
## through the network. See [BoardingRules] and [ClimbRules].

const TRUNK := Vector3(-0.15, 1.0, 0.0)  # the way of the back, in the bus: up and a little to it
const HAND_SPEED := 4.0  # m/s from one bar to the next
const HAND_LIFT := 0.12  # m a hand goes away from the bars on the way
const LEG_BEND := 0.5  # rad: the thighs forward, to the side of the bus
const KNEE_BEND := 1.1  # rad: the feet back
const SWING := 0.22  # rad
const SWING_SPEED := 5.0  # rad/s
const LEAN := 0.3  # rad: the legs to the back of the bus, with it at full speed

## The side, the arm (shoulder, elbow, hand) and the leg (hip, knee) of each half of the body.
const HALVES := [
	[1.0, ["LeftUpperArm", "LeftLowerArm", "LeftHand"], ["LeftUpperLeg", "LeftLowerLeg"]],
	[-1.0, ["RightUpperArm", "RightLowerArm", "RightHand"], ["RightUpperLeg", "RightLowerLeg"]],
]

var _bus: Bus
var _zombie: Zombie
var _hands := PackedFloat32Array([INF, INF])  # m along the bus, where each hand is
var _clock := randf() * TAU


func build(zombie: Zombie, bus: Bus) -> void:
	_zombie = zombie
	_bus = bus


func _process_modification_with_delta(delta: float) -> void:
	var weight := BoardingRules.hold(_zombie.place) if _zombie.riding else 0.0
	if _zombie.dead or not _zombie.riding or is_zero_approx(weight):
		return
	if not _zombie.is_still():
		_clock += delta * SWING_SPEED
	var speed := _bus.velocity_at(_bus.global_position).length() / BusRules.SPEED
	# The clip bends the back until the face looks at the floor: here it looks into the bus.
	_aim("Spine", "Neck", _at("Spine") + _way(TRUNK), weight)
	_aim("Neck", "Head", _at("Neck") + _way(TRUNK), weight)
	_aim("Head", "headfront", _at("Head") + _way(Vector3.LEFT), weight)
	for half in HALVES.size():
		_hold(half, weight, delta)
		_hang(half, weight, speed)


## The arm of the [param half], bent for its hand to hold the bar.
func _hold(half: int, weight: float, delta: float) -> void:
	var side: float = HALVES[half][0]
	var arm: Array = HALVES[half][1]
	# It faces the bus from its right side, so the left hand is the one to the back, +Z.
	var goal := ClimbRules.grip(_zombie.place.z, side * BoardingRules.GRIP_WIDTH)
	if _hands[half] == INF:
		_hands[half] = goal
	_hands[half] = move_toward(_hands[half], goal, HAND_SPEED * delta)
	var lift := minf(absf(goal - _hands[half]), HAND_LIFT)
	var hold := Vector3(BoardingRules.BARS + lift, BoardingRules.GRIP_HEIGHT, _hands[half])
	var hand := _to_skeleton(_bus.to_global(hold))
	var shoulder := _at(arm[0])
	var upper := shoulder.distance_to(_at(arm[1]))
	var lower := _at(arm[1]).distance_to(_at(arm[2]))
	var bend := _way(Vector3(0.3, -1.0, 0.6 * side))
	var elbow := ClimbRules.elbow(shoulder, hand, upper, lower, bend)
	_aim(arm[0], arm[1], elbow, weight)
	_aim(arm[1], arm[2], hand, weight)


## The leg of the [param half], hanging, the two of them swinging one after the other.
func _hang(half: int, weight: float, speed: float) -> void:
	var leg: Array = HALVES[half][2]
	var swing := sin(_clock + PI * half) * SWING
	var along := _way(Vector3.BACK)  # around it, a leg goes to the bus and away from it
	_turn(leg[0], along, -(LEG_BEND + swing) * weight)
	_turn(leg[0], _way(Vector3.LEFT), LEAN * speed * weight)
	_turn(leg[1], along, (KNEE_BEND + swing) * weight)


## Turns the bone [param from] for the bone [param to], at its end, to go towards [param point].
func _aim(from: String, to: String, point: Vector3, weight: float) -> void:
	var now := (_at(to) - _at(from)).normalized()
	var wanted := (point - _at(from)).normalized()
	var turn := Quaternion.IDENTITY.slerp(Quaternion(now, wanted), weight)
	_set_basis(from, Basis(turn))


func _turn(bone_name: String, axis: Vector3, angle: float) -> void:
	_set_basis(bone_name, Basis(axis, angle))


func _set_basis(bone_name: String, turn: Basis) -> void:
	var skeleton := get_skeleton()
	var bone := skeleton.find_bone(bone_name)
	var pose := skeleton.get_bone_global_pose(bone)
	pose.basis = turn * pose.basis
	skeleton.set_bone_global_pose(bone, pose)


## Where a bone is, in the skeleton.
func _at(bone_name: String) -> Vector3:
	var skeleton := get_skeleton()
	return skeleton.get_bone_global_pose(skeleton.find_bone(bone_name)).origin


func _to_skeleton(point: Vector3) -> Vector3:
	return get_skeleton().to_local(point)


## A direction of the space of the bus, in the skeleton.
func _way(direction: Vector3) -> Vector3:
	var world := _bus.global_basis * direction
	return (get_skeleton().global_basis.inverse() * world).normalized()
