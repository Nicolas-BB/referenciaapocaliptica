class_name WeaponRules
extends RefCounted
## Pure rules for the guns and the zombie health (Z3-Ok, F14-A): the pistol of M2, the two
## guns of the wall, Daily and Sprint (G12-A, G13-A), with their prices (G14-A), and the two
## of the mystery box (G38-A): the megaphone, Deploy (N164-A), and the scanner, Deadline (N169-A).
## On the screen they have plain names, "Escopeta", "Metralhadora", "Megafone" and "Leitor a Laser"
## (X257); the code keeps the first ones. Then come four guns with real bullets, "Trovão",
## "Marimbondo", "Sertão" and "Coice" (G46-A, G47-A), and four more (G50-A): "Gavião", with a scope,
## "Britadeira", heavy to carry, "Ferrão", a crossbow whose arrow goes through zombies, and "Rojão",
## whose grenades burst ([GrenadeRules]). The first four and the "Ferrão" are also on walls; the
## others, the megaphone and the scanner only come from the box (G52-Ok).
## The PC that shoots counts ammo, rate and spread; the server applies the damage (L12-A).
## The values are proposed, to be tuned by playing.

enum Weapon {
	PISTOL,
	DAILY,
	SPRINT,
	DEPLOY,
	DEADLINE,
	REVOLVER,
	SMG,
	RIFLE,
	DOUBLE_BARREL,
	SNIPER,
	HEAVY,
	CROSSBOW,
	LAUNCHER,
}

const ZOMBIE_HEALTH := 70  # in wave 1 (N228-A; was 100, G3-B)
const DAMAGE := 25  # the pistol, per shot: 3 to the body, 2 to the head (G3-B, N228-A)
const HEADSHOT_MULTIPLIER := 2  # G4-A; the head is a ball that follows the animation (X52-A)
const SHOT_INTERVAL := 0.15  # s, the pistol: the shortest time between two shots (G5-A)
const MAGAZINE := 12  # shots of the pistol (G6-A)
const RELOAD_TIME := 1.5  # s, the pistol (G6-A)
const HIP_SPREAD_DEG := 1.5  # degrees around the crosshair, the pistol not aiming (G7-A)
const RANGE := 100.0  # m, more than the whole map
const AIM_ZOOM := 0.8  # of the field of view, while aiming: 60 degrees of the 75 (G8-A)
const AIM_TIME := 0.15  # s to go into the aim and out of it (G8-A, X10-A)
const SCOPE_ZOOM := 0.25  # the same through the scope of the Sniper: 4 times closer (G50-A)
const HEAVY_PACE := 0.8  # of the speed of the player, with the Heavy in the hand (G50-A)
const ARROW_TARGETS := 3  # zombies in a line that an arrow of the Crossbow goes through (G50-A)
const INFINITE := -1  # a reserve that never ends: the pistol (N28-A)
const MAX_WEAPONS := 2  # the pistol and one more (G9-A)
const SWITCH_TIME := 0.4  # s to put a gun down and bring the other up (N30-A)
const BUY_DISTANCE := 1.5  # m from the wall gun, measured from the feet (K6-A)
const UPGRADED := 100  # added to the number of a gun that went through the machine (PES-62)

