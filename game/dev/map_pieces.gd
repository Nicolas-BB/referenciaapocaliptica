extends RefCounted
## The pieces of the furniture scene, for the build mode (PES-42): which nodes make a piece,
## the one under the crosshair, and what each piece leans on.
## A piece is a node of the scene with the parts next to it, like "Desk1" with "Desk1LegWest".
## The nodes in [constant GROUPS] only hold pieces.

## What a piece leans on: it decides where the piece goes when the crosshair moves.
enum Support { FLOOR, WALL, CEILING }

const BuildRules := preload("res://game/dev/build_rules.gd")
const GROUPS: Array[String] = ["Solid", "Decor", "CeilingLights", "Props"]
const MASK := 1  # physics layer 1 (world): the surfaces a piece leans on
const REACH := 40.0  # m: how far the crosshair sees
const PROBE_INSIDE := 0.05  # m inside the piece where the search for the floor starts
const PROBE_OUTSIDE := 0.1  # m outside the piece where it ends
const CORNER_PROBE := 0.4  # how far from the middle the corners are, as a part of the size
const WALL_GAP := 0.1  # m: a piece in the air this close to a wall hangs on it
const WALL_SLACK := 0.3  # m: pieces stuck to a wall still count as in front of it

var _root: Node3D


func _init(root: Node3D) -> void:
	_root = root


## Every piece: its main nodes, without the parts.
func mains() -> Array[Node3D]:
	var found: Array[Node3D] = []
	for parent in _parents():
		for node in parent.get_children():
			if node is Node3D and not (parent == _root and GROUPS.has(str(node.name))):
				if _main_of(node) == node:
					found.append(node)
	return found


## The nodes of the piece: the main one first, then its parts.
func nodes_of(main: Node3D) -> Array[Node3D]:
	var nodes: Array[Node3D] = [main]
	for other in main.get_parent().get_children():
		if other is Node3D and BuildRules.is_part(main.name, other.name):
			nodes.append(other)
	return nodes


## The nodes of the other pieces that are on top of this one, like the monitors on a desk: they
## move together with it (F24-A).
func on_top_of(main: Node3D) -> Array[Node3D]:
	var found: Array[Node3D] = []
	var surfaces: Array[VisualInstance3D] = []
	for node in nodes_of(main):
		surfaces.append_array(visuals_of(node))
	for other in mains():
		if other == main:
			continue
		var nodes := nodes_of(other)
		var box := box_of(nodes)
		var bottom := box.get_center() + Vector3.DOWN * box.size.y * 0.5
		for surface in surfaces:
			if BuildRules.rests_on(bottom, surface.get_aabb(), surface.global_transform):
				found.append_array(nodes)
				break
	return found


## The path of the node in the scene file, like "Solid/Desk1".
func path_of(node: Node3D) -> String:
	return str(_root.get_path_to(node))


## The names already used next to [param node], for the name of a copy.
static func names_in(parent: Node) -> PackedStringArray:
	var names := PackedStringArray()
	for node in parent.get_children():
		names.append(node.name)
	return names


## The piece the camera looks at, or null. Most pieces have no body for the physics, so this
## tests the box of each visible part, and drops what is behind a wall.
func looked_at(from: Vector3, direction: Vector3) -> Node3D:
	var limit := REACH
	var wall := cast(from, from + direction * REACH)
	if not wall.is_empty():
		limit = from.distance_to(wall.position) + WALL_SLACK
	var best: Node3D = null
	for main in mains():
		for node in nodes_of(main):
			for visual in visuals_of(node):
				var distance := _distance_to(visual, from, direction)
				if distance < limit:
					limit = distance
					best = main
	return best


## The visible parts of a node, itself included.
static func visuals_of(node: Node) -> Array[VisualInstance3D]:
	var found: Array[VisualInstance3D] = []
	if node is VisualInstance3D and not (node is CSGCombiner3D):
		found.append(node)
		if node is CSGShape3D:
			return found  # its box already has the parts inside it
	for child in node.get_children():
		found.append_array(visuals_of(child))
	return found


## The box around the whole piece, in the world.
static func box_of(nodes: Array[Node3D]) -> AABB:
	var box := AABB()
	var empty := true
	for node in nodes:
		for visual in visuals_of(node):
			var own := visual.global_transform * visual.get_aabb()
			box = own if empty else box.merge(own)
			empty = false
	return box


