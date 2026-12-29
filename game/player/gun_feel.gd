class_name GunFeel
extends RefCounted
## What each gun sounds like, how hard it kicks and what leaves it: only for the ears and the eyes,
## on the PC that shoots ([Gun]) and on the others ([HeldGun]). By [enum WeaponRules.Weapon]; the
## Deploy and the Deadline have their own sounds.

const SHOTS: Dictionary[int, AudioStream] = {
	WeaponRules.Weapon.PISTOL: preload("res://assets/sounds/stapler_shot.ogg"),
	WeaponRules.Weapon.DAILY: preload("res://assets/sounds/daily_shot.ogg"),
	WeaponRules.Weapon.SPRINT: preload("res://assets/sounds/sprint_shot.ogg"),
	WeaponRules.Weapon.REVOLVER: preload("res://assets/sounds/revolver_shot.ogg"),
	WeaponRules.Weapon.SMG: preload("res://assets/sounds/smg_shot.ogg"),
	WeaponRules.Weapon.RIFLE: preload("res://assets/sounds/rifle_shot.ogg"),
	WeaponRules.Weapon.DOUBLE_BARREL: preload("res://assets/sounds/double_shot.ogg"),
	WeaponRules.Weapon.SNIPER: preload("res://assets/sounds/sniper_shot.ogg"),
	WeaponRules.Weapon.HEAVY: preload("res://assets/sounds/heavy_shot.ogg"),
	WeaponRules.Weapon.CROSSBOW: preload("res://assets/sounds/crossbow_shot.ogg"),
	WeaponRules.Weapon.LAUNCHER: preload("res://assets/sounds/launcher_shot.ogg"),
}
## How loud, in dB, when it is not 0: the automatic guns overlap, so a little lower.
const SHOT_VOLUMES: Dictionary[int, float] = {
	WeaponRules.Weapon.SPRINT: -4.0,
	WeaponRules.Weapon.REVOLVER: -2.0,
	WeaponRules.Weapon.SMG: -6.0,
	WeaponRules.Weapon.RIFLE: -4.0,
	WeaponRules.Weapon.DOUBLE_BARREL: -1.0,
	WeaponRules.Weapon.SNIPER: -1.0,
	WeaponRules.Weapon.HEAVY: -4.0,
	WeaponRules.Weapon.LAUNCHER: -2.0,
}
const RELOAD := preload("res://assets/sounds/reload.ogg")  # of the guns not below
const RELOADS: Dictionary[int, AudioStream] = {
	WeaponRules.Weapon.REVOLVER: preload("res://assets/sounds/revolver_reload.ogg"),
	WeaponRules.Weapon.SMG: preload("res://assets/sounds/smg_reload.ogg"),
	WeaponRules.Weapon.RIFLE: preload("res://assets/sounds/rifle_reload.ogg"),
	WeaponRules.Weapon.DOUBLE_BARREL: preload("res://assets/sounds/double_reload.ogg"),
	WeaponRules.Weapon.SNIPER: preload("res://assets/sounds/sniper_reload.ogg"),
	WeaponRules.Weapon.HEAVY: preload("res://assets/sounds/heavy_reload.ogg"),
	WeaponRules.Weapon.CROSSBOW: preload("res://assets/sounds/crossbow_reload.ogg"),
	WeaponRules.Weapon.LAUNCHER: preload("res://assets/sounds/launcher_reload.ogg"),
}
const KICK_DEG := 12.0  # the 3D gun goes up this much on a shot (X10-A)
const KICKS_DEG: Dictionary[int, float] = {
	WeaponRules.Weapon.REVOLVER: 20.0,
	WeaponRules.Weapon.SMG: 5.0,
	WeaponRules.Weapon.RIFLE: 7.0,
	WeaponRules.Weapon.DOUBLE_BARREL: 26.0,
	WeaponRules.Weapon.SNIPER: 18.0,
	WeaponRules.Weapon.HEAVY: 4.0,
	WeaponRules.Weapon.CROSSBOW: 6.0,
	WeaponRules.Weapon.LAUNCHER: 16.0,
}


## Plays a shot of [param weapon] on [param player], an [AudioStreamPlayer] or its 3D version. The
## shots overlap, up to its polyphony; a new stream only on a new gun, since setting it stops what
## plays.
static func play_shot(player: Node, weapon: int) -> void:
	var gun := WeaponRules.base(weapon)
	if player.stream != SHOTS[gun]:
		player.stream = SHOTS[gun]
	player.volume_db = SHOT_VOLUMES.get(gun, 0.0)
	player.play()


## True when a shot of [param weapon] shows fire: not the ones that throw papers or arrows.
static func flashes(weapon: int) -> bool:
	var gun := WeaponRules.base(weapon)
	return not PaperRules.throws(gun) and gun != WeaponRules.Weapon.CROSSBOW


## Shows what leaves [param gun] in a shot of [param weapon], from [param muzzle]: papers (N79-A,
## X94-A), bullets (G46-A), an arrow or a grenade (G50-A). The pistol throws nothing.
static func show_shot(
	gun: Gun, weapon: int, muzzle: Vector3, origin: Vector3, directions: PackedVector3Array
) -> void:
	var tree := gun.get_tree()
	var base := WeaponRules.base(weapon)
	if PaperRules.throws(base):
		var papers := tree.get_first_node_in_group(Papers.GROUP) as Papers
		if papers != null:
			papers.throw(base, muzzle, origin, directions)
	elif GrenadeRules.throws(base):
		var grenades := tree.get_first_node_in_group(Grenades.GROUP) as Grenades
		if grenades != null:
			grenades.throw(gun, muzzle, origin, directions[0])
	var bullets := tree.get_first_node_in_group(Bullets.GROUP) as Bullets
	if bullets == null:
		return
	if BulletRules.fires(base):
		bullets.throw(muzzle, origin, directions)
	elif base == WeaponRules.Weapon.CROSSBOW:
		bullets.throw_arrow(muzzle, origin, directions[0], WeaponRules.targets(base))


static func reload_sound(weapon: int) -> AudioStream:
	return RELOADS.get(WeaponRules.base(weapon), RELOAD)


static func kick(weapon: int) -> float:
	return KICKS_DEG.get(WeaponRules.base(weapon), KICK_DEG)