## The values of each gun. "pellets" is how many lines one shot traces (the Daily spreads 8);
## "damage" is per line. An automatic gun fires while the button is held. "article" goes before
## the name in the texts. The ones that no wall sells have no price (G38-A, G52-Ok).
const STATS := {
	Weapon.PISTOL:
	{
		"name": "Grampeador",
		"article": "o",
		"damage": DAMAGE,
		"pellets": 1,
		"interval": SHOT_INTERVAL,
		"automatic": false,
		"magazine": MAGAZINE,
		"reserve": INFINITE,
		"reload": RELOAD_TIME,
		"hip_spread": HIP_SPREAD_DEG,
		"aim_spread": 0.0,
		"price": 0,
		"ammo_price": 0,
	},
	Weapon.DAILY:
	{
		"name": "Escopeta",
		"article": "a",
		"damage": 15,
		"pellets": 8,
		"interval": 0.8,
		"automatic": false,
		"magazine": 6,
		"reserve": 30,
		"reload": 2.5,
		"hip_spread": 6.0,
		"aim_spread": 4.0,
		"price": 750,
		"ammo_price": 300,
	},
	Weapon.SPRINT:
	{
		"name": "Metralhadora",
		"article": "a",
		"damage": 30,
		"pellets": 1,
		"interval": 0.1,
		"automatic": true,
		"magazine": 30,
		"reserve": 120,
		"reload": 2.0,
		"hip_spread": 2.5,
		"aim_spread": 0.0,
		"price": 1250,
		"ammo_price": 500,
	},
	Weapon.DEPLOY:
	{
		"name": "Megafone",
		"article": "o",
		"damage": 50,  # each hit of the scream, 4 per second (N175-A)
		"pellets": 1,
		"interval": 0.0,  # the charge already spaces the screams (N162-A)
		"automatic": false,
		"magazine": 4,
		"reserve": 20,
		"reload": 3.0,
		"hip_spread": 0.0,
		"aim_spread": 0.0,
		"price": 0,
		"ammo_price": 0,
	},
	Weapon.DEADLINE:
	{
		"name": "Leitor a Laser",
		"article": "o",
		"damage": 0,  # the laser does not hurt: only the blast does (N182-A, DeadlineRules)
		"pellets": 1,
		"interval": 0.0,
		"automatic": true,
		"magazine": 10,  # s of laser stuck to a zombie (N169-A, N181-A)
		"reserve": 40,
		"reload": 3.0,  # N180-A
		"hip_spread": 0.0,
		"aim_spread": 0.0,
		"price": 0,
		"ammo_price": 0,
	},
	Weapon.REVOLVER:
	{
		"name": "Trovão",
		"article": "o",
		"damage": 90,
		"pellets": 1,
		"interval": 0.5,
		"automatic": false,
		"magazine": 6,
		"reserve": 36,
		"reload": 2.4,
		"hip_spread": 2.0,
		"aim_spread": 0.0,
		"price": 1000,  # G52-Ok, as the ones of the next four with a price
		"ammo_price": 400,
	},
	Weapon.SMG:
	{
		"name": "Marimbondo",
		"article": "o",
		"damage": 18,
		"pellets": 1,
		"interval": 1.0 / 15.0,
		"automatic": true,
		"magazine": 32,
		"reserve": 160,
		"reload": 1.8,
		"hip_spread": 3.0,
		"aim_spread": 1.0,
		"price": 1000,
		"ammo_price": 400,
	},
	Weapon.RIFLE:
	{
		"name": "Sertão",
		"article": "o",
		"damage": 40,
		"pellets": 1,
		"interval": 0.125,
		"automatic": true,
		"magazine": 30,
		"reserve": 120,
		"reload": 2.2,
		"hip_spread": 3.0,
		"aim_spread": 0.0,
		"price": 2000,
		"ammo_price": 800,
	},
	Weapon.DOUBLE_BARREL:
	{
		"name": "Coice",
		"article": "o",
		"damage": 30,
		"pellets": 8,
		"interval": 0.5,
		"automatic": false,
		"magazine": 2,
		"reserve": 24,
		"reload": 2.2,
		"hip_spread": 7.0,
		"aim_spread": 5.0,
		"price": 1500,
		"ammo_price": 600,
	},
	Weapon.SNIPER:
	{
		"name": "Gavião",
		"article": "o",
		"damage": 250,
		"pellets": 1,
		"interval": 1.25,
		"automatic": false,
		"magazine": 5,
		"reserve": 25,
		"reload": 2.8,
		"hip_spread": 5.0,
		"aim_spread": 0.0,
		"price": 0,
		"ammo_price": 0,
	},
	Weapon.HEAVY:
	{
		"name": "Britadeira",
		"article": "a",
		"damage": 35,
		"pellets": 1,
		"interval": 0.1,
		"automatic": true,
		"magazine": 100,
		"reserve": 200,
		"reload": 5.0,
		"hip_spread": 4.0,
		"aim_spread": 1.5,
		"price": 0,
		"ammo_price": 0,
	},
	Weapon.CROSSBOW:
	{
		"name": "Ferrão",
		"article": "o",
		"damage": 200,
		"pellets": 1,
		"interval": 0.3,  # only between the two arrows of an upgraded one
		"automatic": false,
		"magazine": 1,
		"reserve": 20,
		"reload": 1.5,
		"hip_spread": 2.0,
		"aim_spread": 0.0,
		"price": 1750,
		"ammo_price": 700,
	},
	Weapon.LAUNCHER:
	{
		"name": "Rojão",
		"article": "o",
		"damage": 250,  # in the middle of the blast (GrenadeRules)
		"pellets": 1,
		"interval": 1.0,
		"automatic": false,
		"magazine": 4,
		"reserve": 12,
		"reload": 3.0,
		"hip_spread": 1.0,
		"aim_spread": 0.0,
		"price": 0,
		"ammo_price": 0,
	},
}


## The number of [param weapon] upgraded in the machine (N194-A). It goes everywhere the number of
## a gun goes: the slots, the hand, the floor and the network.
static func upgrade(weapon: int) -> int:
	return base(weapon) + UPGRADED


