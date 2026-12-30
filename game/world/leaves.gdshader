shader_type spatial;
// The leaves of the trees and the weeds by the road (W114-A), with no texture: the color of each
// vertex, and its alpha tells how much the wind moves it. Both faces of a leaf get light.
render_mode cull_disabled, specular_disabled, world_vertex_coords;

const float SWAY = 0.09; // m

varying vec3 side;

void vertex() {
	float phase = VERTEX.x * 0.35 + VERTEX.z * 0.27;
	vec2 slow = vec2(sin(TIME * 1.1 + phase), cos(TIME * 0.9 + phase * 1.3));
	vec2 quick = vec2(sin(TIME * 4.3 + VERTEX.y * 5.0 + phase * 6.0), cos(TIME * 3.7 + VERTEX.x * 5.0));
	VERTEX.xz += (slow + quick * 0.3) * SWAY * COLOR.a;
	side = (VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	ALBEDO = pow(COLOR.rgb, vec3(2.2));
	EMISSION = ALBEDO * vec3(0.07, 0.09, 0.1); // Seen from below at night, the crowns would be black
	ROUGHNESS = 1.0;
	NORMAL = normalize(side);
}

// The light goes through the leaves: the far side of a tree is never black.
void light() {
	float facing = 0.25 + 0.75 * clamp(dot(NORMAL, LIGHT) * 0.6 + 0.4, 0.0, 1.0);
	DIFFUSE_LIGHT += facing * ATTENUATION * LIGHT_COLOR / PI;
}
