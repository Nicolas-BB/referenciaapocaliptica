class_name LaserBeam
extends Node3D
## The laser of the Deadline on this PC (X216-A): a thin red line with a glow around it and a dot
## at its end. It leaves this node, on the glass of the scanner, which lights up with it (X221-A).

const COLOR := Color(1.0, 0.08, 0.05)
const CORE_WIDTH := 0.006  # m
const GLOW_WIDTH := 0.03  # m
const DOT_SIZE := 0.12  # m

var _lines: Array[MeshInstance3D] = []
var _dot: MeshInstance3D

@onready var _glass: Node3D = $"../Glass"


func _ready() -> void:
	_lines = [_line(CORE_WIDTH, Color(1.0, 0.45, 0.4)), _line(GLOW_WIDTH, Color(COLOR, 0.25))]
	_dot = _make_dot()
	turn_off()


## Goes on, up to [param end], in the world.
func point_at(end: Vector3) -> void:
	_glass.show()
	show()
	var length := global_position.distance_to(end)
	for line in _lines:
		line.visible = length > 0.01
		if line.visible:
			var up := (
				Vector3.UP if absf((end - global_position).normalized().y) < 0.99 else Vector3.RIGHT
			)
			line.look_at_from_position(global_position.lerp(end, 0.5), end, up)
			line.scale = Vector3(1.0, 1.0, length)
	# A little before the end, or the wall would cut the dot.
	_dot.global_position = end.move_toward(global_position, DOT_SIZE / 2.0)


func turn_off() -> void:
	_glass.hide()
	hide()


## A bar 1 m long, along Z.
func _line(width: float, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width, width, 1.0)
	return _part(mesh, _light(color))


func _make_dot() -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * DOT_SIZE
	var material := _light(COLOR)
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	var gradient := Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var circle := GradientTexture2D.new()
	circle.gradient = gradient
	circle.fill = GradientTexture2D.FILL_RADIAL
	circle.fill_from = Vector2(0.5, 0.5)
	circle.fill_to = Vector2(1.0, 0.5)
	material.albedo_texture = circle
	return _part(quad, material)


## Light adds to what is behind it, and the dark does not touch it.
func _light(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.albedo_color = color
	return material


func _part(mesh: Mesh, material: StandardMaterial3D) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.top_level = true  # placed in the world, whatever the size of the gun
	add_child(part)
	return part
