class_name PowerUpRules
extends RefCounted
## Pure rules for the power-ups (PES-33, F21-A): they fall from the zombies (N52-A) and work for
## the whole group (N36-B). The server decides when one falls, who picks it up and what it does
## (L19-A). The values are proposed, to be tuned by playing.

enum Kind { FORMAT, HOTFIX, BACKUP, DOUBLE_MONEY, OVERCLOCK, PHOTO, COFFEE }

const CHANCE := 0.04  # of each kill by a shot or the knife (N52-A, N54-Ok)
const WAVE_LIMIT := 2  # power-ups that may fall in one wave (N52-A)
const AMMO_CHANCE := 0.08  # of each kill that left none of them: a full ammo (N372-Ok)
const AMMO_WAVE_LIMIT := 2  # of those in one wave, besides the others (N372-Ok)
const LIFETIME := 30.0  # s on the floor; then it goes (N55-B)
const BLINK_TIME := 3.0  # s: it blinks at the end, to warn that it goes (N55-B)
const BLINK_PERIOD := 0.25  # s it shows, then the same hidden, as the guns on the floor
const PICK_DISTANCE := 1.0  # m from the feet of the player to the power-up (K16-A)
const EFFECT_TIME := 30.0  # s of the money, the one-shot kills (G30-A) and the coffee (N188-A)
const PHOTO_TIME := 10.0  # s the zombies stay still (N183-A)
const PHOTO_COLOR_TIME := 4.0  # s, the last ones of the photo: the color comes back (N183-A)
const COFFEE_PACE := 2.0  # times faster: the shots, the reloads and the two lasers (N189-A)
const FORMAT_PAY := 400  # to each player, never doubled (G27-A, G34-A)
const HOTFIX_PAY := 200  # to each player, never doubled (G28-B, G34-A)
const ICON_TIME := 2.0  # s the icon shows at least, for the ones that do not last (H53-A)
const FLASH_TIME := 0.3  # s of the white flash of the format (X27-Ok) and of the photo

## The names (X26-A, X224-A, X257) and the colors of the cubes (X27-Ok, X225-A), in the order of
## [enum Kind], which keeps the first ones.
const NAMES: Array[String] = [
	"Limpa Tudo", "Reparo Geral", "Munição Cheia", "PLR em Dobro", "Fúria", "Fotografia", "Café"
]
const COLORS: Array[Color] = [
	Color(0.9, 0.15, 0.15),  # red
	Color(1.0, 0.55, 0.1),  # orange
	Color(1.0, 0.85, 0.15),  # yellow
	Color(0.2, 0.8, 0.3),  # green
	Color(0.6, 0.3, 0.9),  # purple
	Color(1.0, 1.0, 1.0),  # white
	Color(0.8, 0.6, 0.42),  # coffee with milk
]


## True when a zombie that died leaves a power-up: [param roll] is a random number from 0 to 1,
## [param dropped] how many fell in this wave, and [param inside] false for a zombie still in
## the yard, where nobody reaches it (N52-A, W17-A).
static func drops(roll: float, dropped: int, inside: bool) -> bool:
	return inside and dropped < WAVE_LIMIT and roll < CHANCE


## The same for the draw of its own that the full ammo has, when [method drops] gave nothing
## (N372-Ok).
static func drops_ammo(roll: float, dropped: int, inside: bool) -> bool:
	return inside and dropped < AMMO_WAVE_LIMIT and roll < AMMO_CHANCE


## The power-up that falls, all of them as likely: [param roll] is a random number from 0 to 1
## (N53-A, N193-A).
static func pick(roll: float) -> int:
	return clampi(floori(roll * Kind.size()), 0, Kind.size() - 1)


static func kind_name(kind: int) -> String:
	return NAMES[kind]


## How long [param kind] lasts, in s; 0 for the ones that do all they do at once.
static func effect_time(kind: int) -> float:
	match kind:
		Kind.DOUBLE_MONEY, Kind.OVERCLOCK, Kind.COFFEE:
			return EFFECT_TIME
		Kind.PHOTO:
			return PHOTO_TIME
	return 0.0


## How much of its color the map has, from 0 (black and white) to 1, with [param time_left] s of
## the photo to go: none at first, and then it comes back little by little (N183-A).
static func photo_color(time_left: float) -> float:
	return clampf(1.0 - time_left / PHOTO_COLOR_TIME, 0.0, 1.0)


## How many times faster the guns work (N189-A).
static func pace(coffee: bool) -> float:
	return COFFEE_PACE if coffee else 1.0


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
