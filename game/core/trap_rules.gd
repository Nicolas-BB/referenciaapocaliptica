class_name TrapRules
extends RefCounted
## Pure rules for the traps of the regions (RF-50, N257-A, N258-A): a player pays, the trap works
## against the zombies for a while, and then it recharges. It never hurts the players nor pays for
## what it kills (N260-A).

## Free to buy; working; recharging.
enum State { READY, WORKING, COOLING }

const PRICE := 1000  # N259-A
const WORK_TIME := 15.0  # s (N259-A)
const COOL_TIME := 60.0  # s, counted from the end of the work (N259-A)
const USE_DISTANCE := 1.5  # m from the panel, measured from the feet, as by the box

const FIRE_INTERVAL := 0.5  # s between two damages of the fire
const FIRE_HITS := 10  # until it burns down any whole zombie, in any wave: 5 s

const GAS_PACE := 0.4  # times how fast a zombie walks and hits in the gas (N267-A, N268-A)

const LURE_REACH := 2.0  # m: the sound does not hold a zombie this close to a player (N272-A)
const LURE_STOPS := Vector2(3.0, 4.8)  # m from the sound: where the first and the last ones stop
const LURE_PLACES := 5  # different distances between those two, for the crowd to spread


## True when the feet of the player are close enough to the panel. The server adds a little
## [param slack], since the position it knows comes from the owner.
static func can_use(panel: Vector3, player: Vector3, slack := 0.0) -> bool:
	return panel.distance_to(player) <= USE_DISTANCE + slack


## What comes when the time of [param state] is over.
static func next(state: State) -> State:
	return State.COOLING if state == State.WORKING else State.READY


## s that [param state] lasts; the trap waits READY for as long as nobody pays.
static func duration(state: State) -> float:
	match state:
		State.WORKING:
			return WORK_TIME
		State.COOLING:
			return COOL_TIME
	return INF


## True when something with the feet at [param place], in the space of the area, is inside
## [param size], which stands on the floor with its middle on the origin.
static func is_inside(place: Vector3, size: Vector3) -> bool:
	return (
		absf(place.x) <= size.x / 2.0
		and absf(place.z) <= size.z / 2.0
		and place.y >= -0.5
		and place.y <= size.y
	)


## The damage of the fire, at each [constant FIRE_INTERVAL], to a zombie born with
## [param full_health]. Rounded up, so that it always burns down in time.
static func fire_damage(full_health: int) -> int:
	return ceili(full_health / float(FIRE_HITS))


## m from the sound where a zombie stops, for its own [param number]: always the same for each one.
static func lure_stop(number: int) -> float:
	var share := float(posmod(number, LURE_PLACES)) / (LURE_PLACES - 1)
	return lerpf(LURE_STOPS.x, LURE_STOPS.y, share)


## True when a zombie called by the sound, at [param zombie], goes for the player at
## [param player] (N272-A).
static func breaks_lure(zombie: Vector3, player: Vector3) -> bool:
	var sideways := Vector2(player.x - zombie.x, player.z - zombie.z).length()
	return sideways <= LURE_REACH and absf(player.y - zombie.y) <= HealthRules.ATTACK_HEIGHT


## The key and the text by the panel, with no key when there is nothing to do. [param action] is
## what the trap does, as in "Incendiar as bombas", and [param cost] is what this player pays, by
## her class (N255-A). [param key] is the name of the key to interact (K24-Ok).
static func prompt(key: String, state: State, action: String, cost: int) -> PackedStringArray:
	if state == State.READY:
		return [key, "%s · %s" % [action, MoneyRules.format(cost)]]
	return ["", "Armadilha ligada" if state == State.WORKING else "Armadilha recarregando"]
