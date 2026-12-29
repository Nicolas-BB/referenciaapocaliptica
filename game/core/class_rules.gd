class_name ClassRules
extends RefCounted
## Pure rules for the 4 classes of the players (RF-69, N233-A), one for each character (N234-B,
## N244-A): a class is the index of the character in [constant PlayerRules.CHARACTERS]. Two
## players may have the same one (N60-A), and it adds up with the coffee (N256-A).

## In the order of [constant PlayerRules.CHARACTERS]: Bia, Jobis, João and Coronel.
enum Class { SUPPORT, DEV, INFRA, SALES }

const NAMES: Array[String] = ["Suporte", "Dev", "Infra", "Comercial"]
## The two advantages of each class, as the menu shows them (H58-A).
const PERKS: Array[String] = [
	"Reanima 2 vezes mais rápido\nQuem ela reanima volta com 100 de vida",
	"Recarrega 30% mais rápido\nLeva 50% a mais de munição na reserva",
	"Prega tábuas 2 vezes mais rápido\nComeça com 150 de vida",
	"Ganha 20% a mais de dinheiro\nPaga 10% a menos em tudo",
]

## The skill of each class, for the menu, after its key (RF-80). The others come one per version
## (D69-A).
const SKILLS: Array[String] = [
	"Cura um colega à distância, ou a si mesma",
	"Arma uma torreta que atira sozinha",
	"Levanta uma barreira que segura os zumbis",
	"",
]

const REVIVE_PACE := 2.0  # times faster, the Support (N233-A)
const REVIVE_HEALTH := 100  # of who the Support revives (N253-A)
const RELOAD := 0.3  # share faster, the Dev (N233-A)
const RESERVE := 1.5  # times the reserve, the Dev (N254-A)
const REBUILD_PACE := 2.0  # times faster, the Infra (N233-A)
const HEALTH := 50  # more, the Infra (N233-A)
const EARNINGS := 1.2  # times, the Sales (N233-A)
const DISCOUNT := 0.9  # times the price of everything, the Sales (N255-A)


## How many times faster [param character] revives a colleague.
static func revive_pace(character: int) -> float:
	return REVIVE_PACE if character == Class.SUPPORT else 1.0


## The health of who [param character] revives.
static func revive_health(character: int) -> int:
	return REVIVE_HEALTH if character == Class.SUPPORT else DownRules.REVIVE_HEALTH


## How many times faster [param character] puts the boards back.
static func rebuild_pace(character: int) -> float:
	return REBUILD_PACE if character == Class.INFRA else 1.0


## The full health, with the coffee of [param levels] (N256-A).
static func max_health(character: int, levels: PackedInt32Array) -> int:
	return CoffeeRules.max_health(levels) + (HEALTH if character == Class.INFRA else 0)


## How many times faster the reload goes, with the coffee of [param levels]: the two shares add
## up (N256-A).
static func reload_pace(character: int, levels: PackedInt32Array) -> float:
	return CoffeeRules.reload_pace(levels) + (RELOAD if character == Class.DEV else 0.0)


## Times the reserve of every gun.
static func reserve(character: int) -> float:
	return RESERVE if character == Class.DEV else 1.0


## What [param character] gets when the others would get [param amount].
static func earned(character: int, amount: int) -> int:
	return roundi(amount * EARNINGS) if character == Class.SALES else amount


## What [param character] pays for something that costs [param price]. A price below 0 is not for
## sale, and stays so.
static func cost(character: int, price: int) -> int:
	return roundi(price * DISCOUNT) if character == Class.SALES and price > 0 else price
