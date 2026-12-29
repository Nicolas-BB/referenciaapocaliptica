class_name HeldGun
extends Node3D
## What the others see in the hand of a player (PES-36, X21-A): the gun or the knife that her
## Hand node says, and the flash (N70-A), the papers (N79-A, X94-A) or the bullets (G46-A) of each
## shot.
## A reload shows nothing (N71-A). The Deploy sounds and shows its waves from her hand (L27-A),
## and the Deadline, its laser and its beeps (L28-A).
## Each shot also sounds from her body, in 3D, up to [member AudioStreamPlayer3D.max_distance]
## (X140-A, N101-A), from what already comes over the network (L25-A).
## The clips of the characters have loose arms, so the right arm is raised over them, with the
## hand in front of the chest (X81-C): Godot folds the shoulder and the elbow for the hand to
## reach a point (inverse kinematics, TwoBoneIK3D). The gun goes with the bone of the hand and
## always points to where the player faces.

## The point the hand reaches and the side the elbow folds to, in m from the upper chest of a
## body of [constant BODY_HEIGHT], in the frame of the player (x right, y up, -z front).
const HAND := Vector3(0.14, -0.14, -0.32)
const ELBOW := Vector3(0.5, -0.6, 0.1)
const BODY_HEIGHT := 1.8  # m
const PALM := 0.08  # m from the bone of the hand (the wrist) to the palm, along the bone
const CHEST_BONE := "UpperChest"
const HAND_BONE := "RightHand"

var _player: Player
var _skeleton: Skeleton3D
var _size := 1.0  # the height of the body over BODY_HEIGHT
var _chest := -1
var _hand := -1
var _flash_left := 0.0

@onready var _hand_target: Node3D = $HandTarget
@onready var _elbow_target: Node3D = $ElbowTarget
@onready var _models: Node3D = $Models
@onready var _shot_sound: AudioStreamPlayer3D = $ShotSound
@onready var _voice: AudioStreamPlayer3D = $Voice
@onready var _waves: ScreamWaves = $Models/Deploy/Waves
@onready var _beam: LaserBeam = $Models/Deadline/Beam
@onready var _beep: AudioStreamPlayer3D = $Beep
@onready var _heal_gun: Node3D = $Models/HealGun
@onready var _heal_beam: HealBeam = $Models/HealGun/Beam


func _ready() -> void:
	visible = false
	set_process(false)


## Raises the right arm of [param skeleton], the body of [param player], [param height] m tall,
## and puts what she holds in its hand.
func build(player: Player, skeleton: Skeleton3D, height: float) -> void:
	_player = player
	_skeleton = skeleton
	_size = height / BODY_HEIGHT
	_chest = skeleton.find_bone(CHEST_BONE)
	_hand = skeleton.find_bone(HAND_BONE)
	_place_targets()
	var arm := TwoBoneIK3D.new()
	skeleton.add_child(arm)
	arm.setting_count = 1
	arm.set_root_bone_name(0, "RightUpperArm")
	arm.set_middle_bone_name(0, "RightLowerArm")
	arm.set_end_bone_name(0, HAND_BONE)
	arm.set_target_node(0, arm.get_path_to(_hand_target))
	arm.set_pole_node(0, arm.get_path_to(_elbow_target))
	# The bones only have the raised arm during this signal, after the clip and the arm.
	skeleton.skeleton_updated.connect(_place_gun)
	player.hand.shot_seen.connect(_flash)
	player.hand.lines_seen.connect(_show_lines)
	player.hand.voice_heard.connect(_speak)
	_beep.stream = Scanner.BEEP
	player.gun.scanner.beeped.connect(_beep.play)
	visible = true
	set_process(true)


func _process(delta: float) -> void:
	_flash_left -= delta
	_place_targets()
	_waves.rotation.x = _player.flashlight.pitch  # the scream goes where she looks (N174-A)
	var healing := _player.healer.is_healing()
	var away := healing or _player.is_carrying()
	# In the order of the enum, and then the knife and the healing device.
	for index in _models.get_child_count():
		var model := _models.get_child(index)
		if model == _heal_gun:
			model.visible = healing
			continue
		model.visible = index == WeaponRules.base(_player.hand.held) and not away
		if model.visible:
			var upgraded := WeaponRules.is_upgraded(_player.hand.held)
			UpgradeGlow.show_on(model, upgraded, _player.rally.is_boosted())
		var flash := model.get_node_or_null("Flash") as Node3D
		if flash != null:
			flash.visible = _flash_left > 0.0 and Options.flashing  # X287-A
	_show_laser()
	_show_heal_beam()


## The healing beam from the device in her hand to the colleague she heals (X291-A).
func _show_heal_beam() -> void:
	var healed := _player.healer.colleague()
	if healed == null:
		_heal_beam.turn_off()
	else:
		_heal_beam.reach(Healer.chest_of(healed), -_player.global_basis.z)


## The laser of the Deadline from the gun in her hand, to the zombie or where she looks (L28-A).
func _show_laser() -> void:
	var scanner := _player.gun.scanner
	if not scanner.on:
		_beam.turn_off()
		return
	var way := _player.global_basis * Basis(Vector3.RIGHT, _player.flashlight.pitch)
	_beam.point_at(scanner.end(_beam.global_position, -way.z))


## The targets follow the chest of the clip, so the arm goes along when the body crouches,
## jumps or lies down.
func _place_targets() -> void:
	var chest := _bone_position(_chest)
	_hand_target.position = chest + HAND * _size
	_elbow_target.position = chest + ELBOW * _size


func _place_gun() -> void:
	if not is_inside_tree() or not _skeleton.is_inside_tree():
		return  # the skeleton still updates once while the player leaves the match
	var hand := _skeleton.global_transform * _skeleton.get_bone_global_pose(_hand)
	var along := hand.basis.y.normalized()  # a bone points along its Y
	_models.position = to_local(hand.origin + along * PALM * _size)


## Where a bone is, in the frame of the player.
func _bone_position(bone: int) -> Vector3:
	return to_local(_skeleton.global_transform * _skeleton.get_bone_global_pose(bone).origin)


## The voice of the Deploy, as [enum DeployRules.Voice]: the word of the charge, the scream with
## its waves, or neither at once when it was cut (L27-A, N177-A).
func _speak(voice: int) -> void:
	_voice.stop()
	_waves.stop()
	if voice == DeployRules.Voice.NONE:
		return
	Megaphone.play_voice(_voice, voice)
	if voice == DeployRules.Voice.SCREAM:
		_waves.start(DeployRules.SCREAM_TIME)


## The pistol only shows a flash.
func _flash() -> void:
	_flash_left = Gun.FLASH_TIME
	GunFeel.play_shot(_shot_sound, WeaponRules.Weapon.PISTOL)


## What leaves the gun in the hand, with its flash: the papers of the Daily and the Sprint, the
## bullets of the real guns, an arrow or a grenade (X94-A, X95-A, G46-A, G50-A).
func _show_lines(weapon: int, origin: Vector3, directions: PackedVector3Array) -> void:
	GunFeel.play_shot(_shot_sound, weapon)
	if GunFeel.flashes(weapon):
		_flash_left = Gun.FLASH_TIME
	var mouth := _models.get_child(weapon).get_node("Flash") as Node3D
	GunFeel.show_shot(_player.gun, weapon, mouth.global_position, origin, directions)
