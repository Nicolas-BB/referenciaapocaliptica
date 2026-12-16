shader_type spatial;
render_mode unshaded;
// The perforated black screen that closes the balcony. The holes are painted, not transparent:
// each one shows what would be out there (sky, treetops or the street one floor below, with the
// rain in front of them).

const float HOLE_PITCH = 0.16;
const float HOLE_RADIUS = 0.23; // In pitches
const float HOLE_COVERAGE = 0.33; // Share of the screen that is hole, used when it is far away
const float BAR_SPACING = 1.0;
const float BAR_WIDTH = 0.05;
const float VIEW_DISTANCE = 15.0;
const float TREETOP_HEIGHT = 0.8;
const float STREET_HEIGHT = -3.6; // The office is on the second floor
const float RAIN_LENGTH = 0.35; // Of each streak, as a share of the space between two of them
const float RAIN_SPEED = 9.0; // m/s
const vec3 LIGHTNING_COLOR = vec3(0.6, 0.7, 1.0);

uniform vec3 plate_color : source_color = vec3(0.24, 0.24, 0.25);
uniform vec3 bar_color : source_color = vec3(0.06, 0.06, 0.07);
uniform vec3 sky_color : source_color = vec3(0.85, 0.92, 0.97);
uniform vec3 tree_color : source_color = vec3(0.3, 0.5, 0.2);
uniform vec3 street_color : source_color = vec3(0.5, 0.48, 0.46);
uniform vec3 rain_color : source_color = vec3(0.5, 0.58, 0.75);
uniform float rain : hint_range(0.0, 1.0) = 0.0; // How strong the rain looks
uniform float lightning : hint_range(0.0, 1.0) = 0.0; // Set by the Storm

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float random(float seed) {
	return fract(sin(seed * 12.9898) * 43758.5453);
}

// The streaks of rain on an imaginary wall, this far from the screen (m). Each column of the
// wall has its own streaks, "gap" meters apart.
float rain_streaks(vec3 ray, float distance_out, float column_width, float gap) {
	vec3 seen = world_position + ray * (distance_out / max(abs(ray.x), 0.01));
	float column = seen.z / column_width;
	float luck = random(floor(column) + distance_out);
	float fall = fract(seen.y / gap + TIME * RAIN_SPEED / gap * (0.8 + 0.4 * luck) + luck);
	float along = (1.0 - fall / RAIN_LENGTH) * step(fall, RAIN_LENGTH);
	float across = 1.0 - smoothstep(0.1, 0.3, abs(fract(column) - 0.5));
	return along * across * (1.0 - smoothstep(0.3, 1.0, fwidth(column))); // Gone when too thin
}

// What is seen from the balcony, on an imaginary wall VIEW_DISTANCE meters away
vec3 outside(vec3 camera) {
	vec3 ray = world_position - camera;
	vec3 seen = world_position + ray * (VIEW_DISTANCE / max(abs(ray.x), 0.01));
	float treetop = TREETOP_HEIGHT + 0.5 * sin(seen.z * 0.9) + 0.3 * sin(seen.z * 2.3);
	vec3 sky = mix(sky_color, LIGHTNING_COLOR, lightning);
	vec3 color = mix(tree_color, sky, smoothstep(treetop - 0.2, treetop + 0.2, seen.y));
	color = mix(street_color, color, smoothstep(STREET_HEIGHT - 0.1, STREET_HEIGHT + 0.1, seen.y));
	float streaks = rain_streaks(ray, 0.4, 0.06, 1.6) + rain_streaks(ray, 2.0, 0.1, 2.4) * 0.6;
	return color + rain_color * streaks * rain;
}

void fragment() {
	vec2 screen = world_position.zy;
	vec2 cell = screen / HOLE_PITCH;
	float blur = max(fwidth(cell.x), fwidth(cell.y));
	float to_hole = min(length(fract(cell) - 0.5), length(fract(cell + 0.5) - 0.5));
	float hole = 1.0 - smoothstep(HOLE_RADIUS - blur * 0.5, HOLE_RADIUS + blur * 0.5, to_hole);
	hole = mix(hole, HOLE_COVERAGE, smoothstep(0.3, 0.7, blur));

	float to_bar = abs(fract(screen.x / BAR_SPACING) - 0.5) * BAR_SPACING;
	float bar_blur = fwidth(screen.x);
	float bar = 1.0 - smoothstep(BAR_WIDTH * 0.5, BAR_WIDTH * 0.5 + bar_blur, to_bar);

	vec3 color = mix(plate_color, outside(CAMERA_POSITION_WORLD), hole);
	ALBEDO = mix(color, bar_color, bar);
}
