shader_type spatial;
// The sound of the stage of the shopping, seen on the floor (N271-A): soft rings that leave the
// middle and fade away. One each 1.4 s: far under the 3 flashes per second that are safe.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 color : source_color = vec3(1.0, 0.45, 0.75);
uniform float power = 0.0; // 0 is off, 1 is the whole sound

const float PERIOD = 1.4; // s
const float RINGS = 3.0; // seen at the same time

void fragment() {
	float away = length(UV - vec2(0.5)) * 2.0;
	float wave = fract(away * RINGS - TIME / PERIOD);
	float ring = smoothstep(0.55, 0.85, wave) * smoothstep(1.0, 0.92, wave);
	ALBEDO = color;
	ALPHA = ring * smoothstep(1.0, 0.45, away) * power * 0.45;
}
