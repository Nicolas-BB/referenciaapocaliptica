shader_type spatial;
// The boards of the barrier (X292-A): orange and white stripes, worn out, with cracks that open as
// "damage" goes from 0 to 1.

uniform float damage : hint_range(0.0, 1.0) = 0.0;
uniform float shift = 0.0; // m, so that the cracks of the two boards are not the same
uniform sampler2D wear: source_color, repeat_enable, filter_linear_mipmap;
uniform vec3 orange : source_color = vec3(0.95, 0.33, 0.04);
uniform vec3 white : source_color = vec3(0.86, 0.85, 0.8);

const float STRIPES = 2.4; // per meter

varying vec3 place;

void vertex() {
	place = VERTEX;
}

// How dark the crack at "x" is, along the board.
float crack(float x, float width) {
	float y = place.y + shift * 0.4;
	float bend = 0.035 * sin(y * 31.0 + x * 9.0) + 0.02 * sin(y * 83.0 + x * 5.0);
	return 1.0 - smoothstep(width * 0.5, width, abs(place.x - x - bend - shift));
}

void fragment() {
	float along = (place.x + place.y) * STRIPES;
	float stripe = abs(fract(along) - 0.5) - 0.25;
	float soft = fwidth(along);
	vec3 color = mix(orange, white, smoothstep(-soft, soft, stripe));
	float old = texture(wear, place.xy * 0.8 + place.zz).r;
	color *= mix(0.6, 1.1, old);
	float cracks = crack(-0.55, 0.05 * smoothstep(0.1, 0.5, damage));
	cracks = max(cracks, crack(0.3, 0.07 * smoothstep(0.35, 0.8, damage)));
	cracks = max(cracks, crack(0.75, 0.06 * smoothstep(0.6, 1.0, damage)));
	cracks *= step(0.1, damage);
	ALBEDO = mix(color * (1.0 - 0.35 * damage), vec3(0.05, 0.035, 0.03), cracks);
	ROUGHNESS = 0.8;
}
