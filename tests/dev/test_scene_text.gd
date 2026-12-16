extends GutTest
## Tests for the text of the map file that the build mode changes (PES-42, W35-A).

const SceneText := preload("res://game/dev/scene_text.gd")
const MAP := "res://game/world/office_furniture.tscn"
const SMALL := """[gd_scene load_steps=3 format=3]

[ext_resource type="PackedScene" path="res://game/world/fern.tscn" id="1_fern"]

[sub_resource type="BoxMesh" id="BoxMesh_a"]

[node name="Root" type="Node3D"]

[node name="Solid" type="Node3D" parent="."]

[node name="Desk1" type="Node3D" parent="Solid"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 1, 0, 0)
visible = false

[node name="Gap" type="Node3D" parent="Solid/Desk1"]

[node name="Map" parent="." instance=ExtResource("1_fern")]

[editable path="Map"]
"""


func _at(x: float) -> Transform3D:
	return Transform3D(Basis.IDENTITY, Vector3(x, 0, 0))


func test_the_map_stays_the_same_when_nothing_changes() -> void:
	var text := FileAccess.get_file_as_string(MAP)
	assert_eq(SceneText.new(text).to_text(), text)


func test_moving_a_piece_changes_only_its_line() -> void:
	var scene := SceneText.new(SMALL)
	scene.set_transform("Solid/Desk1", _at(2.5))
	assert_eq(scene.to_text(), SMALL.replace("0, 0, 1, 1, 0, 0)", "0, 0, 1, 2.5, 0, 0)"))


func test_a_piece_without_a_transform_gets_one() -> void:
	var scene := SceneText.new(SMALL)
	scene.set_transform("Map", _at(3))
	assert_string_contains(
		scene.to_text(),
		'instance=ExtResource("1_fern")]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 3, 0, 0)'
	)


func test_removing_a_piece_removes_what_is_inside() -> void:
	var scene := SceneText.new(SMALL)
	scene.remove("Solid/Desk1")
	assert_false(scene.has_node("Solid/Desk1"))
	assert_false(scene.has_node("Solid/Desk1/Gap"))
	assert_true(scene.has_node("Solid"))


func test_removing_a_piece_removes_its_editable_line() -> void:
	var scene := SceneText.new(SMALL)
	scene.remove("Map")
	assert_false(scene.to_text().contains("[editable"))


func test_a_copy_has_everything_that_is_inside() -> void:
	var scene := SceneText.new(SMALL)
	scene.copy("Solid/Desk1", "Desk2", _at(4))
	assert_true(scene.has_node("Solid/Desk1/Gap"))
	assert_true(scene.has_node("Solid/Desk2/Gap"))
	var copied := scene.to_text().get_slice('name="Desk2"', 1)
	assert_string_contains(copied.get_slice("[node", 0), "0, 0, 1, 4, 0, 0)\nvisible = false")


func test_a_copy_of_an_editable_piece_is_editable() -> void:
	var scene := SceneText.new(SMALL)
	scene.copy("Map", "Map2", _at(1))
	assert_string_contains(scene.to_text(), '[editable path="Map2"]')


func test_a_new_piece_uses_the_scene_already_in_the_file() -> void:
	var scene := SceneText.new(SMALL)
	scene.add_instance("Solid", "Fern1", "res://game/world/fern.tscn", _at(1))
	var text := scene.to_text()
	assert_true(scene.has_node("Solid/Fern1"))
	assert_eq(text.count("[ext_resource"), 1)
	assert_string_contains(text, "load_steps=3 ")


func test_a_new_kind_of_piece_adds_its_scene() -> void:
	var scene := SceneText.new(SMALL)
	scene.add_instance("Solid", "Monitor1", "res://game/world/monitor.tscn", _at(1))
	var text := scene.to_text()
	assert_string_contains(text, 'path="res://game/world/monitor.tscn" id="2_monitor"]')
	assert_string_contains(text, 'parent="Solid" instance=ExtResource("2_monitor")]')
	assert_string_contains(text, "load_steps=4 ")


func test_the_numbers_are_short() -> void:
	var turned := Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(0.1000001, -0.54, 1.23456))
	assert_eq(
		SceneText.transform_text(turned),
		"Transform3D(0, 0, 1, 0, 1, 0, -1, 0, 0, 0.1, -0.54, 1.235)"
	)


func test_the_changed_map_still_opens() -> void:
	var scene := SceneText.new(FileAccess.get_file_as_string(MAP))
	scene.copy("WorldMap", "WorldMap2", _at(1))
	scene.copy("Solid/Desk1", "Desk3", _at(2))
	scene.add_instance("Props", "Chair1", "res://game/world/office_chair.tscn", _at(3))
	scene.remove("Props/Fern")
	var path := "user://test_map.tscn"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(scene.to_text())
	file.close()
	var packed := (
		ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	)
	DirAccess.remove_absolute(path)
	var map := packed.instantiate()
	assert_true(map.has_node("WorldMap2"))
	assert_true(map.has_node("Solid/Desk3"))
	assert_true(map.has_node("Props/Chair1"))
	assert_false(map.has_node("Props/Fern"))
	map.free()
