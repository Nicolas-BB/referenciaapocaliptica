shader_type spatial;
// Dry leaves and dust in the wind (W86-A). They live in a box around the camera: what leaves by one
// side comes back by the other, so a few of them seem to fill the whole map. The place of each one
// comes only from the time: nothing is worked out by the processor.
render_mode cull_disabled, specular_disabled, shadows_disabled, world_vertex_coords;

const vec3 BOX = vec3(16.0, 3.5, 16.0); // m
const float LEAVES = 0.2; // The share of them that are leaves; the others are dust

uniform float ground = 0.0; // m, on the map
uniform float amount = 1.0; // 0 under a roof, 1 under the open sky
uniform vec3 wind = vec3(2.6, 0.0, 1.1); // m/s

varying vec3 tint;
varying vec3 facing;

void vertex() {
	vec3 seed = INSTANCE_CUSTOM.xyz; // from 0 to 1
	bool leaf = fract(seed.x * 91.7 + seed.z * 37.3) < LEAVES;
	float phase = seed.y * 6.28 + seed.x * 40.0;
	vec3 pace = wind * (leaf ? 1.0 : 0.6);
	vec2 flat_place = fract(seed.xz + (pace.xz * TIME - CAMERA_POSITION_WORLD.xz) / BOX.xz) - 0.5;
	float height = seed.y * seed.y * BOX.y + 0.06;
	height += (sin(TIME * 1.7 + phase) + 1.0) * (leaf ? 0.22 : 0.1);
	vec3 place = vec3(0.0, ground + height, 0.0);
	place.xz = CAMERA_POSITION_WORLD.xz + flat_place * BOX.xz;
	place.x += sin(TIME * 2.3 + phase) * 0.2;

	float size = leaf ? 0.05 + 0.05 * fract(phase) : 0.008 + 0.006 * fract(phase);
	// They grow and shrink at the sides of the box, so none pops up.
	size *= amount * smoothstep(0.5, 0.38, max(abs(flat_place.x), abs(flat_place.y)));
	float spin = TIME * (2.0 + 3.0 * fract(phase * 3.0)) + phase;
	vec3 side = vec3(cos(spin), sin(spin * 0.7) * 0.5, sin(spin));
	vec3 up = normalize(cross(side, vec3(sin(spin * 0.6), 0.4, cos(spin * 0.6))));
	side = normalize(side);
	vec2 corner = UV * 2.0 - 1.0;
	VERTEX = place + (side * corner.x + up * corner.y * 0.6) * size;
	facing = (VIEW_MATRIX * vec4(cross(side, up), 0.0)).xyz;
	vec3 brown = mix(vec3(0.2, 0.14, 0.08), vec3(0.36, 0.3, 0.17), fract(phase * 5.0));
	tint = leaf ? brown : vec3(0.55, 0.5, 0.42);
}

void fragment() {
	// The outline of a leaf, with a point at each end.
	vec2 spot = abs(UV * 2.0 - 1.0);
	if (spot.y > (1.0 - spot.x * spot.x) * 0.8) {
		discard;
	}
	ALBEDO = tint;
	ROUGHNESS = 1.0;
	NORMAL = normalize(facing);
}

// Both faces get the light, as the corn does.
void light() {
	float shine = 0.4 + 0.6 * abs(dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += shine * ATTENUATION * LIGHT_COLOR / PI;
}
