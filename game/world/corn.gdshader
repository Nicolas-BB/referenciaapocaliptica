shader_type spatial;
// The dry corn (W64-A). Every patch of the field draws the same plants: the ones that fall on a
// cell with no corn shrink to a point here. The plants lean with the wind, and bend away from
// whoever walks among them (N249-A). The ones under a body are trodden down: they would cover the
// whole screen of a player.
render_mode cull_disabled, specular_disabled, world_vertex_coords;

const float HEIGHT = 2.5;  // m
const int BODIES = 16;
const float REACH = 1.6;  // m around a body where the plants move

uniform sampler2D cells : filter_nearest, repeat_disable;
uniform vec4 area;  // the place of the grid on the map: x, z, and its size
uniform vec4 bodies[BODIES];  // x, z, how much it bends the plants and how much it shakes them
uniform int body_count = 0;
uniform vec3 low_color : source_color = vec3(0.19, 0.14, 0.08);
uniform vec3 high_color : source_color = vec3(0.62, 0.5, 0.28);

varying float tint;
varying float up;
varying vec3 side;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	vec2 cell = (root.xz - area.xy) / area.zw;
	bool inside = all(greaterThan(cell, vec2(0.0))) && all(lessThan(cell, vec2(1.0)));
	up = 0.0;
	tint = fract(sin(dot(root.xz, vec2(12.9898, 78.233))) * 43758.5453);
	side = (VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	if (!inside || textureLod(cells, cell, 0.0).r < 0.5) {
		VERTEX = root;
	} else {
		up = clamp((VERTEX.y - root.y) / HEIGHT, 0.0, 1.2);
		float phase = tint * 6.28;
		vec2 lean = vec2(sin(TIME * 1.3 + root.x * 0.25 + phase), cos(TIME * 1.1 + root.z * 0.3)) * 0.05;
		float trodden = 0.0;
		for (int i = 0; i < body_count; i++) {
			vec2 away = root.xz - bodies[i].xy;
			float far = length(away);
			float near = max(0.0, 1.0 - far / REACH);
			lean += away / max(far, 0.05) * near * bodies[i].z;
			lean += vec2(sin(TIME * 31.0 + phase), cos(TIME * 27.0 + phase)) * near * bodies[i].w;
			trodden = max(trodden, smoothstep(0.35, 0.7, near));
		}
		VERTEX.y = mix(VERTEX.y, root.y, trodden * 0.75);
		VERTEX.xz += lean * up * up;
	}
}

void fragment() {
	ALBEDO = mix(low_color, high_color, smoothstep(0.0, 0.8, up)) * (0.75 + 0.5 * tint);
	ROUGHNESS = 1.0;
	NORMAL = normalize(side);
}

// The light goes through the dry leaves: both faces get some.
void light() {
	float facing = 0.35 + 0.65 * abs(dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += facing * ATTENUATION * LIGHT_COLOR / PI;
}
