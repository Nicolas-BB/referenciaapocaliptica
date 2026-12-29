class_name ShotLine
extends RefCounted
## What one line of a shot hits on this PC. A bullet stops at the first thing; an arrow of the
## Crossbow goes through the zombies on its way (G50-A), up to a wall or to the last one it can.

const MAX_PARTS := 32  # colliders looked at on one line: the body, the head and arms of each one


## The hits of a line from [param origin] along [param direction], in order: up to
## [param targets] zombies, each one once, by the first part of it on the line, and the wall that
## stopped it, if any. The head is an area, so the line looks for areas too (X52-A).
static func trace(
	space: PhysicsDirectSpaceState3D, origin: Vector3, direction: Vector3, targets := 1
) -> Array[Dictionary]:
	var hits: Array[Dictionary] = []
	var target := origin + direction * WeaponRules.RANGE
	var query := PhysicsRayQueryParameters3D.create(origin, target, Gun.SHOT_MASK)
	query.collide_with_areas = true
	var passed: Array[RID] = []
	var zombies: Array[Zombie] = []
	for part in MAX_PARTS:
		query.exclude = passed
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			break
		var zombie := Zombie.hit_by(hit.collider)
		if zombie == null or targets == 1:
			hits.append(hit)
			break
		passed.append(hit.rid)
		if zombie in zombies or not zombie.is_alive():
			continue
		zombies.append(zombie)
		hits.append(hit)
		if zombies.size() >= targets:
			break
	return hits


## Where the line of [param hits] ends: at the last hit, when that stops it, or at the end of the
## range.
static func end(
	hits: Array[Dictionary], origin: Vector3, direction: Vector3, targets := 1
) -> Vector3:
	if hits.is_empty():
		return origin + direction * WeaponRules.RANGE
	var last := hits[-1]
	var stops := Zombie.hit_by(last.collider) == null or hits.size() >= targets
	return last.position if stops else origin + direction * WeaponRules.RANGE
