class_name SafeRules
extends RefCounted
## Pure rules for the puzzle of the mall (RF-51, N279-A): a safe with a code of 3 numbers, each one
## on a tag in a different shop. The dots of the tag say its place in the code.

const DIGITS := 3  # N279-A
const APART := 13.0  # m between two shops with a tag, whenever the place has room for it
const DISTANCE := 1.9  # m from the wall behind the safe, measured from the feet
const WRONG_TIME := 2.0  # s without typing after a mistake
const FORGET_TIME := 8.0  # s without a key until the numbers typed go away


## A code drawn by [param rng], from 000 to 999.
static func draw_code(rng: RandomNumberGenerator) -> PackedInt32Array:
	var code := PackedInt32Array()
	while code.size() < DIGITS:
		code.append(rng.randi_range(0, 9))
	return code


## Where the tag of each number is, in pairs: the shop, never twice the same nor near another one
## with a tag (N288-A), and the place in it. Each shop is given by where it is, in m.
static func draw_spots(
	shops: PackedVector2Array, places: int, rng: RandomNumberGenerator
) -> PackedInt32Array:
	var left := range(shops.size())
	var spots := PackedInt32Array()
	while spots.size() < DIGITS * 2 and not left.is_empty():
		var shop: int = left.pop_at(rng.randi_range(0, left.size() - 1))
		spots.append(shop)
		spots.append(rng.randi_range(0, places - 1))
		var far := left.filter(
			func(other: int) -> bool: return shops[other].distance_to(shops[shop]) >= APART
		)
		if not far.is_empty():
			left = far
	return spots


## The numbers typed after one more: always a new list, for the Synchronizer to notice.
static func type(typed: PackedInt32Array, digit: int) -> PackedInt32Array:
	var after := typed.duplicate()
	if digit >= 0 and digit <= 9 and typed.size() < DIGITS:
		after.append(digit)
	return after


static func is_full(typed: PackedInt32Array) -> bool:
	return typed.size() >= DIGITS


## The number of a key of the keyboard, on the top row or on the numeric pad, or -1.
static func digit_of(key: Key) -> int:
	if key >= KEY_0 and key <= KEY_9:
		return key - KEY_0
	if key >= KEY_KP_0 and key <= KEY_KP_9:
		return key - KEY_KP_0
	return -1


## What the display shows: "4 _ _".
static func display(typed: PackedInt32Array) -> String:
	var parts := PackedStringArray()
	for index in DIGITS:
		parts.append(str(typed[index]) if index < typed.size() else "_")
	return " ".join(parts)


## The key and the text by the safe.
static func prompt(key: String, typing: bool, wrong: bool, solved: bool) -> PackedStringArray:
	if solved:
		return ["", "Peça da antena recolhida"]
	if wrong:
		return ["", "Senha errada"]
	if typing:
		return ["0 a 9", "Digite a senha"]
	return [key, "Digitar a senha do cofre"]
