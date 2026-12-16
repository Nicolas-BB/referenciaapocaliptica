extends RefCounted
## What the crosshair of the ping mode is on (PES-45): the point and the name of the piece of the
## map, as it is in the scene files, like "Geometry/WallOffices" or "Furniture/Solid/Desk1".

const MASK := 1  # physics layer 1 (world)
const REACH := 60.0  # m
const TOUCH := 0.03  # m: a piece stuck to a wall, like a logo, is this close to it

var _world: Node3D
var _solids: Array[CSGShape3D] = []  # with collision: the physics finds the point on them
var _visuals: Array[GeometryInstance3D] = []  # without: only their boxes can be tested


func _init(world: Node3D) -> void:
	_world = world
	_collect(world)


## {"position", "piece"}, or {} when the crosshair is on nothing.
func at(from: Vector3, direction: Vector3) -> Dictionary:
	var found := {}
	var limit := REACH
	var query := PhysicsRayQueryParameters3D.create(from, from + direction * REACH, MASK)
	var hit := _world.get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		limit = from.distance_to(hit.position) + TOUCH
		found = {"position": hit.position, "piece": _name_of(_solid_at(hit))}
	for visual in _visuals:
		if not is_instance_valid(visual) or not visual.is_visible_in_tree():
			continue
		var distance := _distance_to(visual, from, direction)
		if distance < limit:
			limit = distance
			found = {"position": from + direction * distance, "piece": _name_of(visual)}
	return found


func _collect(node: Node) -> void:
	if node is CSGShape3D and not (node is CSGCombiner3D):
		var shape := node as CSGShape3D
		if _collides(shape):
			_solids.append(shape)
		else:
			_visuals.append(shape)
		return  # the parts inside it are holes
	if node is GeometryInstance3D and not (node is CSGCombiner3D):
		_visuals.append(node)
	for child in node.get_children():
		_collect(child)


static func _collides(shape: CSGShape3D) -> bool:
	var top := shape
	while top.get_parent() is CSGShape3D:
		top = top.get_parent()
	return top.use_collision


## The physics only knows the whole group of blocks: the piece is the smallest one there.
func _solid_at(hit: Dictionary) -> Node:
	var best: Node = hit.collider
	var best_volume := INF
	for solid in _solids:
		if not (hit.collider as Node).is_ancestor_of(solid) and hit.collider != solid:
			continue
		var box := solid.get_aabb().grow(TOUCH)
		if box.get_volume() < best_volume and box.has_point(solid.to_local(hit.position)):
			best = solid
			best_volume = box.get_volume()
	return best


## The parts of a scene used in the map, like the wheels of a chair, go by the name of the chair.
func _name_of(node: Node) -> String:
	var named := node
	var furniture := _world.get_node_or_null("Furniture")
	while named != _world and named.owner != _world and named.owner != furniture:
		if named.owner == null:
			break
		named = named.owner
	return str(_world.get_path_to(named))


static func _distance_to(visual: GeometryInstance3D, from: Vector3, direction: Vector3) -> float:
	var inverse := visual.global_transform.affine_inverse()
	var box := visual.get_aabb().grow(0.01)
	var start := inverse * from
	if box.has_point(start):
		return INF
	var hit: Variant = box.intersects_ray(start, (inverse.basis * direction).normalized())
	if hit == null:
		return INF
	return from.distance_to(visual.global_transform * (hit as Vector3))
