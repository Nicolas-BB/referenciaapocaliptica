shader_type spatial;
// The electricity on the fence of the tower (N299-A): three thin arcs that crawl along it, over a
// weak glow, stronger near the ground. UV: the meters along the fence, and 0 at the top, 1 at the
// ground. The arcs only move, and their light never changes, not to flash.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 color : source_color = vec3(0.3, 0.62, 1.0);
uniform float power = 0.0; // 0 out, 1 lit

float drawn(float cell) {
	return fract(fract(cell * 0.1031) * (fract(cell * 0.1031) + 33.33) * 17.17);
}

// From -1 to 1, smooth along x.
float bend(float x) {
	float cell = floor(x);
	float part = fract(x);
	return mix(drawn(cell), drawn(cell + 1.0), part * part * (3.0 - 2.0 * part)) * 2.0 - 1.0;
}

// The same, with sharp corners.
float zigzag(float x) {
	return mix(drawn(floor(x)), drawn(floor(x) + 1.0), fract(x)) * 2.0 - 1.0;
}

void fragment() {
	float along = UV.x;
	float up = 1.0 - UV.y;
	float light = 0.05 + 0.16 * pow(1.0 - up, 3.0);
	for (int index = 0; index < 3; index++) {
		float number = float(index);
		float way = index == 1 ? -1.0 : 1.0;
		float seed = 100.0 + number * 57.0;
		float slow = bend(along * 0.8 + seed + way * TIME * 1.3) * 0.11;
		float quick = zigzag(along * 5.0 + seed - way * TIME * 5.0) * 0.05;
		float away = abs(up - (0.2 + number * 0.28) - slow - quick);
		light += 0.9 * smoothstep(0.016, 0.0, away) + 0.22 * smoothstep(0.1, 0.0, away);
	}
	ALBEDO = mix(color, vec3(1.0), clamp(light - 0.6, 0.0, 0.7)) * light * power;
}
