shader_type spatial;
// One flame on a flat card with its base on the floor, always turned to the camera. The shape comes
// from noise that rises, so there is no texture file, and each card moves in its own way.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform;

uniform float power : hint_range(0.0, 1.0) = 1.0; // it grows when lit and shrinks at the end
uniform vec3 core : source_color = vec3(1.0, 0.72, 0.28);
uniform vec3 edge : source_color = vec3(0.85, 0.16, 0.02);

varying float number; // different on each card
varying float away; // m from the camera

float hash(vec2 at) {
	return fract(sin(dot(at, vec2(12.9898, 78.233))) * 43758.5453);
}

float noise(vec2 at) {
	vec2 cell = floor(at);
	vec2 part = fract(at);
	part = part * part * (3.0 - 2.0 * part);
	float low = mix(hash(cell), hash(cell + vec2(1.0, 0.0)), part.x);
	float high = mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), part.x);
	return mix(low, high, part.y);
}

void vertex() {
	number = INSTANCE_CUSTOM.x * 50.0;
	vec3 base = MODEL_MATRIX[3].xyz;
	vec3 look = (CAMERA_POSITION_WORLD - base) * vec3(1.0, 0.0, 1.0);
	away = length(look);
	vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), look + vec3(0.0001, 0.0, 0.0)));
	vec3 place = base + side * VERTEX.x * length(MODEL_MATRIX[0].xyz);
	place.y += VERTEX.y * length(MODEL_MATRIX[1].xyz) * power;
	VERTEX = (VIEW_MATRIX * vec4(place, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float up = 1.0 - UV.y;
	float time = TIME * 1.7 + number;
	float across = UV.x * 2.0 - 1.0;
	across += (noise(vec2(number, up * 2.5 - time)) - 0.5) * up * 1.1;
	float body = 1.0 - abs(across) / mix(0.85, 0.25, up);
	float heat = body * 1.1 + noise(vec2(across * 2.5 + number, up * 3.0 - time * 1.4)) * 0.9;
	heat = clamp(heat - up * 1.35 - 0.15, 0.0, 1.0);
	float ends = smoothstep(0.0, 0.12, up) * smoothstep(1.0, 0.8, abs(UV.x * 2.0 - 1.0));
	ALBEDO = mix(edge, core, smoothstep(0.25, 0.8, heat));
	// Close to the camera it fades, so that who runs through the fire still sees the way.
	ALPHA = smoothstep(0.0, 0.45, heat) * ends * smoothstep(0.5, 2.0, away) * 0.8 * power;
}
