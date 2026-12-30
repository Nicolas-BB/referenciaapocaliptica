class_name SequenceRules
extends RefCounted
## Pure rules for the puzzle of the data center (RF-51, N278-A): the rows of cabinets light up one
## after the other, and the group repeats the sequence on the panels, each with a color and symbol.

## What the puzzle waits for: somebody to ask for the sequence, its end, or the panels.
enum Phase { IDLE, SHOWING, LISTENING }

const SYMBOLS: Array[String] = ["triângulo", "círculo", "quadrado", "cruz"]
const STEPS := 5  # lights in the sequence
const LEAD_TIME := 0.8  # s from the request to the first light, to turn around
const ON_TIME := 0.7  # s of each light
const OFF_TIME := 0.35  # s between two of them: about one light a second, far from a flash (RNF)
const DESK_DISTANCE := 1.9  # m from the wall behind the desk, measured from the feet
const PANEL_DISTANCE := 1.4  # m from a panel


## A sequence drawn by [param rng], with never the same symbol twice in a row.
static func draw(rng: RandomNumberGenerator) -> PackedInt32Array:
	var order := PackedInt32Array()
	while order.size() < STEPS:
		var symbol := rng.randi_range(0, SYMBOLS.size() - 1)
		if order.is_empty() or order[-1] != symbol:
			order.append(symbol)
	return order


## s to show it all.
static func show_time() -> float:
	return LEAD_TIME + STEPS * (ON_TIME + OFF_TIME)


## The symbol lit [param time] s after the request, or -1 between two lights.
static func lit(order: PackedInt32Array, time: float) -> int:
	if time < LEAD_TIME:
		return -1
	var step := int((time - LEAD_TIME) / (ON_TIME + OFF_TIME))
	if step >= order.size():
		return -1
	var since := time - LEAD_TIME - step * (ON_TIME + OFF_TIME)
	return order[step] if since < ON_TIME else -1


## How many are right after a press of [param symbol] with [param entered] right before: one more,
## or -1 for a mistake.
static func press(order: PackedInt32Array, entered: int, symbol: int) -> int:
	return entered + 1 if order[entered] == symbol else -1


static func is_done(entered: int) -> bool:
	return entered >= STEPS


## The key and the text by the desk.
static func desk_prompt(key: String, phase: Phase, solved: bool) -> PackedStringArray:
	if solved:
		return ["", "Cabos religados"]
	if phase == Phase.SHOWING:
		return ["", "Observe os armários"]
	if phase == Phase.LISTENING:
		return [key, "Ver a sequência de novo"]
	return [key, "Ver a sequência dos armários"]


## The key and the text by the panel of [param symbol].
static func panel_prompt(key: String, phase: Phase, symbol: int) -> PackedStringArray:
	if phase == Phase.SHOWING:
		return ["", "Observe os armários"]
	if phase == Phase.LISTENING:
		return [key, "Apertar: %s" % SYMBOLS[symbol]]
	return ["", "Veja a sequência na mesa de controle"]