static func is_upgraded(weapon: int) -> bool:
	return weapon >= UPGRADED


## The gun of [enum Weapon] behind [param weapon], upgraded or not: for the values, the models
## and the sounds. The knife ([constant KnifeRules.HELD]) stays as it is.
static func base(weapon: int) -> int:
	return weapon - UPGRADED if is_upgraded(weapon) else weapon


## The place in [param guns] of [param weapon], upgraded or not, or -1: nobody has the same gun
## twice.
static func find(guns: Array[int], weapon: int) -> int:
	for index in guns.size():
		if base(guns[index]) == base(weapon):
			return index
	return -1


## "Escopeta", or "Escopeta Turbo" when upgraded (X257; it was "2.0", X230-A).
static func weapon_name(weapon: int) -> String:
	var gun_name: String = _stats(weapon).name
	return "%s Turbo" % gun_name if is_upgraded(weapon) else gun_name


## "Munição da Escopeta", "Munição do Megafone".
static func ammo_text(weapon: int) -> String:
	return "Munição d%s %s" % [_stats(weapon).article, weapon_name(weapon)]


## The name with its article: "a Escopeta", "o Megafone".
static func name_with_article(weapon: int) -> String:
	return "%s %s" % [_stats(weapon).article, weapon_name(weapon)]


static func pellets(weapon: int) -> int:
	return _stats(weapon).pellets


## True when the gun fires while the button is held; with the [param coffee], the pistol too
## (N190-A).
static func is_automatic(weapon: int, coffee := false) -> bool:
	return _stats(weapon).automatic or (coffee and base(weapon) == Weapon.PISTOL)


## The shortest time between two shots, in s: half with the [param coffee], but on the pistol,
## which fires by itself instead (N189-A, N190-A).
static func interval(weapon: int, coffee := false) -> float:
	var time: float = _stats(weapon).interval
	return time if base(weapon) == Weapon.PISTOL else time / PowerUpRules.pace(coffee)


## Bigger when upgraded (N195-A).
static func magazine(weapon: int) -> int:
	var size: int = _stats(weapon).magazine
	return roundi(size * UpgradeRules.AMMO) if is_upgraded(weapon) else size


## The reserve of a full gun, or [constant INFINITE]. Bigger when upgraded (N195-A), and
## [param share] times that for the class of the player, in [method ClassRules.reserve] (N254-A).
static func max_reserve(weapon: int, share := 1.0) -> int:
	var reserve: int = _stats(weapon).reserve
	if reserve == INFINITE:
		return INFINITE
	return roundi(reserve * share * (UpgradeRules.AMMO if is_upgraded(weapon) else 1.0))


static func reload_time(weapon: int) -> float:
	return _stats(weapon).reload


## The damage of one line of a shot: double on the head (G3-B, G4-A), and double again when
## upgraded (N195-A).
static func damage(headshot: bool, weapon: int = Weapon.PISTOL) -> int:
	var amount: int = _stats(weapon).damage
	if is_upgraded(weapon):
		amount *= UpgradeRules.DAMAGE
	return amount * HEADSHOT_MULTIPLIER if headshot else amount


## True when the gun fires: loaded, not reloading and not too soon (G5-A, G6-A).
static func can_shoot(
	ammo: int, reloading: bool, time_since_shot: float, weapon: int = Weapon.PISTOL, coffee := false
) -> bool:
	return ammo > 0 and not reloading and time_since_shot >= interval(weapon, coffee)


## True when R reloads: a magazine that is not full, with something in the reserve (G6-A).
static func can_reload(
	ammo: int, reloading: bool, reserve := INFINITE, weapon: int = Weapon.PISTOL
) -> bool:
	return ammo < magazine(weapon) and reserve != 0 and not reloading


## True when a click on an empty magazine starts the reload by itself (G6-A).
static func reloads_on_click(ammo: int, reloading: bool, reserve := INFINITE) -> bool:
	return ammo <= 0 and not reloading and reserve != 0


## True when a click on the trigger only makes the click of an empty gun (X150-Ok): nothing in
## the magazine nor in the reserve.
static func dry_fires(ammo: int, reloading: bool, reserve: int) -> bool:
	return ammo <= 0 and not reloading and reserve == 0


## The magazine and the reserve after a reload: the magazine fills from the reserve, which
## never ends on the pistol (N28-A). Returns (magazine, reserve).
static func after_reload(ammo: int, reserve: int, weapon: int) -> Vector2i:
	var missing := magazine(weapon) - ammo
	if reserve == INFINITE:
		return Vector2i(magazine(weapon), INFINITE)
	var taken := mini(missing, reserve)
	return Vector2i(ammo + taken, reserve - taken)


