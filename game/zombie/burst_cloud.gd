class_name BurstCloud
extends Node3D
## The green cloud of the zombie that bursts (X194-A): smoke that spreads up to the reach of
## the blast and blobs of slime that fall. The light of the place lights it: it is no flash.

const TIME := 1.0  # s until all of it is gone
const SMOKE_COLOR := Color(0.36, 0.55, 0.16, 0.55)
const SMOKE_HOLD := 0.35  # the share of TIME before it starts to fade
const SLIME_COLOR := Color(0.4, 0.7, 0.12)
const PUFFS := 24  # few, for the weak PCs: each one covers much of the screen from close by
const BLOBS := 24


func _ready() -> void:
	add_child(_smoke())
	add_child(_slime())


func _smoke() -> CPUParticles3D:
	var smoke := _particles(PUFFS)
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 2.2
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = _soft_circle()
	quad.material = material
	smoke.mesh = quad
	smoke.direction = Vector3.RIGHT
	smoke.spread = 180.0
	smoke.flatness = 0.8  # wider than tall
	smoke.gravity = Vector3.ZERO
	# It slows down to a stop just inside the reach: the size of the puffs covers the rest.
	smoke.initial_velocity_min = 3.0
	smoke.initial_velocity_max = 10.0
	smoke.damping_min = 20.0
	smoke.damping_max = 20.0
	smoke.scale_amount_min = 0.8
	smoke.scale_amount_max = 1.3
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.4))
	grow.add_point(Vector2(1.0, 1.0))
	smoke.scale_amount_curve = grow
	var fade := Gradient.new()
	fade.set_color(0, SMOKE_COLOR)
	fade.set_color(1, Color(SMOKE_COLOR, 0.0))
	fade.add_point(SMOKE_HOLD, SMOKE_COLOR)
	smoke.color_ramp = fade
	return smoke


func _slime() -> CPUParticles3D:
	var slime := _particles(BLOBS)
	var blob := SphereMesh.new()
	blob.radius = 0.06
	blob.height = 0.12
	blob.radial_segments = 6
	blob.rings = 3
	var material := StandardMaterial3D.new()
	material.albedo_color = SLIME_COLOR
	material.roughness = 0.3
	blob.material = material
	slime.mesh = blob
	slime.direction = Vector3.UP
	slime.spread = 80.0
	slime.gravity = Vector3.DOWN * Movement.GRAVITY
	slime.initial_velocity_min = 2.0
	slime.initial_velocity_max = 5.0
	slime.scale_amount_min = 0.5
	slime.scale_amount_max = 1.5
	return slime


func _particles(amount: int) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.amount = amount
	particles.lifetime = TIME
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 0.3
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	particles.emitting = true
	return particles


func _soft_circle() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var circle := GradientTexture2D.new()
	circle.gradient = gradient
	circle.fill = GradientTexture2D.FILL_RADIAL
	circle.fill_from = Vector2(0.5, 0.5)
	circle.fill_to = Vector2(1.0, 0.5)
	return circle
