shader_type spatial;
// The soft light in the air around a lamp (W86-A), always turned to the camera. In the fog it is
// stronger and shows from farther than the lamp itself, as a weak stain: the next lamp tells where
// the road goes. It only adds light, so it goes out in the fog by itself, like the eyes.
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;

global uniform vec2 fog_depth; // m: where the fog starts and where it covers everything

uniform vec3 color : source_color = vec3(1.0, 0.62, 0.28);
uniform float strength = 1.0; // Of the lamp, from 0 to 1
uniform float clear_light = 0.35;
uniform float fog_light = 0.7;

varying float light;

void vertex() {
	vec3 middle = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float away = length(middle);
	float fogged = 1.0 - smoothstep(12.0, 60.0, fog_depth.y);
	light = mix(clear_light, fog_light, fogged) * strength;
	light *= 1.0 - smoothstep(fog_depth.y * 0.4, fog_depth.y * 2.3, away);
	vec3 seen = middle + vec3(VERTEX.xy, 0.0);
	// The camera sees no farther than the fog: closer and smaller, it is the same on the screen.
	// A bit closer always, so that the lamp and its arm do not cut it.
	seen *= min(1.0 - 0.4 / max(away, 1.0), fog_depth.y / away);
	POSITION = PROJECTION_MATRIX * vec4(seen, 1.0);
}

void fragment() {
	float from_middle = length(UV - 0.5) * 2.0;
	ALBEDO = color * pow(max(0.0, 1.0 - from_middle), 2.5) * light;
}
