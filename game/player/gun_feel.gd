class_name GunFeel
extends RefCounted
## What each gun sounds like and how hard it kicks: only for the ears and the eyes, on the PC that
## shoots ([Gun]) and on the others ([HeldGun]). By [enum WeaponRules.Weapon]; the two lasers have
## their own sounds.

const SHOTS: Dictionary[int, AudioStream] = {
	WeaponRules.Weapon.PISTOL: preload("res://assets/sounds/stapler_shot.ogg"),
	WeaponRules.Weapon.DAILY: preload("res://assets/sounds/daily_shot.ogg"),
	WeaponRules.Weapon.SPRINT: preload("res://assets/sounds/sprint_shot.ogg"),
	WeaponRules.Weapon.REVOLVER: preload("res://assets/sounds/revolver_shot.ogg"),
	WeaponRules.Weapon.SMG: preload("res://assets/sounds/smg_shot.ogg"),
	WeaponRules.Weapon.RIFLE: preload("res://assets/sounds/rifle_shot.ogg"),
	WeaponRules.Weapon.DOUBLE_BARREL: preload("res://assets/sounds/double_shot.ogg"),
}
## How loud, in dB, when it is not 0: the automatic guns overlap, so a little lower.
const SHOT_VOLUMES: Dictionary[int, float] = {
	WeaponRules.Weapon.SPRINT: -4.0,
	WeaponRules.Weapon.REVOLVER: -2.0,
	WeaponRules.Weapon.SMG: -6.0,
	WeaponRules.Weapon.RIFLE: -4.0,
	WeaponRules.Weapon.DOUBLE_BARREL: -1.0,
}
const RELOAD := preload("res://assets/sounds/reload.ogg")  # of the guns not below
const RELOADS: Dictionary[int, AudioStream] = {
	WeaponRules.Weapon.REVOLVER: preload("res://assets/sounds/revolver_reload.ogg"),
	WeaponRules.Weapon.SMG: preload("res://assets/sounds/smg_reload.ogg"),
	WeaponRules.Weapon.RIFLE: preload("res://assets/sounds/rifle_reload.ogg"),
	WeaponRules.Weapon.DOUBLE_BARREL: preload("res://assets/sounds/double_reload.ogg"),
}
const KICK_DEG := 12.0  # the 3D gun goes up this much on a shot (X10-A)
const KICKS_DEG: Dictionary[int, float] = {
	WeaponRules.Weapon.REVOLVER: 20.0,
	WeaponRules.Weapon.SMG: 5.0,
	WeaponRules.Weapon.RIFLE: 7.0,
	WeaponRules.Weapon.DOUBLE_BARREL: 26.0,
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


static func reload_sound(weapon: int) -> AudioStream:
	return RELOADS.get(WeaponRules.base(weapon), RELOAD)


static func kick(weapon: int) -> float:
	return KICKS_DEG.get(WeaponRules.base(weapon), KICK_DEG)
