shader_type spatial;
// The golden wave of the war cry (X295-A): the ring on the floor, or the low curtain of light that
// stands on it, strong below and gone at the top.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 color : source_color = vec3(1.0, 0.68, 0.18);
uniform bool on_floor = false;
uniform float power = 1.0; // 1 at the start of the wave, 0 at the end

const float HEIGHT = 0.9; // m, the same as in rally_wave.gd

varying float rise;

void vertex() {
	rise = clamp(VERTEX.y / HEIGHT + 0.5, 0.0, 1.0);
}

void fragment() {
	float light = pow(1.0 - rise, 2.0) * 0.55;
	if (on_floor) {
		float away = length(UV - vec2(0.5)) * 2.0;
		light = smoothstep(0.55, 0.98, away) * step(away, 1.0) * 0.8;
	}
	ALBEDO = color * light * smoothstep(0.0, 0.6, power);
}
