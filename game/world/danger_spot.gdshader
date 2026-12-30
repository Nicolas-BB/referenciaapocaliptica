shader_type spatial;
// The circle on the ground that warns of a blow of Fabiano (N362-A, N363-A): a bright edge, and a
// weaker disc that grows from the middle until it gets there. It only grows: it never flashes.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 color : source_color = vec3(0.35, 0.65, 1.0);
uniform float fill = 0.0; // 0 at the start, 1 when it hits
uniform float power = 1.0; // 0 when it is gone

void fragment() {
	float away = length(UV - vec2(0.5)) * 2.0;
	float edge = smoothstep(0.88, 0.95, away) * smoothstep(1.0, 0.97, away);
	float disc = step(away, fill * 0.92) * (0.18 + 0.2 * away);
	ALBEDO = color * (edge * 0.9 + disc) * clamp(power, 0.0, 1.0);
}
