class_name Bullets
extends Node3D
## The bullets of the real guns, on this PC (G46-A): a bright line from the gun to what the shot
## hit, and a spark there, when it is not a zombie. As the [Papers], each PC draws its own, from the
## lines of each shot: its own shots at once, and the ones of the others when the server tells them.

const GROUP := &"bullets"
const WIDTH := 0.012  # m
const COLOR := Color(1.0, 0.8, 0.45)
const SPARK_SIZE := 0.22  # m


## One bullet in the air, or its spark.
class Bullet:
	var from: Vector3
	var to: Vector3
	var time := 0.0
	var sparks := false
	var line: MeshInstance3D


var _bullets: Array[Bullet] = []
var _line_mesh := BoxMesh.new()
var _spark_mesh := QuadMesh.new()


func _ready() -> void:
	add_to_group(GROUP)
	_line_mesh.size = Vector3(WIDTH, WIDTH, 1.0)
	_line_mesh.material = _light()
	_spark_mesh.size = Vector2.ONE * SPARK_SIZE
	_spark_mesh.material = _spark_light()


## A line and a spark, for the menu to draw them once before the match (see [MenuBackdrop]).
static func sample() -> Node3D:
	var both := Node3D.new()
	for material: StandardMaterial3D in [_light(), _spark_light()]:
		var piece := MeshInstance3D.new()
		piece.mesh = QuadMesh.new()
		piece.material_override = material
		both.add_child(piece)
	return both


## Fires one bullet for each of the [param directions] of a shot, seen leaving the gun at
## [param muzzle]. The lines go from [param origin], the eye of who shot, as the damage does.
func throw(muzzle: Vector3, origin: Vector3, directions: PackedVector3Array) -> void:
	if Network.dedicated:
		return  # nobody sees this screen
	for direction in directions:
		var target := origin + direction * WeaponRules.RANGE
		var query := PhysicsRayQueryParameters3D.create(origin, target, Gun.SHOT_MASK)
		query.collide_with_areas = true
		var hit := get_world_3d().direct_space_state.intersect_ray(query)
		var bullet := Bullet.new()
		bullet.from = muzzle
		bullet.to = target if hit.is_empty() else hit.position + hit.normal * WIDTH
		bullet.sparks = not hit.is_empty() and Zombie.hit_by(hit.collider) == null
		bullet.line = MeshInstance3D.new()
		bullet.line.mesh = _line_mesh
		bullet.line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(bullet.line)
		_bullets.append(bullet)
		_show(bullet)


func _process(delta: float) -> void:
	for bullet: Bullet in _bullets.duplicate():
		bullet.time += delta
		_show(bullet)


## The line on its way, then the spark, and then nothing.
func _show(bullet: Bullet) -> void:
	var distance := bullet.from.distance_to(bullet.to)
	var left := bullet.time - BulletRules.flight_time(distance)
	if left < 0.0:
		var ends := BulletRules.line(bullet.time, distance)
		var length := ends.y - ends.x
		bullet.line.visible = length > 0.01
		if bullet.line.visible:
			var way := bullet.from.direction_to(bullet.to)
			var up := Vector3.UP if absf(way.y) < 0.99 else Vector3.RIGHT
			var middle := bullet.from + way * (ends.x + ends.y) / 2.0
			bullet.line.look_at_from_position(middle, bullet.to + way, up)
			bullet.line.scale = Vector3(1.0, 1.0, length)
	elif bullet.sparks and left < BulletRules.SPARK_TIME:
		if bullet.line.mesh != _spark_mesh:
			bullet.line.mesh = _spark_mesh
			bullet.line.show()
			bullet.line.global_transform = Transform3D(Basis.IDENTITY, bullet.to)
	else:
		bullet.line.queue_free()
		_bullets.erase(bullet)


static func _light() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.albedo_color = COLOR
	return material


static func _spark_light() -> StandardMaterial3D:
	var material := _light()
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.albedo_texture = _round_glow()
	return material


static func _round_glow() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var circle := GradientTexture2D.new()
	circle.gradient = gradient
	circle.width = 32
	circle.height = 32
	circle.fill = GradientTexture2D.FILL_RADIAL
	circle.fill_from = Vector2(0.5, 0.5)
	circle.fill_to = Vector2(1.0, 0.5)
	return circle
