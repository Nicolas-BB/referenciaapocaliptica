shader_type spatial;
// The low mist of the stops (W86-A): each puff is a soft picture that always turns to the camera and
// stays standing on the ground. It drifts slowly, and goes away right in front of the eyes.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D clouds : filter_linear_mipmap, repeat_enable;
uniform vec3 color : source_color = vec3(0.3, 0.35, 0.45);
uniform float strength = 0.6;

const float DRIFT = 1.6; // m to each side

varying float phase;
varying float away; // m from the camera

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	phase = fract(root.x * 0.137 + root.z * 0.311);
	root.x += sin(TIME * 0.09 + phase * 6.28) * DRIFT;
	root.z += cos(TIME * 0.07 + phase * 6.28) * DRIFT;
	vec3 to_camera = CAMERA_POSITION_WORLD - root;
	away = length(to_camera.xz);
	vec3 side = normalize(vec3(to_camera.z, 0.0, -to_camera.x) + vec3(0.0001));
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	vec3 place = root + side * VERTEX.x * size.x + vec3(0.0, VERTEX.y * size.y, 0.0);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(place, 1.0);
}

void fragment() {
	vec2 flow = vec2(TIME * 0.012 + phase, phase * 3.0);
	float cloud = texture(clouds, UV * vec2(0.9, 0.35) + flow).r;
	float height = 1.0 - UV.y;
	float shape = smoothstep(0.0, 0.35, UV.x) * smoothstep(1.0, 0.65, UV.x);
	shape *= smoothstep(0.0, 0.2, height) * smoothstep(1.0, 0.3, height);
	ALBEDO = color;
	ALPHA = shape * smoothstep(0.2, 0.65, cloud) * strength * smoothstep(1.5, 6.0, away);
}
