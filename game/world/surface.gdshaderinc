// What the drawn surfaces share (brick, floor and cement): the place of each point on its wall or
// floor, in meters. The drawing follows the world, so it goes on from one block to the next, and
// the blocks need no texture coordinates.

varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

bool faces_up() {
	return abs(world_normal.y) > 0.5;
}

// The two directions of the surface in the world: the one along it, and the one going up
vec3 along() {
	return !faces_up() && abs(world_normal.x) > 0.5 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
}

vec3 upward() {
	return faces_up() ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0);
}

vec2 on_surface() {
	return vec2(dot(world_position, along()), dot(world_position, upward()));
}

float random(vec2 seed) {
	return fract(sin(dot(seed, vec2(12.9898, 78.233))) * 43758.5453);
}

// 1 in the pieces and 0 in the joints between them. "from_edge" is the distance (m) to the nearest
// joint, "blur" the size of a pixel (m), and "share" how much of the surface is not joint: far
// away, the joints are thinner than a pixel and turn into this even color.
float piece(float from_edge, float blur, float joint, float share) {
	float near = smoothstep(-blur, blur, from_edge);
	return mix(near, share, smoothstep(joint, joint * 4.0, blur));
}
