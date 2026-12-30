class_name FabianoBlocks
extends Node3D
## How Fabiano looks in the fight while he has no model: a man of 2.5 m made of grey blocks (D79-A),
## whose pose tells what he is about to do. It faces +Z, with the feet at the origin.

const GREY := Color(0.46, 0.47, 0.5)
const DARK := Color(0.2, 0.21, 0.24)
const EYES := Color(0.5, 0.8, 1.0)
const HIPS := 1.05  # m
const SHOULDERS := 1.95
const EASE := 10.0  # per second: how fast one pose turns into the next
const STEP := 2.2  # radians of the walk for each m
const SWING := 0.6  # radians of the legs
const SLAP_TIME := 0.35  # s

var state := FabianoRules.State.OFF:
	set(value):
		state = value
		_time = 0.0

var _time := 0.0  # s in this state
var _steps := 0.0
var _slap_left := 0.0
var _last := Vector3.INF
var _hips := Node3D.new()  # all but the legs
var _head := Node3D.new()
var _arms: Array[Node3D] = []
var _legs: Array[Node3D] = []


func _ready() -> void:
	var grey := _paint(GREY)
	var dark := _paint(DARK)
	_hips.position.y = HIPS
	add_child(_hips)
	_add_block(_hips, Vector3(0.8, 0.95, 0.42), Vector3(0, 0.47, 0), grey)
	_head.position.y = 0.98
	_hips.add_child(_head)
	_add_block(_head, Vector3(0.4, 0.44, 0.42), Vector3(0, 0.24, 0), grey)
	var eyes := _paint(EYES)
	eyes.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_block(_head, Vector3(0.28, 0.05, 0.02), Vector3(0, 0.29, 0.21), eyes)
	for side: float in [1.0, -1.0]:
		var arm := Node3D.new()
		arm.position = Vector3(side * 0.52, SHOULDERS - HIPS, 0)
		_hips.add_child(arm)
		_add_block(arm, Vector3(0.24, 1.05, 0.26), Vector3(0, -0.5, 0), dark)
		_arms.append(arm)
		var leg := Node3D.new()
		leg.position = Vector3(side * 0.21, HIPS, 0)
		add_child(leg)
		_add_block(leg, Vector3(0.3, HIPS, 0.32), Vector3(0, -HIPS / 2.0, 0), dark)
		_legs.append(leg)


func slap() -> void:
	_slap_left = SLAP_TIME


## [param at]: where he is on the map now, for the steps to follow how much he moved.
func work(delta: float, at: Vector3) -> void:
	_time += delta
	_slap_left = maxf(0.0, _slap_left - delta)
	var moved := at.distance_to(_last) if _last != Vector3.INF else 0.0
	_last = at
	_steps += minf(moved, 1.0) * STEP
	var share := 1.0 - exp(-EASE * delta)
	var pose := _pose()
	_turn(_hips, Vector3(pose.lean, 0, pose.sway), share)
	_turn(_head, Vector3(pose.head, 0, 0), share)
	for index in 2:
		var side := 1.0 if index == 0 else -1.0
		_turn(_arms[index], Vector3(pose.arm[index], 0, side * pose.open), share)
		var step := sin(_steps + index * PI) * SWING * minf(1.0, moved * 60.0)
		_turn(_legs[index], Vector3(step, 0, 0), share)
	var fallen := -PI / 2.0 if state == FabianoRules.State.DEAD else 0.0
	rotation.x = lerp_angle(rotation.x, fallen, 1.0 - exp(-5.0 * delta))
	position.y = lerpf(position.y, 0.22 if fallen != 0.0 else 0.0, share)


## lean and head: forward, in radians. arm: each one, forward and up. open: both to the sides.
func _pose() -> Dictionary:
	var swing := sin(_steps) * 0.5
	var pose := {"lean": 0.08, "sway": 0.0, "head": 0.1, "arm": [swing, -swing], "open": 0.08}
	match state:
		FabianoRules.State.RISE:
			var shake := sin(_time * 40.0) * 0.05
			pose.merge({"lean": -0.15, "sway": shake, "head": -0.3, "arm": [0, 0]}, true)
			pose.open = 1.2 + shake
		FabianoRules.State.READY:
			pose.merge({"lean": 0.7, "head": -0.5, "arm": [0.9, 0.9], "open": 0.3}, true)
		FabianoRules.State.CHARGE:
			pose.merge({"lean": 0.6, "head": -0.4, "arm": [-1.1, -1.1], "open": 0.2}, true)
		FabianoRules.State.DIZZY:
			var sway := sin(_time * 4.0) * 0.25
			pose.merge({"lean": 0.2, "sway": sway, "head": 0.5, "arm": [0, 0]}, true)
		FabianoRules.State.THROW:
			var up := -2.8 if fmod(_time, FabianoRules.THROW_GAP) > 0.15 else -1.0
			pose.merge({"lean": 0.0, "head": 0.0, "arm": [up, up], "open": 0.1}, true)
		FabianoRules.State.SHOCK:
			pose.merge({"lean": 1.2, "head": -0.6, "arm": [-1.0, -1.0], "open": 0.3}, true)
	if _slap_left > 0.0:
		pose.arm[0] = -1.7
		pose.sway = -0.2
	return pose


func _turn(part: Node3D, wanted: Vector3, share: float) -> void:
	part.rotation = part.rotation.lerp(wanted, share)


func _add_block(to: Node3D, size: Vector3, at: Vector3, material: Material) -> void:
	var box := BoxMesh.new()
	box.size = size
	box.material = material
	var block := MeshInstance3D.new()
	block.mesh = box
	block.position = at
	to.add_child(block)


func _paint(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.85
	return material
