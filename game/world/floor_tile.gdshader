shader_type spatial;
// The large light tiles of the floor of the office (X125-A), drawn by code: soft stains of cement
// and a thin line between the tiles.

#include "surface.gdshaderinc"

const float PITCH = 0.9; // m
const float JOINT = 0.004;

uniform vec3 tile_color : source_color = vec3(0.62, 0.62, 0.6);
uniform vec3 joint_color : source_color = vec3(0.3, 0.3, 0.29);
uniform sampler2D stains : repeat_enable, filter_linear_mipmap;

void fragment() {
	vec2 floor_place = on_surface();
	float blur = max(fwidth(floor_place.x), fwidth(floor_place.y));
	float stain = texture(stains, floor_place * 0.35).r * 0.65 + texture(stains, floor_place * 1.3).r * 0.35;

	vec2 cell = floor_place / PITCH;
	vec2 from_edge = (0.5 - abs(fract(cell) - 0.5)) * PITCH - JOINT * 0.5;
	float share = (1.0 - JOINT / PITCH) * (1.0 - JOINT / PITCH);
	float tile = piece(min(from_edge.x, from_edge.y), blur, JOINT, share);

	float tone = mix(0.95, 1.05, random(floor(cell))) * mix(0.88, 1.12, stain);
	ALBEDO = mix(joint_color, tile_color * tone, tile);
	ROUGHNESS = 0.6;
}
