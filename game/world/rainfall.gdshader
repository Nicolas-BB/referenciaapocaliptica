shader_type spatial;
// The drops of the rain and their splashes (RF-57, W68-A). They fall in a box around the camera, each
// one always in its own place of the map, and what leaves by one side comes back by the other. The
// "roofs" picture tells how high the map is in each square meter around: a drop ends there, so
// none falls inside a building, and the splashes are over whatever the drops hit. The bus moves, so
// it is left out by its own box.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, world_vertex_coords;

const vec3 BOX = vec3(18.0, 8.0, 18.0); // m
const float SPEED = 13.0; // m/s
const float SPLASHES = 0.3; // The share of them that are splashes; the others are drops
const float SPLASH_TIME = 0.35; // s
const float LENGTH = 0.55; // m of each drop on the screen, stretched by its speed
const vec2 SLANT = vec2(0.1, 0.05); // m to the side for each m down

uniform sampler2D roofs : filter_nearest, repeat_enable; // m over the ground
uniform float ground = 0.0; // m, on the map
uniform float amount = 1.0; // of rain, from 0 to 1
uniform mat4 into_bus = mat4(1.0); // from the map to the space of the bus
uniform vec3 bus_half = vec3(0.0); // m: half of its size; 0 with no bus
uniform vec3 color : source_color = vec3(0.6, 0.68, 0.85);

varying float splash; // 1 for a splash
varying float strength;

vec2 random(vec2 seed) {
	return fract(sin(vec2(dot(seed, vec2(127.1, 311.7)), dot(seed, vec2(269.5, 183.3)))) * 43758.5453);
}

void vertex() {
	vec3 seed = INSTANCE_CUSTOM.xyz; // from 0 to 1
	bool flat_one = seed.z < SPLASHES;
	float turn = TIME / (flat_one ? SPLASH_TIME : BOX.y / SPEED) + seed.x * 7.0 + seed.y;
	float part = fract(turn); // of its fall, or of its splash
	// Another place at each fall.
	vec2 luck = random(seed.xy + mod(floor(turn), 97.0) * 0.013);
	vec2 near = fract(luck - CAMERA_POSITION_WORLD.xz / BOX.xz) - 0.5;
	vec2 place = CAMERA_POSITION_WORLD.xz + near * BOX.xz;
	ivec2 cells = textureSize(roofs, 0);
	float roof = texelFetch(roofs, ivec2(mod(floor(place), vec2(cells))), 0).r;
	float height = flat_one ? roof + 0.02 : BOX.y * (1.0 - part);

	vec3 middle = vec3(place.x, ground + height, place.y);
	if (!flat_one) {
		middle.xz -= SLANT * (height - roof);
	}
	float away = distance(middle, CAMERA_POSITION_WORLD);
	vec2 corner = UV * 2.0 - 1.0;
	if (flat_one) {
		float size = mix(0.02, 0.09, part);
		VERTEX = middle + vec3(corner.x, 0.0, corner.y) * size;
	} else {
		vec3 down = normalize(vec3(SLANT.x, -1.0, SLANT.y));
		vec3 side = normalize(cross(down, middle - CAMERA_POSITION_WORLD) + vec3(0.0001));
		// Never thinner than about a pixel, or it would blink.
		VERTEX = middle + side * corner.x * max(0.004, away * 0.0013) + down * corner.y * LENGTH * 0.5;
	}

	vec3 in_bus = abs((into_bus * vec4(middle - vec3(0.0, bus_half.y, 0.0), 1.0)).xyz);
	bool dry = all(lessThan(in_bus, bus_half)) || height < roof || seed.x > amount;
	if (dry) {
		VERTEX = vec3(0.0, -1000.0, 0.0); // out of the screen, with no size
	}
	splash = flat_one ? 1.0 : 0.0;
	strength = flat_one ? 0.5 * (1.0 - part) : 0.45;
	// Neither right in front of the eyes nor popping up at the sides of the box.
	strength *= smoothstep(0.4, 1.5, away);
	strength *= smoothstep(0.5, 0.4, max(abs(near.x), abs(near.y)));
}

void fragment() {
	vec2 spot = abs(UV * 2.0 - 1.0);
	float drop = (1.0 - spot.x) * (1.0 - spot.y * spot.y);
	float from_middle = length(spot);
	float ring = smoothstep(0.45, 0.8, from_middle) * smoothstep(1.0, 0.85, from_middle);
	ALBEDO = color;
	ALPHA = mix(drop, ring, splash) * strength;
}
