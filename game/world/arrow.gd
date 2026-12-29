class_name Arrow
extends MeshInstance3D
## An arrow of the Crossbow (G50-A): it flies from the gun to where its line ended, stays stuck in
## the wall for a moment and shrinks away. It goes along with what it hit, as a door that opens; in
## the last zombie it can go through, it is not seen any more. Only a picture on this PC.

const MESH := preload("res://assets/weapons/arrow.res")
const SPEED := 90.0  # m/s
const STICK_TIME := 6.0  # s
const SHRINK_TIME := 0.3  # s, the last ones
const DEPTH := 0.12  # m of it inside the wall

var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _anchor: Node3D = null  # what it stuck to, or null when it does not stick
var _place := Transform3D.IDENTITY  # seen from the anchor
var _time := 0.0  # s since the shot


## An arrow from [param from] to [param to], stuck to [param anchor], or null to go away there.
func fly(from: Vector3, to: Vector3, anchor: Node3D) -> void:
	mesh = MESH
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_from = from
	_to = to
	_anchor = anchor
	var way := from.direction_to(to)
	if way.is_zero_approx():
		way = Vector3.FORWARD
	var up := Vector3.UP if absf(way.y) < 0.99 else Vector3.RIGHT
	global_transform = Transform3D(Basis.looking_at(way, up), from)
	if anchor != null:
		var stuck := Transform3D(global_basis, to + way * DEPTH)
		_place = anchor.global_transform.affine_inverse() * stuck


func _process(delta: float) -> void:
	_time += delta
	var flight := _from.distance_to(_to) / SPEED
	if _time < flight:
		global_position = _from.lerp(_to, _time / flight)
		return
	var left := STICK_TIME - (_time - flight)
	if left <= 0.0 or not is_instance_valid(_anchor) or not _anchor.is_inside_tree():
		queue_free()
		return
	global_transform = _anchor.global_transform * _place
	scale = Vector3.ONE * clampf(left / SHRINK_TIME, 0.01, 1.0)
