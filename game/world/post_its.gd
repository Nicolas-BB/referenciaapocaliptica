class_name PostIts
extends Node3D
## The sticky notes of the Daily on this PC (PES-36, N72-C). Each PC draws its own, from the
## lines of each shot: its own shots at once, and the ones of the others when the server tells
## them. The oldest go away past [constant PostItRules.MAX_COUNT] (N75-A).

const GROUP := &"post_its"

var _materials: Array[StandardMaterial3D] = []
var _mesh := QuadMesh.new()
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group(GROUP)
	_mesh.size = Vector2.ONE * PostItRules.SIZE
	for color in PostItRules.COLORS:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 1.0
		material.cull_mode = BaseMaterial3D.CULL_DISABLED  # paper shows on both sides
		_materials.append(material)


## Throws one note for each of the [param directions] of a shot, seen leaving the gun at
## [param muzzle]. The lines go from [param origin], the eye of who shot, as the damage does.
func throw(muzzle: Vector3, origin: Vector3, directions: PackedVector3Array) -> void:
	if Network.dedicated:
		return  # nobody sees this screen
	for index in directions.size():
		var direction := directions[index]
		var target := origin + direction * WeaponRules.RANGE
		var query := PhysicsRayQueryParameters3D.create(origin, target, Gun.SHOT_MASK)
		query.collide_with_areas = true
		var hit := get_world_3d().direct_space_state.intersect_ray(query)
		var note := PostIt.new()
		note.mesh = _mesh
		note.material_override = _materials[index % _materials.size()]
		note.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(note)
		var roll := _rng.randf_range(-PI, PI)
		if hit.is_empty():
			note.throw(muzzle, target, -direction, roll, null)
		else:
			note.throw(muzzle, hit.position, hit.normal, roll, hit.collider)
	_remove_oldest()


func _remove_oldest() -> void:
	var notes: Array[Node] = []
	for note in get_children():
		if not note.is_queued_for_deletion():
			notes.append(note)
	for index in PostItRules.surplus(notes.size()):
		notes[index].queue_free()
