shader_type spatial;
// The ghost of Fabiano (X277-A): pale and see-through, brighter on its edges, with legs that fade
// into nothing. It glows by itself, with no lamp, and shows in the fog, where it scares the most.
// Nothing here blinks: it only wavers, slowly.
render_mode unshaded, blend_mix, depth_draw_always, shadows_disabled, fog_disabled;

uniform sampler2D skin : source_color, hint_default_white, filter_linear_mipmap;
uniform vec3 color : source_color = vec3(0.62, 0.74, 0.72);
uniform vec3 edge_color : source_color = vec3(0.8, 0.96, 0.92);
uniform float strength = 1.0; // From 0, gone, to 1

const float BODY = 0.42; // How solid it is in the middle
const float EDGE = 0.85; // And on the edges
const float LEGS_FROM = 0.75; // m of the model where the legs start to go
const float LEGS_TO = 0.12;
const float FAR_FROM = 34.0; // m from the camera where it starts to go out
const float FAR_TO = 48.0;

varying float height;

void vertex() {
	height = VERTEX.y;
	// Low, it waves like smoke; while it comes and goes, all of it does.
	float loose = (1.0 - smoothstep(LEGS_TO, LEGS_FROM, height)) * 0.05 + (1.0 - strength) * 0.12;
	VERTEX.x += sin(height * 9.0 + TIME * 1.7) * loose;
	VERTEX.z += cos(height * 7.0 + TIME * 1.3) * loose * 0.6;
}

void fragment() {
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float gray = dot(texture(skin, UV).rgb, vec3(0.3, 0.59, 0.11));
	float breath = 0.94 + 0.06 * sin(TIME * 1.1);
	// From far away, the edges are a line too thin to see: all of it is brighter there.
	float far = smoothstep(4.0, 14.0, length(VERTEX));
	ALBEDO = mix(color * mix(mix(0.12, 0.5, far), 1.25, gray), edge_color, edge * 0.8);
	ALBEDO *= 1.0 + far * 0.6;
	ALPHA = mix(mix(BODY, 0.75, max(gray, far)), EDGE, edge) * breath * strength;
	ALPHA *= smoothstep(LEGS_TO, LEGS_FROM, height);
	ALPHA *= 1.0 - smoothstep(FAR_FROM, FAR_TO, length(VERTEX));
}