## True when the magazine and the reserve are full: buying ammo does nothing (G14-A).
## [param share] is the one of [method max_reserve].
static func ammo_full(ammo: int, reserve: int, weapon: int, share := 1.0) -> bool:
	var full_reserve := reserve == INFINITE or reserve >= max_reserve(weapon, share)
	return ammo >= magazine(weapon) and full_reserve


## True when an empty magazine reloads by itself, with no click: the Crossbow, arrow by arrow
## (G50-A).
static func reloads_alone(weapon: int) -> bool:
	return base(weapon) == Weapon.CROSSBOW


## How many zombies in a line one line of a shot goes through.
static func targets(weapon: int) -> int:
	return ARROW_TARGETS if base(weapon) == Weapon.CROSSBOW else 1


## Times the speed of the player with [param weapon] in the hand.
static func pace(weapon: int) -> float:
	return HEAVY_PACE if base(weapon) == Weapon.HEAVY else 1.0


## True when aiming [param weapon] fills the screen with a scope.
static func has_scope(weapon: int) -> bool:
	return base(weapon) == Weapon.SNIPER


## Times the field of view while aiming; the mouse turns slower by the same (G8-A).
static func aim_zoom(weapon: int) -> float:
	return SCOPE_ZOOM if has_scope(weapon) else AIM_ZOOM


## The field of view while aiming, from the one the player picked in the options (K20-A).
static func aim_fov(fov: float, weapon: int = Weapon.PISTOL) -> float:
	return fov * aim_zoom(weapon)


## The cone of the shot, in degrees (G7-A, G12-A, G13-A).
static func spread_degrees(aiming: bool, weapon: int = Weapon.PISTOL) -> float:
	return _stats(weapon).aim_spread if aiming else _stats(weapon).hip_spread


## A direction inside a cone of [param spread_deg] degrees around [param forward].
## [param roll_a] and [param roll_b] are random numbers from 0 to 1: the first one picks how
## far from the center, the second one to which side, so that every spot of the cone is as
## likely as any other.
static func spread_direction(
	forward: Vector3, spread_deg: float, roll_a: float, roll_b: float
) -> Vector3:
	var axis := forward.normalized()
	if spread_deg <= 0.0:
		return axis
	var max_cos := cos(deg_to_rad(spread_deg))
	var angle := acos(lerpf(1.0, max_cos, roll_a))
	var side := axis.cross(Vector3.UP)
	if side.is_zero_approx():
		side = axis.cross(Vector3.RIGHT)  # looking straight up or down
	side = side.normalized().rotated(axis, roll_b * TAU)
	return axis.rotated(side, angle)


## True when the feet of the player are close enough to the wall gun to buy it (K6-A).
## The server adds a little [param slack], since the position it knows comes from the owner.
static func can_buy(wall: Vector3, player: Vector3, slack := 0.0) -> bool:
	return wall.distance_to(player) <= BUY_DISTANCE + slack


## What the wall asks for [param weapon]: the gun, or its ammo when the player has it (G14-A).
static func price(weapon: int, owned: Array[int]) -> int:
	return _stats(weapon).ammo_price if find(owned, weapon) >= 0 else _stats(weapon).price


## The guns after buying [param weapon]: a free slot takes it; with both slots full, it takes
## the place of the gun in the hand, [param hand] (G9-A). Buying a gun she has changes nothing,
## but an upgraded one takes the place of the same gun not upgraded.
static func after_buying(owned: Array[int], hand: int, weapon: int) -> Array[int]:
	var result: Array[int] = []
	result.assign(owned)
	var same := find(result, weapon)
	if same >= 0:
		result[same] = maxi(result[same], weapon)
	elif result.size() < MAX_WEAPONS:
		result.append(weapon)
	else:
		result[hand] = weapon
	return result


## The key and the text by the wall gun (H13-A, H28-A): buy the gun, buy its ammo, or
## "Munição cheia", with no key. [param key] is the name of the key to interact (K24-Ok), and
## [param cost] is what this player pays, by her class (N255-A).
static func buy_prompt(
	key: String, weapon: int, owned: bool, full: bool, cost: int
) -> PackedStringArray:
	if owned and full:
		return ["", "Munição cheia"]
	if owned:
		return [key, "%s · %s" % [ammo_text(weapon), MoneyRules.format(cost)]]
	return [key, "Comprar %s · %s" % [weapon_name(weapon), MoneyRules.format(cost)]]


## The reserve on the screen: "∞" on the pistol (H14-A).
static func reserve_text(reserve: int) -> String:
	return "∞" if reserve == INFINITE else str(reserve)


static func _stats(weapon: int) -> Dictionary:
	return STATS[base(weapon)]
