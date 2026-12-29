class_name Explosion
extends Node3D
## The blast of a grenade of the Launcher (G50-A): a ball of fire that turns into smoke up to the
## reach of the blast, with sparks that fall, and its sound. Only a picture on this PC, which goes
## away by itself. With the option "Luz piscando" off there is no fire, only the smoke and the
## sparks.

const SMOKE_TIME := 1.5  # s
const FIRE_TIME := 0.45  # s
const SPARK_TIME := 0.8  # s
const SMOKES := 14  # few, for the weak PCs: each one covers much of the screen from close by
const FIRES := 12
const SPARKS := 22
const LIFT := 0.6  # m over the blast, or the floor would cut the puffs in half
const SMOKE_COLOR := Color(0.17, 0.16, 0.15, 0.8)
const FIRE_COLOR := Color(1.0, 0.82, 0.45)
const FIRE_MIDDLE_COLOR := Color(1.0, 0.42, 0.08, 0.95)
const FIRE_END_COLOR := Color(0.6, 0.12, 0.02, 0.0)
const HOLD := 0.45  # the share of the time before a puff starts to fade
const SPARK_COLOR := Color(1.0, 0.7, 0.3)
const SOUND := preload("res://assets/sounds/grenade_blast.ogg")
const SOUND_RANGE := 60.0  # m

static var _puff_texture: GradientTexture2D = null


## [param silent] is for the menu, which shows one for a moment.
static func create(silent := false) -> Explosion:
	var explosion := Explosion.new()
	explosion.add_child(explosion._smoke())
	if Options.flashing or silent:
		explosion.add_child(explosion._fire())
	explosion.add_child(explosion._sparks())
	if not silent:
		explosion.add_child(explosion._sound())
	return explosion


func _smoke() -> CPUParticles3D:
	var smoke := _particles(SMOKES, SMOKE_TIME)
	smoke.mesh = _puff(2.6, BaseMaterial3D.SHADING_MODE_PER_VERTEX, 0)
	smoke.initial_velocity_min = 2.0
	smoke.initial_velocity_max = 7.0
	smoke.damping_min = 7.0
	smoke.damping_max = 7.0
	smoke.gravity = Vector3.UP * 0.8
	smoke.scale_amount_curve = _growth(0.4, 1.0)
	smoke.color_ramp = _ramp(SMOKE_COLOR, SMOKE_COLOR, Color(SMOKE_COLOR, 0.0))
	return smoke


func _fire() -> CPUParticles3D:
	var fire := _particles(FIRES, FIRE_TIME)
	fire.mesh = _puff(2.0, BaseMaterial3D.SHADING_MODE_UNSHADED, 1)
	fire.initial_velocity_min = 1.0
	fire.initial_velocity_max = 7.0
	fire.damping_min = 10.0
	fire.damping_max = 10.0
	fire.gravity = Vector3.ZERO
	fire.scale_amount_curve = _growth(0.5, 1.0)
	fire.color_ramp = _ramp(FIRE_COLOR, FIRE_MIDDLE_COLOR, FIRE_END_COLOR)
	return fire


func _sparks() -> CPUParticles3D:
	var sparks := _particles(SPARKS, SPARK_TIME)
	var grain := BoxMesh.new()
	grain.size = Vector3(0.035, 0.16, 0.035)  # along Y, the way it flies
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = SPARK_COLOR
	grain.material = material
	sparks.mesh = grain
	sparks.particle_flag_align_y = true
	sparks.initial_velocity_min = 5.0
	sparks.initial_velocity_max = 12.0
	sparks.gravity = Vector3.DOWN * Movement.GRAVITY
	sparks.scale_amount_curve = _growth(1.0, 0.0)
	return sparks


func _sound() -> AudioStreamPlayer3D:
	var sound := AudioStreamPlayer3D.new()
	sound.stream = SOUND
	sound.bus = &"Effects"
	sound.max_distance = SOUND_RANGE
	sound.unit_size = Zombie.SOUND_UNIT_SIZE
	sound.autoplay = true
	sound.finished.connect(queue_free)  # it is the longest part
	return sound


func _particles(amount: int, time: float) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.position.y = LIFT
	particles.amount = amount
	particles.lifetime = time
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.direction = Vector3.UP
	particles.spread = 100.0
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 0.4
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	particles.emitting = true
	return particles


## A round puff [param size] m wide. The ones with a higher [param priority] show in front.
func _puff(size: float, shading: BaseMaterial3D.ShadingMode, priority: int) -> QuadMesh:
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = shading
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.billboard_keep_scale = true
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = _texture()
	material.render_priority = priority
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * size
	quad.material = material
	return quad


## A round spot, thick in the middle and soft at the edge: one for every blast.
static func _texture() -> GradientTexture2D:
	if _puff_texture == null:
		_puff_texture = Bullets.round_glow()
		_puff_texture.gradient.add_point(0.4, Color(1.0, 1.0, 1.0, 0.85))
	return _puff_texture


func _growth(from: float, to: float) -> Curve:
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, from))
	curve.add_point(Vector2(0.4, lerpf(from, to, 0.8)))
	curve.add_point(Vector2(1.0, to))
	return curve


func _ramp(from: Color, middle: Color, to: Color) -> Gradient:
	var ramp := Gradient.new()
	ramp.set_color(0, from)
	ramp.set_color(1, to)
	ramp.add_point(HOLD, middle)
	return ramp
