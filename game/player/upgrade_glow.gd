class_name UpgradeGlow
extends RefCounted
## The blue shine of the upgraded guns (X230-A), over any of the gun models: in the hand, in the
## hand of a colleague, on the floor and in the machine.

const SHADER := preload("res://game/player/upgrade_glow.gdshader")
## The parts of a gun model that are not the gun: they already have their own light.
const EFFECTS: Array[StringName] = [&"Flash", &"Glass", &"Beam", &"Waves"]
const SHOWN := &"upgrade_glow"  # the mark on a model that shines

static var _material: ShaderMaterial = null


## Turns the shine of [param model] on or off. Cheap to call every frame: it only works on a
## change.
static func show_on(model: Node3D, on: bool) -> void:
	if model.get_meta(SHOWN, false) == on:
		return
	model.set_meta(SHOWN, on)
	for part in model.get_children():
		if not part.name in EFFECTS:
			_paint(part, material() if on else null)


## One material for every gun. The menu also shows it for a moment, for the video card to prepare.
static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = SHADER
	return _material


static func _paint(node: Node, overlay: Material) -> void:
	var mesh := node as MeshInstance3D
	if mesh != null:
		mesh.material_overlay = overlay
	for child in node.get_children():
		_paint(child, overlay)