## What the piece leans on now, with the point of it that touches and the direction that comes
## out of the surface: {"support", "anchor", "normal"}.
func support_of(box: AABB) -> Dictionary:
	var middle := box.get_center()
	var bottom := _surface_by(box, box.position.y, Vector3.DOWN)
	if bottom != Vector3.INF:
		return {"support": Support.FLOOR, "anchor": bottom, "normal": Vector3.UP}
	var top := _surface_by(box, box.end.y, Vector3.UP)
	if top != Vector3.INF:
		return {"support": Support.CEILING, "anchor": top, "normal": Vector3.DOWN}
	var nearest := WALL_GAP
	var lowest := Vector3(middle.x, box.position.y, middle.z)
	var found := {"support": Support.FLOOR, "anchor": lowest, "normal": Vector3.UP}
	for side: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		var half := BuildRules.reach(box, side)
		var hit := cast(middle, middle + side * (half + WALL_GAP))
		if hit.is_empty():
			continue
		var gap := absf(middle.distance_to(hit.position) - half)  # it may go into a wall a bit
		if gap < nearest:
			nearest = gap
			found = {"support": Support.WALL, "anchor": hit.position, "normal": -side}
	return found


## Where the piece goes with the crosshair on [param hit]: {"place", "wall"}, or {} when that
## surface is no good for it. "wall" comes out of the wall the piece touches, or is zero.
func place_for(support: Support, hit: Dictionary, box: AABB) -> Dictionary:
	var point: Vector3 = hit.position
	var normal: Vector3 = hit.normal
	var on_wall := absf(normal.y) < 0.5
	match support:
		Support.WALL:
			return {"place": point, "wall": normal} if on_wall else {}
		Support.FLOOR:
			if normal.y > 0.5:
				return {"place": point, "wall": Vector3.ZERO}
		Support.CEILING:
			if normal.y < -0.5:
				return {"place": point, "wall": Vector3.ZERO}
	if not on_wall:
		return {}
	# On a wall, a piece of the floor or of the ceiling goes next to it.
	var beside := point + normal * BuildRules.reach(box, normal)
	var way := Vector3.DOWN if support == Support.FLOOR else Vector3.UP
	var surface := cast(beside, beside + way * REACH)
	return {} if surface.is_empty() else {"place": surface.position, "wall": normal}


func cast(from: Vector3, to: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from, to, MASK)
	query.hit_back_faces = false  # a search that starts inside a piece ignores the piece itself
	return _root.get_world_3d().direct_space_state.intersect_ray(query)


## The middle of the box on the surface that touches its side at [param height], or INF when
## there is none. The corners count too: the middle of a piece may be over a gap.
func _surface_by(box: AABB, height: float, way: Vector3) -> Vector3:
	var middle := box.get_center()
	for corner: Vector2 in [
		Vector2.ZERO, Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2.ONE
	]:
		var offset := corner * Vector2(box.size.x, box.size.z) * CORNER_PROBE
		var point := Vector3(middle.x + offset.x, height, middle.z + offset.y)
		var hit := cast(point - way * PROBE_INSIDE, point + way * PROBE_OUTSIDE)
		if not hit.is_empty():
			return Vector3(middle.x, hit.position.y, middle.z)
	return Vector3.INF


func _parents() -> Array[Node]:
	var parents: Array[Node] = [_root]
	for group in GROUPS:
		if _root.has_node(group):
			parents.append(_root.get_node(group))
	return parents


## The node itself, or the piece it is a part of.
static func _main_of(node: Node) -> Node:
	for other in node.get_parent().get_children():
		if BuildRules.is_part(other.name, node.name):
			return other
	return node


static func _distance_to(visual: VisualInstance3D, from: Vector3, direction: Vector3) -> float:
	var inverse := visual.global_transform.affine_inverse()
	var box := visual.get_aabb().grow(0.01)
	var local_from := inverse * from
	if box.has_point(local_from):
		return INF
	var hit: Variant = box.intersects_ray(local_from, (inverse.basis * direction).normalized())
	if hit == null:
		return INF
	return from.distance_to(visual.global_transform * (hit as Vector3))
