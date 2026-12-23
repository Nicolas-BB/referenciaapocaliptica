class_name ZombieEyes
extends MeshInstance3D
## The two small yellow lights in the eyes of a zombie, on every PC. They follow the face of the
## animation and go out when it dies. One mesh for each kind, shared by all of them, and no real
## light: it costs almost nothing to the weak PCs.

const SHADER := preload("res://game/zombie/eyes.gdshader")
const SIZE := 0.09  # m: how wide the halo of each eye is, in the file of the model
const FACE := {"Head": 1.0}  # the bones that move the face, unless the kind says others

static var _meshes := {}  # kind -> the mesh with its two eyes

var _skeleton: Skeleton3D
var _shares := {}  # bone -> how much of the face it moves
var _from_bones := {}  # bone -> from the skeleton to it, at rest


## Adds the eyes of [param kind] to its [param skeleton].
func build(kind: ZombieKinds.Kind, skeleton: Skeleton3D) -> void:
	name = "Eyes"
	_skeleton = skeleton
	var face: Dictionary = ZombieBody.MODELS[kind].get("face", FACE)
	for bone_name: String in face:
		var bone := skeleton.find_bone(bone_name)
		_shares[bone] = face[bone_name]
		_from_bones[bone] = skeleton.get_bone_global_rest(bone).affine_inverse()
	mesh = _mesh(kind, skeleton.global_basis.get_scale().x / skeleton.owner.scale.x)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	skeleton.add_child(self)


## Puts the eyes on the face of the animation, moved by the bones the same way as the skin.
func follow() -> void:
	var place := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO)
	for bone: int in _shares:
		var moved: Transform3D = _skeleton.get_bone_global_pose(bone) * _from_bones[bone]
		var share: float = _shares[bone]
		place.origin += moved.origin * share
		place.basis.x += moved.basis.x * share
		place.basis.y += moved.basis.y * share
		place.basis.z += moved.basis.z * share
	transform = place


## [param unit] is how many m one unit of the skeleton has: its bones are in cm.
static func _mesh(kind: ZombieKinds.Kind, unit: float) -> ArrayMesh:
	if _meshes.has(kind):
		return _meshes[kind]
	var data: Dictionary = ZombieBody.MODELS[kind]
	var material := ShaderMaterial.new()
	material.shader = SHADER
	if data.has("eye_color"):
		material.set_shader_parameter(&"color", data.eye_color)
		material.set_shader_parameter(&"reach", data.eye_reach)
	var tool := SurfaceTool.new()
	var quad := QuadMesh.new()  # it faces +Z, like the file
	quad.size = Vector2.ONE * SIZE / unit
	for eye: Vector3 in data.eyes:
		tool.append_from(quad, 0, Transform3D(Basis(), eye / unit))
	tool.set_material(material)
	_meshes[kind] = tool.commit()
	return _meshes[kind]
