class_name TurretRules
extends RefCounted
## Pure rules for the skill of the Dev, the turret (RF-80, E25-A): a gun on the floor that shoots
## the nearest zombie it sees, all by itself, until its time is over. It goes on the floor like the
## barrier, at the same distance (see [BarrierRules]).

const SIZE := Vector3(0.8, 1.3, 0.8)  # m: the room it needs
const AIM_HEIGHT := 1.32  # m over the floor: it turns and shoots from here, over a barrier
const DAMAGE := 25  # (N326-A)
const SHOTS_PER_SECOND := 4.0  # (N326-A)
const RANGE := 15.0  # m (N327-A)
const TIME := 15.0  # s (E25-A)
const WAIT := 60.0  # s, from when it goes up (E25-A, N330-A)
const WARN_TIME := 3.0  # s, the last ones, with the red light (X293-A)
const OPEN_TIME := 0.45  # s it takes to open, before it shoots, and to fold at the end
const LOOK_TIME := 0.2  # s between two searches for the nearest one
const TURN_SPEED := 7.0  # rad/s
const AIMED := 0.12  # rad: this close to the zombie, it shoots
## m over the feet of a zombie, in the order it tries them: the chest, and then the head, which may
## show over a table.
const AIM_POINTS: Array[float] = [1.05, 1.5]


static func can_build(character: int) -> bool:
	return character == ClassRules.Class.DEV


## How much of the icon is dark, from 0, ready, to 1 (H64-A).
static func shade(wait_left: float) -> float:
	return clampf(wait_left / WAIT, 0.0, 1.0)


## The indexes of the [param points] in range of a turret that shoots from [param from], the
## nearest first (N327-A).
static func nearest_first(from: Vector3, points: Array[Vector3]) -> Array[int]:
	var order: Array[int] = []
	for index in points.size():
		if from.distance_to(points[index]) <= RANGE:
			order.append(index)
	order.sort_custom(
		func(a: int, b: int) -> bool:
			return from.distance_squared_to(points[a]) < from.distance_squared_to(points[b])
	)
	return order


## Where it has to look to shoot along [param way]: up or down, and to the side, in radians.
static func aim_along(way: Vector3) -> Vector2:
	var flat := Vector2(way.x, way.z).length()
	return Vector2(atan2(way.y, flat), atan2(-way.x, -way.z))


## The aim going from [param aim] to [param wanted], by the shorter side, for [param delta] s.
static func turned(aim: Vector2, wanted: Vector2, delta: float) -> Vector2:
	var step := TURN_SPEED * delta
	return Vector2(
		move_toward(aim.x, wanted.x, step), wrapf(rotate_toward(aim.y, wanted.y, step), -PI, PI)
	)


static func is_aimed(aim: Vector2, wanted: Vector2) -> bool:
	return absf(aim.x - wanted.x) <= AIMED and absf(angle_difference(aim.y, wanted.y)) <= AIMED
