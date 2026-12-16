shader_type spatial;
// The grey bricks of the office (X123-A), drawn by code. The joints look sunken when the light
// comes from the side (X124-A): only the light changes, the wall stays flat.

#include "surface.gdshaderinc"

const vec2 PITCH = vec2(0.25, 0.08); // m: a brick of 24 x 7 cm and its joint
const float JOINT = 0.01;
const float BEVEL = 0.007; // m: the rounded edge of each brick

uniform vec3 brick_color : source_color = vec3(0.45, 0.45, 0.44);
uniform vec3 joint_color : source_color = vec3(0.8, 0.8, 0.78);
uniform sampler2D stains : repeat_enable, filter_linear_mipmap;

void fragment() {
	vec2 wall = on_surface();
	float blur = max(fwidth(wall.x), fwidth(wall.y));
	float stain = texture(stains, wall * 0.9).r;

	wall.x += mod(floor(wall.y / PITCH.y), 2.0) * 0.5 * PITCH.x; // Every other row is shifted
	vec2 cell = wall / PITCH;
	vec2 from_center = fract(cell) - 0.5;
	vec2 from_edge = (0.5 - abs(from_center)) * PITCH - JOINT * 0.5;
	float share = (1.0 - JOINT / PITCH.x) * (1.0 - JOINT / PITCH.y);
	float brick = piece(min(from_edge.x, from_edge.y), blur, JOINT, share);

	float tone = mix(0.82, 1.12, random(floor(cell))) * mix(0.85, 1.15, stain);
	ALBEDO = mix(joint_color, brick_color * tone, brick);
	ROUGHNESS = 0.85;

	vec2 tilt = sign(from_center) * (1.0 - smoothstep(0.0, BEVEL, abs(from_edge)));
	tilt *= 1.0 - smoothstep(BEVEL * 0.5, BEVEL * 2.0, blur); // No relief where it is too small
	vec3 normal = normalize(world_normal + along() * tilt.x + upward() * tilt.y);
	NORMAL = normalize((VIEW_MATRIX * vec4(normal, 0.0)).xyz);
}
