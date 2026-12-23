class_name ClimbRules
extends RefCounted
## Pure math for the pose of a zombie hanging from the bus: where the elbow goes for the hand to
## hold a bar, and how the hands jump from bar to bar. See [ClimbPose].

const REACH := 0.98  # of the length of the arm: it never gets fully straight
const STEP := 0.3  # m between two places a hand may hold


## Where the elbow is, with the shoulder and the hand at these points and the two parts of the arm
## with these lengths. It bends towards [param bend]. Too far, the arm just points there.
static func elbow(
	shoulder: Vector3, hand: Vector3, upper: float, lower: float, bend: Vector3
) -> Vector3:
	var to_hand := hand - shoulder
	var far := clampf(to_hand.length(), absf(upper - lower) + 0.001, (upper + lower) * REACH)
	var way := to_hand.normalized()
	var along := (upper * upper - lower * lower + far * far) / (2.0 * far)
	var aside := sqrt(maxf(0.0, upper * upper - along * along))
	var out := (bend - way * bend.dot(way)).normalized()
	return shoulder + way * along + out * aside


## The place along the bus that a hand holds, with the body [param along] m along it and the hand
## [param offset] m from the middle of the body: it only lets go for the next one.
static func grip(along: float, offset: float) -> float:
	return snappedf(along + offset, STEP)
