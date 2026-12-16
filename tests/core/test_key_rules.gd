extends GutTest
## Tests for changing the keys in game/core/key_rules.gd (RF-44, K21-A to K24-Ok).

const KEYS: Dictionary[String, int] = {
	"reload": KEY_R,
	"toggle_flashlight": KEY_F,
	"shoot": -MOUSE_BUTTON_LEFT,
}


func test_every_line_is_an_action_of_the_game_with_a_key_of_its_own() -> void:
	var codes: Array[int] = []
	for slot: String in KeyRules.NAMES:
		var action := KeyRules.action_of(slot)
		assert_true(ProjectSettings.has_setting("input/" + action), action)
		var events: Array = ProjectSettings.get_setting("input/" + action).events
		var code := KeyRules.code_of(events[1 if slot == KeyRules.CROUCH_ALT else 0])
		assert_ne(code, KeyRules.NONE, slot)
		assert_does_not_have(codes, code, slot)
		codes.append(code)


func test_a_free_key_changes_only_one_action() -> void:
	var keys := KeyRules.change(KEYS, "reload", KEY_G)
	assert_eq(keys["reload"], KEY_G)
	assert_eq(keys["toggle_flashlight"], KEY_F)
	assert_eq(KEYS["reload"], KEY_R)


func test_a_key_in_use_swaps_the_two_actions() -> void:
	var keys := KeyRules.change(KEYS, "toggle_flashlight", KEY_R)
	assert_eq(keys["toggle_flashlight"], KEY_R)
	assert_eq(keys["reload"], KEY_F)


func test_the_same_key_again_changes_nothing() -> void:
	assert_eq(KeyRules.change(KEYS, "reload", KEY_R), KEYS)


func test_the_mouse_and_the_keyboard_can_swap() -> void:
	var keys := KeyRules.change(KEYS, "reload", -MOUSE_BUTTON_LEFT)
	assert_eq(keys["reload"], -MOUSE_BUTTON_LEFT)
	assert_eq(keys["shoot"], KEY_R)


func test_the_saved_changes_come_back_the_same() -> void:
	var saved := {"reload": KEY_F, "toggle_flashlight": -MOUSE_BUTTON_LEFT, "shoot": KEY_R}
	assert_eq(KeyRules.with_changes(KEYS, saved), saved)


func test_a_broken_file_still_gives_each_action_a_key_of_its_own() -> void:
	var saved := {"reload": KEY_G, "toggle_flashlight": KEY_G, "shoot": "left", "dance": KEY_H}
	var keys := KeyRules.with_changes(KEYS, saved)
	assert_eq(keys.size(), KEYS.size())
	assert_eq(keys["toggle_flashlight"], KEY_G)
	assert_eq(keys["shoot"], -MOUSE_BUTTON_LEFT)
	assert_eq(keys["reload"], KEY_F)


func test_the_fixed_keys_are_refused() -> void:
	for code in KeyRules.FIXED:
		assert_eq(KeyRules.code_of(KeyRules.event_of(code)), KeyRules.NONE)
	assert_eq(KeyRules.clean_code(KEY_UNKNOWN), KeyRules.NONE)
	assert_eq(KeyRules.clean_code(-200), KeyRules.NONE)
	assert_eq(KeyRules.code_of(InputEventMouseMotion.new()), KeyRules.NONE)


func test_the_event_of_a_code_gives_the_code_back() -> void:
	for code: int in [KEY_G, KEY_CTRL, -MOUSE_BUTTON_LEFT, -MOUSE_BUTTON_XBUTTON2]:
		assert_eq(KeyRules.code_of(KeyRules.event_of(code)), code)


func test_the_names_of_the_keys() -> void:
	assert_eq(KeyRules.key_name(KEY_E), "E")
	assert_eq(KeyRules.key_name(KEY_1), "1")
	assert_eq(KeyRules.key_name(KEY_SPACE), "Espaço")
	assert_eq(KeyRules.key_name(KEY_CTRL), "Ctrl")
	assert_eq(KeyRules.key_name(KEY_SHIFT), "Shift")
	assert_eq(KeyRules.key_name(KEY_COMMA), ",")
	assert_eq(KeyRules.key_name(KEY_KP_7), "Num 7")
	assert_eq(KeyRules.key_name(-MOUSE_BUTTON_LEFT), "Botão esquerdo")
