class_name ShotTarget
extends Node3D
## Something that every gun can hurt and is not a [Zombie]: Fabiano and the power boxes that feed
## his shield (RF-35). Its children on layer 3 are what the shots see: a body and, with a head, an
## [Area3D] that takes double, like the one of a zombie (N366-A). The origin is at its feet.
## The guns come here with their hits; who owns it listens to [signal hurt] and says when it is
## [member open], on every PC.

signal hurt(amount: int)  ## Server only.

const GROUP := &"shot_targets"
const LAYER := 4  # physics layer 3, the one of the zombies

## m, for the ones that aim at the whole body.
@export var tall := 1.8
## m from its middle to its side: the knife and the blasts count from there.
@export var radius := 0.35

## False while the shots do nothing to it: with the shield, broken or out of the fight.
var open := false


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	set_solid(false)


## The one a line of a shot hit, or null.
static func hit_by(collider: Object) -> ShotTarget:
	var part := collider as CollisionObject3D
	return part.get_parent() as ShotTarget if part != null else null


static func is_head(collider: Object) -> bool:
	return collider is Area3D and hit_by(collider) != null


## The ones the shots hurt now.
static func all_open(tree: SceneTree) -> Array[ShotTarget]:
	var found: Array[ShotTarget] = []
	for target: ShotTarget in tree.get_nodes_in_group(GROUP):
		if target.open:
			found.append(target)
	return found


## With [param value] false, nothing touches it: it is not in the match.
func set_solid(value: bool) -> void:
	for part in get_children():
		if part is CollisionObject3D:
			(part as CollisionObject3D).set_deferred("collision_layer", LAYER if value else 0)


## How far [param point] is from its body, in m; 0 inside it.
func away_from(point: Vector3) -> float:
	var height := clampf(point.y, global_position.y, global_position.y + tall)
	var closest := Vector3(global_position.x, height, global_position.z)
	return maxf(0.0, point.distance_to(closest) - radius)


## Server only: a hit of [param amount]. The one-shot kills only double it (N311-A).
func take(amount: int, overclock: bool) -> void:
	if open:
		hurt.emit(amount * 2 if overclock else amount)
