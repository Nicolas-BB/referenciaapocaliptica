shader_type spatial;
render_mode cull_disabled;
// The body of the zombie that bursts. The belly is the bright green part of the picture, and it
// glows softly in the dark. While the zombie swells, what is near the middle of the belly goes
// away from it, the shirt too, and the glow gets stronger. All lengths are in cm, as the mesh.

const float GREEN_START = 0.15; // How much greener than red and blue a point is to be belly
const float GREEN_FULL = 0.4;
const float GLOW = 0.35; // Of the color of the belly, with no light on it
const float SWOLLEN_GLOW = 0.9; // The same, fully swollen: it grows evenly, with no blinking
const float GROWTH = 14.0; // How far the belly goes out, fully swollen
const float REACH_FULL = 32.0; // All of the growth up to here from the middle of the belly
const float REACH_END = 55.0; // None from here on: the head, the hands and the feet stay

uniform sampler2D picture : source_color, filter_linear_mipmap;
uniform float swelling : hint_range(0.0, 1.0) = 0.0;
uniform vec3 middle = vec3(0.0); // Of the belly, in the skeleton

void vertex() {
	vec3 out_of_belly = VERTEX - middle;
	float distance_to_middle = max(length(out_of_belly), 0.001);
	float share = 1.0 - smoothstep(REACH_FULL, REACH_END, distance_to_middle);
	VERTEX += out_of_belly / distance_to_middle * GROWTH * swelling * share;
}

void fragment() {
	vec3 color = texture(picture, UV).rgb;
	float belly = smoothstep(GREEN_START, GREEN_FULL, color.g - max(color.b, color.r * 0.75));
	ALBEDO = color;
	ROUGHNESS = 1.0;
	EMISSION = color * belly * mix(GLOW, SWOLLEN_GLOW, swelling);
}
