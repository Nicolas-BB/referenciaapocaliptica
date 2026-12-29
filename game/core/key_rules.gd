class_name KeyRules
extends RefCounted
## Pure rules for changing the keys (RF-44, K21-A), with tests: what may change, the swap when a
## key is already in use, and the name of each key on the screen.
## A key is kept as one number, its code: a key of the keyboard by its place on it (the physical
## keycode), and a button of the mouse as a negative number. 0 is no key.

const NONE := 0
const CROUCH_ALT := "crouch_alt"  # the second key of "crouch" (K23-A)

## The lines of the keys screen, in order. Each one is an action of the game, with one key.
const NAMES: Dictionary[String, String] = {
	"move_forward": "Andar para a frente",
	"move_back": "Andar para trás",
	"move_left": "Andar para a esquerda",
	"move_right": "Andar para a direita",
	"sprint": "Correr",
	"jump": "Pular",
	"crouch": "Agachar",
	CROUCH_ALT: "Agachar (alternativa)",
	"shoot": "Atirar",
	"aim": "Mirar",
	"reload": "Recarregar",
	"interact": "Interagir",
	"toggle_flashlight": "Lanterna",
	"use_medkit": "Kit médico",
	"use_skill": "Habilidade da classe",
	"weapon_1": "Arma 1",
	"weapon_2": "Arma 2",
	"weapon_3": "Régua",
	"melee": "Golpe de régua",
}

## Never given to an action: the menu, the FPS counter, the wheel (K21-A), and the Windows key,
## which takes the player out of the game.
const FIXED: Array[int] = [
	KEY_ESCAPE,
	KEY_F3,
	KEY_META,
	-MOUSE_BUTTON_WHEEL_UP,
	-MOUSE_BUTTON_WHEEL_DOWN,
	-MOUSE_BUTTON_WHEEL_LEFT,
	-MOUSE_BUTTON_WHEEL_RIGHT,
]

const KEY_NAMES: Dictionary[int, String] = {
	-MOUSE_BUTTON_LEFT: "Botão esquerdo",
	-MOUSE_BUTTON_RIGHT: "Botão direito",
	-MOUSE_BUTTON_MIDDLE: "Botão do meio",
	-MOUSE_BUTTON_XBUTTON1: "Botão lateral 1",
	-MOUSE_BUTTON_XBUTTON2: "Botão lateral 2",
	KEY_SPACE: "Espaço",
	KEY_UP: "Seta para cima",
	KEY_DOWN: "Seta para baixo",
	KEY_LEFT: "Seta para a esquerda",
	KEY_RIGHT: "Seta para a direita",
	KEY_CAPSLOCK: "Caps Lock",
	KEY_PAGEUP: "Page Up",
	KEY_PAGEDOWN: "Page Down",
	KEY_KP_ENTER: "Num Enter",
	KEY_KP_ADD: "Num +",
	KEY_KP_SUBTRACT: "Num -",
	KEY_KP_MULTIPLY: "Num *",
	KEY_KP_DIVIDE: "Num /",
	KEY_KP_PERIOD: "Num ,",
}


## The action of the game that the line [param slot] changes.
static func action_of(slot: String) -> String:
	return "crouch" if slot == CROUCH_ALT else slot


## The code of the key or button in [param event], or [constant NONE] if it may not be used.
static func code_of(event: InputEvent) -> int:
	if event is InputEventKey:
		return clean_code((event as InputEventKey).physical_keycode)
	if event is InputEventMouseButton:
		return clean_code(-(event as InputEventMouseButton).button_index)
	return NONE


## The file of the options can be edited by hand: anything that is not a usable key is
## [constant NONE].
static func clean_code(value: Variant) -> int:
	if not value is int or value in FIXED:
		return NONE
	return value if value >= -MOUSE_BUTTON_XBUTTON2 and value < KEY_UNKNOWN else NONE


## The event that the game waits for, from any keyboard or mouse.
static func event_of(code: int) -> InputEvent:
	var event: InputEvent
	if code < 0:
		event = InputEventMouseButton.new()
		event.button_index = -code
	else:
		event = InputEventKey.new()
		event.physical_keycode = code
	event.device = -1
	return event


## [param keys] with [param code] in the line [param slot]. If another line had it, that line
## gets the old key of this one, so no action is left without a key (K22-A).
static func change(
	keys: Dictionary[String, int], slot: String, code: int
) -> Dictionary[String, int]:
	var result := keys.duplicate()
	var other: Variant = keys.find_key(code)
	if other != null:
		result[other] = keys[slot]
	result[slot] = code
	return result


## The keys of this PC: the [param defaults] with the changes in [param saved]. One at a time,
## as on the screen, so even a file with a repeated key gives each action a key of its own.
static func with_changes(
	defaults: Dictionary[String, int], saved: Dictionary
) -> Dictionary[String, int]:
	var result := defaults.duplicate()
	for slot: String in defaults:
		var code := clean_code(saved.get(slot, NONE))
		if code != NONE:
			result = change(result, slot, code)
	return result


## As the screen shows it: "E", "Espaço", "Botão esquerdo". [param code] is already the one of
## the letter on the key, which depends on the keyboard.
static func key_name(code: int) -> String:
	if code in KEY_NAMES:
		return KEY_NAMES[code]
	if code >= KEY_KP_0 and code <= KEY_KP_9:
		return "Num %d" % (code - KEY_KP_0)
	if code > KEY_SPACE and code < KEY_SPECIAL:
		return String.chr(code)  # letters, numbers and signs, like "Ç" and ","
	return OS.get_keycode_string(code)
