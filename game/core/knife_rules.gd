class_name KnifeRules
extends RefCounted
## Pure rules for the knife (PES-40, F19-A): always in the third place of the hand, never
## dropped, with no ammo (K15-A). The quick strike on V works with any gun in the hand (K14-A).
## The server finds the zombie hit and applies the damage, as on a shot (L18-A).

const HAND := 2  # Gun.hand with the knife in the hand, after the slots 0 and 1 (N49-A)
const HELD := 13  # the knife among what a hand holds, after the guns of WeaponRules.Weapon
const NAME := "Régua"  # the ammo count shows only this (X25-Ok, H24-A)
const DAMAGE := 150  # one strike kills up to wave 3; no bonus on the head (G19-B)
const RANGE := 1.5  # m from feet to feet, on the floor plane (G20-A, G23-A)
const CONE_DEG := 45.0  # degrees in all: half to each side of the crosshair (G22-A)
const STRIKE_TIME := 0.6  # s of one strike: no other strike nor shot until it ends (G20-A)
const REACH_HEIGHT := 1.0  # m over the feet of the line a wall of the map cuts (G24-A)


## True when the zombie with the feet at [param zombie] is within reach of a player with the feet
## at [param player], looking at [param forward]: near enough and inside the cone, both on the
## floor plane, so looking up or down changes nothing (G22-A, G23-A).
static func in_reach(player: Vector3, forward: Vector3, zombie: Vector3) -> bool:
	var to_zombie := Vector3(zombie.x - player.x, 0.0, zombie.z - player.z)
	if to_zombie.length() > RANGE:
		return false
	if to_zombie.is_zero_approx():
		return true  # inside her own feet: it can only be in front
	var look := Vector3(forward.x, 0.0, forward.z)
	if look.is_zero_approx():
		return false
	return rad_to_deg(look.angle_to(to_zombie)) <= CONE_DEG / 2.0


## The index in [param zombies] of the closest zombie within reach, or -1 with none (G20-A).
static func pick(player: Vector3, forward: Vector3, zombies: Array[Vector3]) -> int:
	var best := -1
	var best_distance := INF
	for index in zombies.size():
		var zombie := zombies[index]
		if not in_reach(player, forward, zombie):
			continue
		var distance := Vector2(zombie.x - player.x, zombie.z - player.z).length()
		if distance < best_distance:
			best = index
			best_distance = distance
	return best


## The hand after a turn of the mouse wheel, either way: slot 1, slot 2, the knife, slot 1
## again, among the [param guns] she has (N50-A). Down, the knife is left out (N51-A).
static func next_hand(hand: int, guns: int, knife_allowed := true) -> int:
	if hand == HAND:
		return 0
	if hand + 1 < guns:
		return hand + 1
	return HAND if knife_allowed else 0


## True when a player with the [param guns] can have [param held] in the hand: one of them, or
## the knife, which everybody has. The server checks it before showing it to the others (L24-B).
static func can_hold(held: int, guns: Array[int]) -> bool:
	return held == HELD or held in guns


## How far the knife goes forward, from 0 to 1, [param time_left] s before the strike ends: out
## and back in [constant STRIKE_TIME] (X25-Ok).
static func stab(time_left: float) -> float:
	var progress := 1.0 - clampf(time_left / STRIKE_TIME, 0.0, 1.0)
	return sin(PI * progress)
