class_name RackLights
extends Node
## The small lights of the cabinets of the data center (X258-A) swing slowly, on each PC. With the
## flashing lights off in the options, they stay lit (X115-A). One of these goes in each map that
## uses [constant MATERIAL].

const MATERIAL: ShaderMaterial = preload("res://game/world/materials/rack.tres")


func _ready() -> void:
	Options.changed.connect(_apply_options)
	_apply_options()


## A small cabinet, for the menu to prepare the video card.
static func sample() -> Node3D:
	var block := MeshInstance3D.new()
	block.mesh = BoxMesh.new()
	block.material_override = MATERIAL
	return block


func _apply_options() -> void:
	MATERIAL.set_shader_parameter(&"blinking", 1.0 if Options.flashing else 0.0)
