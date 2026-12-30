class_name PowerBox
extends ShotTarget
## One of the three boxes that feed the shield of Fabiano (N301-A). The [BossFight] says where it is
## and how much it still takes; here is only how it looks: its lamp goes from blue to red, and a
## broken one tips over, dark, with its door open.

const FULL := Color(0.3, 0.65, 1.0)
const LOW := Color(1.0, 0.25, 0.15)
const DARK := Color(0.08, 0.08, 0.09)
const TIPPED := 0.22  # radians
const BREAK := preload("res://assets/sounds/power_box_break.ogg")

var _material := StandardMaterial3D.new()

@onready var _ring: ElectricRing = $Ring
@onready var _picture: Node3D = $Picture
@onready var _model: PowerBoxModel = $Picture/Model
@onready var _sound: AudioStreamPlayer3D = $Sound


func _ready() -> void:
	super()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	($Picture/Lamp as MeshInstance3D).material_override = _material
	_ring.build(0.8)
	_sound.stream = BREAK
	_sound.unit_size = WorldSoundRules.UNIT_SIZE
	_sound.max_distance = WorldSoundRules.RANGE
	visible = false


## With [param share] of its health, from 0 to 1; [param here] false out of the fight.
func show_health(here: bool, share: float) -> void:
	var works := here and share > 0.0
	if open and here and not works:
		_sound.play()
	visible = here
	if open != works:
		set_solid(works)
	open = works
	_ring.lit = works and not Network.dedicated
	_picture.rotation.z = 0.0 if works else TIPPED
	_model.broken = not works
	_material.albedo_color = LOW.lerp(FULL, share) if works else DARK
