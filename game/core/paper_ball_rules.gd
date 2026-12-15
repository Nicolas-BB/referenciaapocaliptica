class_name PaperBallRules
extends RefCounted
## Pure rules for the crumpled paper balls of the Daily (PES-36, X94-A): each pellet of a shot
## shows as one, that bounces off what it hits and falls to the floor (N81-A). What they share
## with the sticky notes is in PaperRules.

const SIZE := 0.07  # m across (N82-Ok)
const FLOOR_TIME := 3.0  # s on the floor (N82-Ok)
const GRAVITY := 9.8  # m/s²
const BOUNCE_SPEED := 3.0  # m/s off what it hit: paper is soft, most of the speed is lost
const LEAVE_SPEED := 0.8  # m/s, at least, away from what it hit, also on a grazing shot
const KEEP := 0.35  # how much of the speed stays at each bounce after the first
const REST_SPEED := 0.7  # m/s; slower than this, on a floor, it stops
const FLOOR_SLOPE := 0.7  # the height of the normal of what counts as a floor, up to ~45°
const SPIN := 12.0  # radians per second while it falls
const MAX_TIME := 8.0  # s falling: for a ball that left the map


## The speed of a ball that came along [param direction] and hit something turned to
## [param normal] (N81-A). The scatter comes from the direction, so that the 8 balls spread
## and every PC draws the same.
static func first_bounce(direction: Vector3, normal: Vector3) -> Vector3:
	var random := RandomNumberGenerator.new()
	random.seed = hash(direction)
	var scatter := Vector3(
		random.randf_range(-1.0, 1.0), random.randf_range(-1.0, 1.0), random.randf_range(-1.0, 1.0)
	)
	var velocity := (direction.bounce(normal) + scatter * 0.5).normalized() * BOUNCE_SPEED
	var leaving := velocity.dot(normal)
	if leaving < LEAVE_SPEED:
		velocity += normal * (LEAVE_SPEED - leaving)
	return velocity


## The speed after one more bounce, or zero when the ball stops on a floor.
static func next_bounce(velocity: Vector3, normal: Vector3) -> Vector3:
	var after := velocity.bounce(normal) * KEEP
	if normal.y >= FLOOR_SLOPE and after.length() < REST_SPEED:
		return Vector3.ZERO
	return after
