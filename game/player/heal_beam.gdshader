shader_type spatial;
// The healing beam (X291-A): a pale core with a green glow, and soft waves that go along it
// towards who is healed. UV.x goes across the ribbon, and UV.y along it, in metres.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 glow_color : source_color = vec3(0.25, 0.95, 0.45);
uniform vec3 core_color : source_color = vec3(0.8, 1.0, 0.85);

void fragment() {
	float across = min(abs(UV.x - 0.5) * 2.0, 1.0);
	float core = smoothstep(0.3, 0.05, across);
	float glow = (1.0 - across) * (1.0 - across);
	float wave = 0.65 + 0.35 * sin(UV.y * 7.0 - TIME * 9.0);
	ALBEDO = mix(glow_color, core_color, core);
	// Close to the camera it fades, or it would dazzle who is healed. The device is at 0.6 m.
	float near = mix(0.25, 1.0, smoothstep(0.6, 3.0, length(VERTEX)));
	ALPHA = clamp(core * 0.8 + glow * 0.6 * wave, 0.0, 1.0) * near;
}
