shader_type spatial;
// The cabinets of the data center (X258-A), painted on the plain blocks with no picture file: the
// doors side by side, the machines one over the other and their small lights. The cabinets go along
// the X of the block, and the painted sides are the ones that face -Z and +Z.

uniform vec3 body : source_color = vec3(0.09, 0.1, 0.12);
uniform vec3 machine : source_color = vec3(0.17, 0.19, 0.22);
uniform float cabinet = 0.5; // m: the width of each one
uniform float machines = 0.1; // m: the height of each machine
uniform float top = 2.1; // m from the floor
uniform float glow = 1.6;
uniform float blinking = 1.0; // 0 with the flashing lights off in the options (X115-A)

const float LIGHTS = 5.0; // places for a light in each machine
const float STEP = 0.045; // m between two of them
const float RADIUS = 0.009; // m

varying vec3 place;
varying vec3 side;

float chance(vec2 seed) {
	return fract(sin(dot(seed, vec2(12.9898, 78.233))) * 43758.5453);
}

void vertex() {
	place = VERTEX;
	side = NORMAL;
}

void fragment() {
	ALBEDO = body;
	ROUGHNESS = 0.5;
	float across = place.x / cabinet;
	float up = place.y / machines;
	vec2 cell = vec2(floor(across) + step(0.0, side.z) * 50.0 + floor(place.z) * 7.0, floor(up));
	vec2 inside = vec2(fract(across) * cabinet, fract(up) * machines);
	bool front = abs(side.z) > 0.5 && place.y > machines && place.y < top;
	bool in_door = inside.x > 0.04 && inside.x < cabinet - 0.04;
	if (front && in_door) {
		float kind = chance(cell);
		float gap = smoothstep(0.0, 0.012, inside.y) * smoothstep(machines, machines - 0.012, inside.y);
		// Some have small holes for the air, some are plain and some places are empty.
		float holes = kind > 0.55 ? step(0.5, fract(inside.x / 0.025)) * 0.45 : 0.0;
		float full = step(0.12, kind);
		ALBEDO = mix(body * 0.5, machine * (1.0 - holes), gap * full);
		float slot = floor((inside.x - 0.07) / STEP);
		if (slot >= 0.0 && slot < LIGHTS && full > 0.0) {
			vec2 seed = cell + vec2(slot * 3.1, slot * 5.7);
			vec2 middle = vec2(0.07 + (slot + 0.5) * STEP, machines * 0.5);
			float blur = max(fwidth(place.x) + fwidth(place.y), 0.002);
			float dot_shape = 1.0 - smoothstep(RADIUS, RADIUS + blur, distance(inside, middle));
			dot_shape *= min(1.0, RADIUS * 2.0 / blur); // from afar, small and weak
			// Each light swings slowly, in 2 to 6 s: it never flashes.
			float period = mix(2.0, 6.0, chance(seed + 1.3));
			float swing = 0.55 + 0.45 * sin(TIME * 6.283 / period + chance(seed + 2.9) * 6.283);
			float tone = chance(seed + 4.1);
			vec3 light = tone < 0.6 ? vec3(0.15, 0.65, 1.0)
				: (tone < 0.92 ? vec3(0.2, 1.0, 0.45) : vec3(1.0, 0.55, 0.1));
			EMISSION = light * dot_shape * glow * mix(1.0, swing, blinking) * step(0.3, chance(seed));
		}
	}
}
