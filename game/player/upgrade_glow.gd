class_name UpgradeGlow
extends RefCounted
## The shine over any of the gun models: blue on the upgraded ones (X230-A), in the hand, in the
## hand of a colleague, on the floor and in the machine; and golden, in place of the blue, on the
## gun of who has the bonus of the war cry (X295-A).

enum Shine { NONE, UPGRADED, BOOSTED }

const SHADER := preload("res://game/player/upgrade_glow.gdshader")
const GOLD := Color(1.0, 0.62, 0.12)
## The parts of a gun model that are not the gun: they already have their own light.
const EFFECTS: Array[StringName] = [&"Flash", &"Glass", &"Beam", &"Waves"]
const SHOWN := &"upgrade_glow"  # the mark on a model that shines

static var _material: ShaderMaterial = null
static var _gold_material: ShaderMaterial = null


## Gives [param model] its shine, or takes it off. Cheap to call every frame: it only works on a
## change.
static func show_on(model: Node3D, upgraded: bool, boosted := false) -> void:
	var shine := Shine.UPGRADED if upgraded else Shine.NONE
	if boosted:
		shine = Shine.BOOSTED
	if model.get_meta(SHOWN, Shine.NONE) == shine:
		return
	model.set_meta(SHOWN, shine)
	var overlay: Material = null
	if shine != Shine.NONE:
		overlay = gold_material() if boosted else material()
	for part in model.get_children():
		if not part.name in EFFECTS:
			_paint(part, overlay)


## One material for every gun. The menu also shows it for a moment, for the video card to prepare.
static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = SHADER
	return _material


static func gold_material() -> ShaderMaterial:
	if _gold_material == null:
		_gold_material = ShaderMaterial.new()
		_gold_material.shader = SHADER
		_gold_material.set_shader_parameter("color", GOLD)
	return _gold_material


static func _paint(node: Node, overlay: Material) -> void:
	var mesh := node as MeshInstance3D
	if mesh != null:
		mesh.material_overlay = overlay
	for child in node.get_children():
		_paint(child, overlay)
