shader_type spatial;
// The hills and the houses far away (W114-A). They are farther than the fog lets anyone see, so
// they behave like a piece of the sky: the fog of the stops does not hide them, and the thick one
// covers them together with the sky. The light of the moon is worked out here, once for each
// vertex. The alpha of the color is how much a point shines by itself: windows and lamps.
render_mode unshaded, fog_disabled, shadows_disabled;

global uniform vec4 sky_cover; // the color of the fog, and how much of the sky it covers

const float NEAR = 95.0; // m: from here on, everything comes closer, to fit in what is drawn
const float SQUEEZE = 0.35;

uniform vec3 moon_side = vec3(-0.45, 0.6, 0.66);
uniform vec3 moon_color : source_color = vec3(0.6, 0.66, 0.85);
uniform vec3 haze : source_color = vec3(0.07, 0.095, 0.16); // the night air, over the farthest ones

varying vec3 light;
varying float far;

void vertex() {
	vec3 normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	light = moon_color * (0.3 + 0.7 * max(0.0, dot(normal, normalize(moon_side))));
	vec3 seen = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float away = length(seen);
	far = smoothstep(60.0, 170.0, away);
	float closer = away > NEAR ? NEAR + (away - NEAR) * SQUEEZE : away;
	POSITION = PROJECTION_MATRIX * vec4(seen * closer / max(away, 0.01), 1.0);
}

void fragment() {
	vec3 paint = pow(COLOR.rgb, vec3(2.2));
	vec3 night = mix(paint * light, haze, far * 0.55);
	ALBEDO = mix(mix(night, paint, COLOR.a), sky_cover.rgb, sky_cover.a);
}
