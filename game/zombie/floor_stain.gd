class_name FloorStain
extends MeshInstance3D
## The dark stain on the floor under a zombie, when the options turn the real shadows off
## (X111-A). It looks for the floor below, so it also lies flat on the ramp.

const WORLD_MASK := 1
const FROM := 0.6  # m above the feet, where it starts to look for the floor
const DOWN := 1.2  # m it looks down
const GAP := 0.02  # m above the floor, not to flicker with it

@onready var _zombie: Node3D = get_parent()


func _ready() -> void:
	top_level = true
	Options.changed.connect(_apply_options)
	_apply_options()


func _apply_options() -> void:
	hide()  # until it finds the floor
	set_physics_process(not Options.shadows)


func _physics_process(_delta: float) -> void:
	var feet := _zombie.global_position
	var query := PhysicsRayQueryParameters3D.create(
		feet + Vector3.UP * FROM, feet + Vector3.DOWN * (DOWN - FROM), WORLD_MASK
	)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	visible = not hit.is_empty()
	if visible:
		var normal: Vector3 = hit.normal
		global_transform = Transform3D(
			Basis(Quaternion(Vector3.UP, normal)), hit.position + normal * GAP
		)
