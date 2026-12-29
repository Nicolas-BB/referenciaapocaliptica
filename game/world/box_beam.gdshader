shader_type spatial;
// The beam of light over the mystery box (W112-A): a flat strip that turns to the camera around its
// own height, brighter in the middle and fading at the bottom and towards the sky. It only adds
// light, and the fog does not hide it: the script makes it weaker there.
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;

uniform vec3 color : source_color = vec3(1.0, 0.72, 0.3);
uniform float strength = 1.0; // From 0 to 1
uniform float bottom = 12.0; // m over the box: over the roofs, even from the ground floor
uniform float top = 160.0;
uniform float width = 10.0; // m, with the halo: from the other side of the map, it is still seen

void vertex() {
	// The mesh is a square from -0.5 to 0.5.
	vec3 middle = MODEL_MATRIX[3].xyz;
	float size = length(MODEL_MATRIX[1].xyz);
	vec3 to_eye = CAMERA_POSITION_WORLD - middle;
	vec3 side = normalize(vec3(to_eye.z, 0.0, -to_eye.x) + vec3(0.0001, 0.0, 0.0));
	vec3 place = middle + side * VERTEX.x * width * size;
	place.y += mix(bottom, top, VERTEX.y + 0.5) * size;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(place, 1.0);
}

void fragment() {
	float across = 1.0 - abs(UV.x - 0.5) * 2.0;
	float up = 1.0 - UV.y;
	float ends = smoothstep(0.0, 0.08, up) * (1.0 - smoothstep(0.35, 1.0, up));
	float core = smoothstep(0.7, 0.95, across);
	float halo = pow(across, 2.0) * 0.35;
	ALBEDO = color * (core + halo) * ends * strength;
}
