class_name Papers
extends Node3D
## The papers that the guns throw, on this PC (PES-36): the sticky notes of the Sprint (N79-A)
## and the paper balls of the Daily (X94-A). Each PC draws its own, from the lines of each
## shot: its own shots at once, and the ones of the others when the server tells them.
## The oldest of each kind go away past [constant PaperRules.MAX_COUNT] (N75-A, N82-Ok).

const GROUP := &"papers"
const BALL_COLOR := Color(0.95, 0.95, 0.92)  # N82-Ok

var _note_mesh := QuadMesh.new()
var _note_materials: Array[StandardMaterial3D] = []
var _ball_mesh: ArrayMesh
var _ball_material := StandardMaterial3D.new()

@onready var _notes: Node3D = $Notes
@onready var _balls: Node3D = $Balls


func _ready() -> void:
	add_to_group(GROUP)
	_note_mesh.size = Vector2.ONE * PostItRules.SIZE
	for color in PostItRules.COLORS:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 1.0
		material.cull_mode = BaseMaterial3D.CULL_DISABLED  # paper shows on both sides
		_note_materials.append(material)
	_ball_mesh = _crumple()
	_ball_material.albedo_color = BALL_COLOR
	_ball_material.roughness = 1.0


## Throws one paper of [param weapon] for each of the [param directions] of a shot, seen
## leaving the gun at [param muzzle]. The lines go from [param origin], the eye of who shot,
## as the damage does.
func throw(weapon: int, muzzle: Vector3, origin: Vector3, directions: PackedVector3Array) -> void:
	if Network.dedicated:
		return  # nobody sees this screen
	for direction in directions:
		var target := origin + direction * WeaponRules.RANGE
		var query := PhysicsRayQueryParameters3D.create(origin, target, Gun.SHOT_MASK)
		query.collide_with_areas = true
		var hit := get_world_3d().direct_space_state.intersect_ray(query)
		if hit.is_empty():
			hit = {"position": target, "normal": -direction, "collider": null}
		if weapon == WeaponRules.Weapon.SPRINT:
			_throw_note(muzzle, direction, hit)
		else:
			_throw_ball(muzzle, direction, hit)
	_remove_oldest(_notes)
	_remove_oldest(_balls)


## Shows [param paper] at [param opacity], from 1 to 0. The papers share their materials until
## one starts to fade.
static func fade(paper: MeshInstance3D, opacity: float) -> void:
	if opacity >= 1.0:
		return
	var own := paper.material_override as StandardMaterial3D
	if own.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
		own = own.duplicate()
		own.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		paper.material_override = own
	own.albedo_color.a = opacity


func _throw_note(muzzle: Vector3, direction: Vector3, hit: Dictionary) -> void:
	var look := PostItRules.look(direction)
	var note := PostIt.new()
	note.mesh = _note_mesh
	note.material_override = _note_materials[int(look.x)]
	note.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_notes.add_child(note)
	note.throw(muzzle, hit.position, hit.normal, look.y, hit.collider)


func _throw_ball(muzzle: Vector3, direction: Vector3, hit: Dictionary) -> void:
	var ball := PaperBall.new()
	ball.mesh = _ball_mesh
	ball.material_override = _ball_material
	ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_balls.add_child(ball)
	ball.throw(muzzle, direction, hit.position, hit.normal, hit.collider != null)


func _remove_oldest(kind: Node3D) -> void:
	var papers: Array[Node] = []
	for paper in kind.get_children():
		if not paper.is_queued_for_deletion():
			papers.append(paper)
	for index in PaperRules.surplus(papers.size()):
		papers[index].queue_free()


## A crumpled ball: a sphere of few faces, with each corner pushed in by its own amount.
func _crumple() -> ArrayMesh:
	var sphere := SphereMesh.new()
	sphere.radius = PaperBallRules.SIZE / 2.0
	sphere.height = PaperBallRules.SIZE
	sphere.radial_segments = 8
	sphere.rings = 5
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)  # flat faces, like folded paper
	for corner in sphere.get_faces():
		var spot := (corner * 10000.0).round()  # the faces that meet at a corner move it alike
		tool.add_vertex(corner * lerpf(0.75, 1.1, absi(hash(Vector3i(spot))) % 100 / 100.0))
	tool.generate_normals()
	return tool.commit()
