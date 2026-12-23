shader_type spatial;
// The wire of a fence: thin crossed lines, with nothing between them. The UV is in m. From afar,
// where a line is thinner than a pixel, the lines melt into a faint grey instead of flickering.
render_mode cull_disabled, depth_draw_never;

const float SPACE = 0.09;  // m between two wires
const float WIDTH = 0.007;  // m

uniform vec3 color : source_color = vec3(0.42, 0.43, 0.45);

float line(float along) {
	float away = abs(fract(along / SPACE) - 0.5) * SPACE;
	float pixel = fwidth(along);
	float sharp = 1.0 - smoothstep(WIDTH * 0.5, WIDTH * 0.5 + pixel, away);
	return mix(sharp, 2.0 * WIDTH / SPACE, smoothstep(0.3, 1.0, pixel / SPACE));
}

void fragment() {
	ALBEDO = color;
	ROUGHNESS = 0.6;
	ALPHA = max(line(UV.x + UV.y), line(UV.x - UV.y));
}
