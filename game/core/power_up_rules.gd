class_name PowerUpRules
extends RefCounted
## Pure rules for the power-ups (PES-33, F21-A): they fall from the zombies (N52-A) and work for
## the whole group (N36-B). The server decides when one falls, who picks it up and what it does
## (L19-A). The values are proposed, to be tuned by playing.

enum Kind { FORMAT, HOTFIX, BACKUP, DOUBLE_MONEY, OVERCLOCK }

const CHANCE := 0.04  # of each kill by a shot or the knife (N52-A, N54-Ok)
const WAVE_LIMIT := 2  # power-ups that may fall in one wave (N52-A)
const LIFETIME := 30.0  # s on the floor; then it goes (N55-B)
const BLINK_TIME := 3.0  # s: it blinks at the end, to warn that it goes (N55-B)
const BLINK_PERIOD := 0.25  # s it shows, then the same hidden, as the guns on the floor
const PICK_DISTANCE := 1.0  # m from the feet of the player to the power-up (K16-A)
const EFFECT_TIME := 30.0  # s of the double money and of the one-shot kills (G30-A)
const FORMAT_PAY := 400  # to each player, never doubled (G27-A, G34-A)
const HOTFIX_PAY := 200  # to each player, never doubled (G28-B, G34-A)
const ANNOUNCE_TIME := 2.0  # s the big text stays on the screen (H22-A)
const FLASH_TIME := 0.3  # s of the white flash of the format (X27-Ok)

## The names (X26-A) and the colors of the cubes (X27-Ok), in the order of [enum Kind].
const NAMES: Array[String] = ["Formatar", "Hotfix", "Backup", "PLR em Dobro", "Overclock"]
const COLORS: Array[Color] = [
	Color(0.9, 0.15, 0.15),  # red
	Color(1.0, 0.55, 0.1),  # orange
	Color(1.0, 0.85, 0.15),  # yellow
	Color(0.2, 0.8, 0.3),  # green
	Color(0.6, 0.3, 0.9),  # purple
]


## True when a zombie that died leaves a power-up: [param roll] is a random number from 0 to 1,
## [param dropped] how many fell in this wave, and [param inside] false for a zombie still in
## the yard, where nobody reaches it (N52-A, W17-A).
static func drops(roll: float, dropped: int, inside: bool) -> bool:
	return inside and dropped < WAVE_LIMIT and roll < CHANCE


## The power-up that falls, all of them as likely: [param roll] is a random number from 0 to 1
## (N53-A).
static func pick(roll: float) -> int:
	return clampi(floori(roll * Kind.size()), 0, Kind.size() - 1)


static func kind_name(kind: int) -> String:
	return NAMES[kind]


## True for the power-ups that last [constant EFFECT_TIME] s (G30-A).
static func is_timed(kind: int) -> bool:
	return kind == Kind.DOUBLE_MONEY or kind == Kind.OVERCLOCK


## True when the feet of the player are close enough to the power-up on the floor (K16-A).
static func can_pick(power_up: Vector3, player: Vector3) -> bool:
	return power_up.distance_to(player) <= PICK_DISTANCE


## True while the power-up on the floor shows, with [param time_left] s to go: it blinks in the
## last [constant BLINK_TIME] s (N55-B).
static func shows(time_left: float) -> bool:
	if time_left > BLINK_TIME:
		return true
	return floori(maxf(time_left, 0.0) / BLINK_PERIOD) % 2 == 1


## The money of a hit, a kill or a board: double while the double money lasts (G31-A).
static func money(amount: int, doubled: bool) -> int:
	return amount * 2 if doubled else amount


## The damage a zombie with [param health] takes from a hit of [param amount]: while the
## one-shot kills last, any hit kills (G32-Ok).
static func damage(amount: int, health: int, overclock: bool) -> int:
	return maxi(amount, health) if overclock else amount


## The big text when somebody picks one up, e.g. "Ana pegou: PLR em Dobro!" (H22-A, H23-Ok).
static func announce_text(player_name: String, kind: int) -> String:
	return "%s pegou: %s!" % [player_name, kind_name(kind)]


## The counter while one lasts, e.g. "PLR em Dobro · 23 s" (H22-A).
static func counter_text(kind: int, seconds: int) -> String:
	return "%s · %d s" % [kind_name(kind), seconds]
