extends GutTest

const BOX := preload("res://game/world/mystery_box.tscn")
const MOVE := MysteryBox.LID_TIME + 0.2

var _box: MysteryBox
var _lid: Node3D


func before_each() -> void:
	_box = BOX.instantiate() as MysteryBox
	add_child_autofree(_box)
	_lid = _box.get_node("Lid")


func test_the_lid_starts_closed() -> void:
	await wait_seconds(MOVE)
	assert_almost_eq(_lid.rotation.x, 0.0, 0.01)


func test_the_draw_opens_the_lid() -> void:
	_box.start(1, WeaponRules.Weapon.DAILY)
	await wait_seconds(MOVE)
	assert_almost_eq(_lid.rotation.x, MysteryBox.LID_ANGLE, 0.01)


func test_the_lid_closes_when_the_gun_is_taken() -> void:
	_box.start(1, WeaponRules.Weapon.DAILY)
	await wait_seconds(MOVE)
	_box.clear()
	await wait_seconds(MOVE)
	assert_almost_eq(_lid.rotation.x, 0.0, 0.01)
