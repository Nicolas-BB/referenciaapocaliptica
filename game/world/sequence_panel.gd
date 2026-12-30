class_name SequencePanel
extends Node3D
## One panel of the [LightSequence]: a button with a color and a symbol, for who does not tell the
## colors apart (N278-A), the same symbol on a sign above it, and a strip of light along the row of
## cabinets behind. The origin is on the floor, against the end of the row, and it faces +Z.
## It only shows: the puzzle says when it lights up.

## Of each of [constant SequenceRules.SYMBOLS], in that order.
const COLORS: Array[Color] = [
	Color(1.0, 0.78, 0.1),
	Color(0.15, 0.5, 1.0),
	Color(1.0, 0.18, 0.12),
	Color(0.95, 0.35, 1.0),
]
const WRONG_COLOR := Color(1.0, 0.05, 0.05)
const OFF_GLOW := 0.25
const ON_GLOW := 2.6
const BUTTON_SIZE := 0.2  # m
const SIGN_SIZE := 0.42  # m
const THICKNESS := 0.03  # m

## The place in [constant SequenceRules.SYMBOLS].
@export_range(0, 3) var symbol := 0
## m of the row of cabinets behind it.
@export var row_length := 10.0

var _symbol_light := StandardMaterial3D.new()
var _strip_light := StandardMaterial3D.new()
var _left := 0.0  # s of the light of a press

@onready var _strip: MeshInstance3D = $Strip
@onready var _tone: AudioStreamPlayer3D = $Tone


func _ready() -> void:
	_symbol_light.emission_enabled = true
	_strip_light.emission_enabled = true
	$Button.add_child(_make_symbol(BUTTON_SIZE))
	$Sign.add_child(_make_symbol(SIGN_SIZE))
	var bar := BoxMesh.new()
	bar.size = Vector3(0.94, 0.07, row_length)
	_strip.mesh = bar
	_strip.position.z = -row_length / 2.0
	_strip.material_override = _strip_light
	_tone.unit_size = WorldSoundRules.UNIT_SIZE
	_tone.max_distance = WorldSoundRules.RANGE
	light(false)


func _process(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			light(false)


## On, with its color, or off.
func light(on: bool) -> void:
	_left = 0.0
	_paint(COLORS[symbol], on)


## On for [param time] s: a press, or a mistake, in red.
func blink(time: float, wrong := false) -> void:
	_paint(WRONG_COLOR if wrong else COLORS[symbol], true)
	_left = time


func play(pitch: float) -> void:
	_tone.pitch_scale = pitch
	_tone.play()


func _paint(color: Color, on: bool) -> void:
	_symbol_light.albedo_color = color
	_symbol_light.emission = color
	_symbol_light.emission_energy_multiplier = ON_GLOW if on else OFF_GLOW
	_strip_light.albedo_color = color if on else Color(0.08, 0.09, 0.1)
	_strip_light.emission = color
	_strip_light.emission_energy_multiplier = ON_GLOW if on else 0.0


## The shape of the symbol, [param size] m wide, flat and facing +Z.
func _make_symbol(size: float) -> Node3D:
	var shape := Node3D.new()
	match symbol:
		0, 1:
			var disc := CylinderMesh.new()
			disc.top_radius = size / 2.0 * (1.15 if symbol == 0 else 1.0)
			disc.bottom_radius = disc.top_radius
			disc.height = THICKNESS
			disc.radial_segments = 3 if symbol == 0 else 28
			disc.rings = 1
			_add_part(shape, disc).rotation = Vector3(PI / 2.0, 0.0, 0.0)
		2:
			var square := BoxMesh.new()
			square.size = Vector3(size, size, THICKNESS) * Vector3(0.88, 0.88, 1.0)
			_add_part(shape, square)
		_:
			for turn in 2:
				var bar := BoxMesh.new()
				bar.size = Vector3(size, size * 0.3, THICKNESS)
				_add_part(shape, bar).rotation.z = turn * PI / 2.0
	return shape


func _add_part(shape: Node3D, mesh: Mesh) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = _symbol_light
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shape.add_child(part)
	return part
