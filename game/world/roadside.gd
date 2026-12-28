class_name Roadside
extends Node3D
## Puts the places of Ivaiporã by the road (W107-A) where [RoadsideRules] says, in the order of its
## list, each one on a patch of grass. They are only scenery, and the same on every PC. The origin
## of the node is on the ground, in the middle of the city.

const FAR := 100.0  # m from the camera: the fog hides them before that
const GRASS_POINTS := 36
const GRASS_ROUGH := 0.07  # how much the edge of the grass goes in, from 0 to 1
const GRASS_HEIGHT := -0.01  # m: over the ground of the field, and under the road

@export var grass: Material


## Before anything else is built: the navigation map reads where they are.
func _enter_tree() -> void:
	for place: RoadsideRules.Place in RoadsideRules.Place.values():
		(get_child(place) as Node3D).transform = RoadsideRules.pose(place)


func _ready() -> void:
	for place: RoadsideRules.Place in RoadsideRules.Place.values():
		var lawn := MeshInstance3D.new()
		lawn.mesh = _lawn(RoadsideRules.REACHES[place])
		lawn.position.y = GRASS_HEIGHT
		get_child(place).add_child(lawn)
	for picture: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		picture.visibility_range_end = FAR
		picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for light: Light3D in find_children("*", "Light3D", true, false):
		light.distance_fade_enabled = true
		light.distance_fade_begin = FAR * 0.7
		light.distance_fade_length = FAR * 0.2


func _lawn(reach: float) -> ArrayMesh:
	var outline := PackedVector2Array()
	for index in GRASS_POINTS:
		var angle := index * TAU / GRASS_POINTS
		var rough := 0.5 + 0.5 * sin(angle * 5.0) * sin(angle * 8.0 + 1.0)
		outline.append(Vector2.from_angle(angle) * reach * (1.0 - GRASS_ROUGH * rough))
	return flat(outline, grass)


## A flat sheet on the ground, with the [param outline], (x, z), around its origin.
static func flat(outline: PackedVector2Array, material: Material) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_material(material)
	tool.set_normal(Vector3.UP)
	for index in outline.size():
		var next := outline[(index + 1) % outline.size()]
		for point: Vector2 in [Vector2.ZERO, outline[index], next]:
			tool.set_uv(point)
			tool.add_vertex(Vector3(point.x, 0.0, point.y))
	return tool.commit()
