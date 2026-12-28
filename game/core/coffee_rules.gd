class_name CoffeeRules
extends RefCounted
## Pure rules for the coffee machine (RF-70), where a player upgrades herself: health, speed and
## reload, up to 3 levels each (N236-A), one button for each (N251-A). It has nothing to do with
## the coffee of the power-ups, which speeds up everybody for a moment.
## The levels of a player are a [PackedInt32Array], in the order of [enum Drink].

enum Drink { LATTE, ESPRESSO, CAPPUCCINO }  # health, speed, reload (X253-A)

const MAX_LEVEL := 3  # N236-A
const PRICES: Array[int] = [2000, 4000, 8000]  # of each level (N237-A)
const HEALTH := 50  # more at each level (N237-A)
const SPEED := 0.05  # share more at each level (N237-A)
const RELOAD := 0.15  # share faster at each level (N237-A)
const DRINK_TIME := 2.0  # s walking, with no shot (N252-A)
const LIFT_TIME := 0.3  # s for the cup to come up, and the same to go down
const LOOK_LIMIT := deg_to_rad(35.0)  # from the middle of the screen to a button, at most

const NAMES: Array[String] = ["Café com Leite", "Expresso", "Cappuccino"]  # X253-A
const EFFECTS: Array[String] = ["+50 de vida", "+5% de velocidade", "recarga 15% mais rápida"]
const COLORS: Array[Color] = [
	Color(0.95, 0.42, 0.38),
	Color(1.0, 0.8, 0.3),
	Color(0.45, 0.8, 0.95),
]


## The levels of who never drank.
static func none() -> PackedInt32Array:
	return PackedInt32Array([0, 0, 0])


static func max_health(levels: PackedInt32Array) -> int:
	return HealthRules.PLAYER_HEALTH + HEALTH * levels[Drink.LATTE]


## Times the speed of who never drank.
static func speed(levels: PackedInt32Array) -> float:
	return 1.0 + SPEED * levels[Drink.ESPRESSO]


## How many times faster the reload goes.
static func reload_pace(levels: PackedInt32Array) -> float:
	return 1.0 + RELOAD * levels[Drink.CAPPUCCINO]


## What the next level costs, or -1 with none left.
static func price(level: int) -> int:
	return PRICES[level] if level < MAX_LEVEL else -1


static func raised(levels: PackedInt32Array, drink: Drink) -> PackedInt32Array:
	var after := levels.duplicate()
	after[drink] = mini(after[drink] + 1, MAX_LEVEL)
	return after


## The levels of who was eliminated: one less of each (N239-A).
static func after_elimination(levels: PackedInt32Array) -> PackedInt32Array:
	var after := levels.duplicate()
	for drink in after.size():
		after[drink] = maxi(after[drink] - 1, 0)
	return after


## True when the feet of the player are close enough to the machine, as by the mystery box.
static func can_use(machine: Vector3, player: Vector3, slack := 0.0) -> bool:
	return machine.distance_to(player) <= WeaponRules.BUY_DISTANCE + slack


## Which of [param buttons] she looks at from [param eye]: the closest one to the middle of the
## screen, or -1 when she looks away from the machine (N251-A).
static func pick(eye: Vector3, forward: Vector3, buttons: Array[Vector3]) -> int:
	var best := -1
	var best_angle := LOOK_LIMIT
	for index in buttons.size():
		var angle := forward.angle_to(buttons[index] - eye)
		if angle < best_angle:
			best = index
			best_angle = angle
	return best


## The key and the text by the button of [param drink], for who has it at [param level]; with no
## key at the last one. [param key] is the name of the key to interact (K24-Ok), and [param cost]
## is what this player pays, by her class (N255-A).
static func prompt(key: String, drink: Drink, level: int, cost: int) -> PackedStringArray:
	if level >= MAX_LEVEL:
		return ["", "%s já está no nível %d" % [NAMES[drink], MAX_LEVEL]]
	var money := MoneyRules.format(cost)
	return [key, "%s nível %d · %s · %s" % [NAMES[drink], level + 1, EFFECTS[drink], money]]


## How high the cup is, from 0, out of the screen, to 1, by the mouth, with [param left] s of the
## drink to go. The gun is as low as the cup is high.
static func lift(left: float) -> float:
	if left <= 0.0 or left >= DRINK_TIME:
		return 0.0
	return smoothstep(0.0, 1.0, minf(left, DRINK_TIME - left) / LIFT_TIME)
