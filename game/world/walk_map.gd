class_name WalkMap
extends NavigationRegion3D
## A piece of the navigation map of the zombies (Z4-A). A map may have several, side by side: a
## door that opens or a bus that stops builds again only its own piece, and not the whole city.
## Godot joins the pieces where their edges meet. The horde finds them by their group. The origin
## of the node is in the middle of the piece, on the floor.

const GROUP := &"walk_maps"
const SOURCE_GROUP := &"navigation_mesh_source_group"
const BOTTOM := -10.0  # m under the origin
const TOP := 14.0  # m over it
## m read around the piece and left out: without it, its edges would not reach the next piece.
const BORDER := 1.0

## The size of the piece, along X and Z.
@export var size := Vector2(40, 40)
## True for a piece far from where the match starts: it is built the first time without stopping
## the game, and is ready before anybody gets there.
@export var in_background := false

var _again := false  # something changed while it was being built


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	var mesh := NavigationMesh.new()
	mesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
	mesh.geometry_source_group_name = SOURCE_GROUP
	# Only the collisions: reading the pictures would stop the game to fetch them from the GPU.
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.cell_height = 0.05
	mesh.agent_height = 1.8
	mesh.agent_radius = 0.5
	mesh.agent_max_climb = 0.2
	mesh.border_size = BORDER
	var corner := Vector3(-size.x / 2.0 - BORDER, BOTTOM, -size.y / 2.0 - BORDER)
	var whole := Vector3(size.x + 2.0 * BORDER, TOP - BOTTOM, size.y + 2.0 * BORDER)
	mesh.filter_baking_aabb = AABB(corner, whole)
	navigation_mesh = mesh
	bake_finished.connect(_on_bake_finished)


## Server only, when the match opens: builds it for the first time.
func build() -> void:
	if not is_baking():
		bake_navigation_mesh(in_background)


## Builds the pieces within [param reach] m of [param point] again, without stopping the game. Only
## the ones already built once, or being built: the horde does it when the match opens, on the
## server, and nobody else needs them.
static func rebuild_at(tree: SceneTree, point: Vector3, reach := 0.0) -> void:
	for piece: WalkMap in tree.get_nodes_in_group(GROUP):
		var built := piece.is_baking() or piece.navigation_mesh.get_polygon_count() > 0
		if built and piece.covers(point, reach):
			piece.rebuild()


func covers(point: Vector3, reach := 0.0) -> bool:
	var local := to_local(point)
	return absf(local.x) <= size.x / 2.0 + reach and absf(local.z) <= size.y / 2.0 + reach


func rebuild() -> void:
	if is_baking():
		_again = true
	else:
		bake_navigation_mesh(true)


func _on_bake_finished() -> void:
	if _again:
		_again = false
		rebuild.call_deferred()
