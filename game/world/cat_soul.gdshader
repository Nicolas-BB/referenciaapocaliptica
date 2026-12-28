shader_type spatial;
// The body of the cat that guides the group (X268-A): bluish and see-through, brighter on its edges
// like a ghost. It glows by itself, with no lamp: the pieces of the map already have many. The fog
// does not hide it, or it would guide nobody, but from far away it goes out.
render_mode unshaded, blend_mix, depth_draw_always, shadows_disabled, fog_disabled;

uniform sampler2D skin : source_color, hint_default_white, filter_linear_mipmap;
uniform vec3 color : source_color = vec3(0.35, 0.65, 1.0);
uniform vec3 edge_color : source_color = vec3(0.7, 0.9, 1.0);
uniform float strength = 1.0; // From 0, gone, to 1

const float BODY = 0.6; // How solid it is in the middle: with less, a bright floor hides it
const float EDGE = 0.9; // And on the edges
const float FAR_FROM = 20.0; // m from the camera where it starts to go out
const float FAR_TO = 32.0;

void fragment() {
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float gray = dot(texture(skin, UV).rgb, vec3(0.3, 0.59, 0.11));
	float breath = 0.92 + 0.08 * sin(TIME * 2.0);
	ALBEDO = mix(color * mix(0.45, 1.15, gray), edge_color, edge);
	ALPHA = mix(BODY, EDGE, edge) * breath * strength;
	ALPHA *= 1.0 - smoothstep(FAR_FROM, FAR_TO, length(VERTEX));
}
