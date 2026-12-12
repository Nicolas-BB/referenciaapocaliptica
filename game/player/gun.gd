class_name Gun
extends Node3D
## The gun of a player, held by the camera (F8-A, F14-A); for now, only the pistol.
## On the PC that owns the player: the buttons, the ammo, the reload, the 3D pistol of boxes
## and the 2D crosshair, hit mark and ammo count (X10-A). Hits show right away from a local
## check, and the server, told "I shot from here, this way", decides the damage and the
## money (L10-A, L12-A, G10-A).
## The shot only sees the map and the zombies, so it goes through the other players (N8-A).

const SHOT_MASK := 1 | 4  # physics layers 1 (world) and 3 (zombies)
const HIP_POSITION := Vector3(0.22, -0.2, -0.45)  # bottom right of the screen
const AIM_POSITION := Vector3(0.0, -0.12, -0.35)  # bottom center
const RECOIL_TIME := 0.1  # s to kick up and come back (X10-A)
const RECOIL_DEG := 12.0
const FLASH_TIME := 0.05  # s
const HIT_MARK_TIME := 0.2  # s (X10-A)
const RELOAD_DROP := 0.35  # m the pistol goes down while reloading
const BODY_MARK_COLOR := Color(1, 1, 1)
const HEAD_MARK_COLOR := Color(0.95, 0.15, 0.15)

## True while the own player holds the aim button: the player zooms, turns slower and does
## not run (G8-A).
var aiming := false

var _ammo := WeaponRules.MAGAZINE
var _reload_left := 0.0  # s; more than 0 while reloading
var _time_since_shot := WeaponRules.SHOT_INTERVAL
var _aim_amount := 0.0  # 0 at the hip, 1 aiming
var _recoil := 0.0  # 1 right after a shot, back to 0 in RECOIL_TIME
var _flash_left := 0.0
var _mark_left := 0.0
var _rng := RandomNumberGenerator.new()

@onready var _camera: Camera3D = get_parent()
@onready var _player: Player = _camera.get_parent()
@onready var _model: Node3D = $Model
@onready var _flash: Node3D = $Model/Flash
@onready var _hud: CanvasLayer = $Hud
@onready var _hit_mark: Label = $Hud/HitMark
@onready var _ammo_label: Label = $Hud/Ammo


func _ready() -> void:
	var is_mine := is_multiplayer_authority()
	_model.visible = is_mine  # the others see no pistol in M2 (X8-A)
	_hud.visible = is_mine
	_flash.visible = false
	_hit_mark.visible = false
	set_physics_process(is_mine)
	_show_ammo()


## On the PC of the owner, at the start of a new match: a full magazine (N17-A).
func refill() -> void:
	_ammo = WeaponRules.MAGAZINE
	_reload_left = 0.0
	_show_ammo()


func _physics_process(delta: float) -> void:
	# A spectator has no pistol, and the click picks the colleague to follow (N15-A).
	var watching := _player.health.state == DownRules.State.SPECTATOR
	_model.visible = not watching
	_hud.visible = not watching
	var playing := Player.controls_enabled and not watching
	aiming = playing and Input.is_action_pressed("aim")
	_time_since_shot += delta
	if _reload_left > 0.0:
		_reload_left -= delta
		if _reload_left <= 0.0:
			_ammo = WeaponRules.MAGAZINE
			_show_ammo()
	var reloading := _reload_left > 0.0
	if playing and Input.is_action_just_pressed("reload"):
		if WeaponRules.can_reload(_ammo, reloading):
			_start_reload()
	elif playing and Input.is_action_just_pressed("shoot"):
		if WeaponRules.can_shoot(_ammo, reloading, _time_since_shot):
			_shoot()
		elif WeaponRules.reloads_on_click(_ammo, reloading):
			_start_reload()
	_update_view(delta)


func _start_reload() -> void:
	_reload_left = WeaponRules.RELOAD_TIME
	_show_ammo()


## Fires one shot from the middle of the screen, inside the cone of the spread (G7-A).
func _shoot() -> void:
	_ammo -= 1
	_time_since_shot = 0.0
	_recoil = 1.0
	_flash_left = FLASH_TIME
	_show_ammo()
	var origin := _camera.global_position
	var forward := -_camera.global_basis.z
	var spread := WeaponRules.spread_degrees(aiming)
	var direction := WeaponRules.spread_direction(forward, spread, _rng.randf(), _rng.randf())
	var hit := _cast(origin, direction)
	if hit.collider is Zombie:
		_show_hit_mark(_is_head(hit))
	if multiplayer.is_server():
		_apply_shot(origin, direction)
	else:
		_report_shot.rpc_id(1, origin, direction)


## Sent by the PC of the player to the server: "I shot from here, this way" (L10-A).
## The server only checks that it came from the owner of this player (L12-A).
@rpc("any_peer", "call_remote", "reliable")
func _report_shot(origin: Vector3, direction: Vector3) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() != get_multiplayer_authority():
		return
	if not (origin.is_finite() and direction.is_finite()) or direction.is_zero_approx():
		return
	_apply_shot(origin, direction.normalized())


## Server only: traces the shot on its own zombies, applies the damage (G3-B, G4-A) and pays
## this player: the hit, or the kill in its place (G10-A, N23-A). Down, she earns the same
## (N24-A).
func _apply_shot(origin: Vector3, direction: Vector3) -> void:
	var hit := _cast(origin, direction)
	if not (hit.collider is Zombie):
		return
	var zombie := hit.collider as Zombie
	if not zombie.is_alive():
		return  # already dead, waiting to be removed: no money
	var headshot := _is_head(hit)
	var killed := zombie.take_damage(WeaponRules.damage(headshot))
	_player.wallet.earn(MoneyRules.reward(killed, headshot))


## The first wall or zombie on the line of the shot, or an empty answer.
func _cast(origin: Vector3, direction: Vector3) -> Dictionary:
	var target := origin + direction * WeaponRules.RANGE
	var query := PhysicsRayQueryParameters3D.create(origin, target, SHOT_MASK)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		hit.collider = null
	return hit


func _is_head(hit: Dictionary) -> bool:
	var zombie := hit.collider as Node3D
	return WeaponRules.is_headshot(hit.position.y - zombie.global_position.y)


func _show_hit_mark(headshot: bool) -> void:
	_mark_left = HIT_MARK_TIME
	_hit_mark.modulate = HEAD_MARK_COLOR if headshot else BODY_MARK_COLOR


func _show_ammo() -> void:
	_ammo_label.text = "Recarregando" if _reload_left > 0.0 else str(_ammo)


## The 3D pistol slides to the center while aiming, kicks up on a shot and goes down and
## back while reloading; the flash and the hit mark show for a moment (X10-A).
func _update_view(delta: float) -> void:
	_aim_amount = move_toward(_aim_amount, 1.0 if aiming else 0.0, delta / WeaponRules.AIM_TIME)
	_recoil = move_toward(_recoil, 0.0, delta / RECOIL_TIME)
	_flash_left -= delta
	_mark_left -= delta
	var drop := 0.0
	if _reload_left > 0.0:
		drop = RELOAD_DROP * sin(PI * (1.0 - _reload_left / WeaponRules.RELOAD_TIME))
	_model.position = HIP_POSITION.lerp(AIM_POSITION, _aim_amount) + Vector3.DOWN * drop
	_model.rotation.x = deg_to_rad(RECOIL_DEG) * _recoil
	_flash.visible = _flash_left > 0.0
	_hit_mark.visible = _mark_left > 0.0
