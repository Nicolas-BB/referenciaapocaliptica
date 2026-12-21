class_name BarricadeRules
extends RefCounted
## Pure rules for the entries in the outside walls, where the zombies come in (RF-24, F16-A).
## Every entry follows the same rules; only the look changes (W8-A). The points are in the
## space of the entry: the origin is on the floor, in the middle of the opening, on the inner
## face of the wall, and +Z points inside. The wall is 1 m thick.

enum Kind { WINDOW, HOLE, GLASS }

const HEIGHT := 2.2  # m of the opening (X15-A)
const SPAWN_POINT := Vector3(0, 0, -4)  # in the yard, 3 m out of the wall (W10-A)
const OUTSIDE_POINT := Vector3(0, 0, -1.5)  # in front of the opening, outside (Z30-A)
const INSIDE_POINT := Vector3(0, 0, 1)  # through the opening: from here on, it chases
const ARRIVE_DISTANCE := 0.3  # m: a zombie coming in reached the next point of its way
const BOARDS := 5  # boards of a whole barricade (G17-A)
const TEAR_TIME := 1.5  # s for a zombie to tear off one board, each at its own pace (Z31-A)
const TEAR_REACH := 1.5  # m from the front of the opening: a second zombie in line tears too
const REBUILD_TIME := 1.0  # s holding E to put one board back (G17-A)
const REBUILD_DISTANCE := 1.5  # m from the middle of the opening, on the inside (K8-A)
const BOARD_PAY := 10  # money for each board put back (G18-A)
const WAVE_PAY_LIMIT := 100  # the most a player earns rebuilding in a wave (G18-A)
const GLASS_BOARD_WIDTH := 2.1  # m: across a broken glass, the boards lean on it (W41-A)


## The width of the opening: 1.6 m for a window or a broken glass, 1.4 m for a hole in the
## wall (X15-A, W41-A).
static func width(kind: Kind) -> float:
	return 1.4 if kind == Kind.HOLE else 1.6


## The width of the boards: the same as the opening, except on a broken glass (W41-A).
static func board_width(kind: Kind) -> float:
	return GLASS_BOARD_WIDTH if kind == Kind.GLASS else width(kind)


## True when a zombie at [param from] reached [param point] of its way in, on the floor.
static func arrived(from: Vector3, point: Vector3) -> bool:
	return Vector2(from.x, from.z).distance_to(Vector2(point.x, point.z)) <= ARRIVE_DISTANCE


## True when a zombie at [param from] is close enough to the front of the opening
## ([param outside_point]) to tear off the boards. More than one zombie fits (Z31-A).
static func can_tear(from: Vector3, outside_point: Vector3) -> bool:
	var flat := Vector2(from.x, from.z).distance_to(Vector2(outside_point.x, outside_point.z))
	return flat <= TEAR_REACH


## True when a player at [param local_position], in the space of the entry, may rebuild it:
## on the inside, up to [constant REBUILD_DISTANCE] from the middle of the opening (K8-A).
static func can_rebuild(local_position: Vector3) -> bool:
	return local_position.z > 0.0 and local_position.length() <= REBUILD_DISTANCE


## The money for one more board, for a player who already earned [param earned] rebuilding in
## this wave: [constant BOARD_PAY], up to [constant WAVE_PAY_LIMIT] in the wave (G18-A). With
## the double money, twice as much, under the same limit (G31-A, G33-A).
static func pay(earned: int, doubled := false) -> int:
	return clampi(WAVE_PAY_LIMIT - earned, 0, PowerUpRules.money(BOARD_PAY, doubled))


## The key and the text by a barricade that is not whole, e.g. "E" and "Segure para reconstruir
## · 2/5" (H16-A, H28-A). [param key] is the name of the key to interact (K24-Ok).
static func prompt(key: String, boards: int) -> PackedStringArray:
	return [key, "Segure para reconstruir · %d/%d" % [boards, BOARDS]]
