shader_type canvas_item;
// The scope of the Sniper over the whole screen (G50-A): black around a round glass, darker near
// its edge, with a thin cross that opens in the middle. It keeps round on any screen.

uniform float radius = 0.44; // of the glass, in heights of the screen
uniform float thin = 0.0011; // half of the thin line, in heights of the screen
uniform float thick = 0.004; // half of the thick line, near the edge
uniform float open = 0.012; // from the middle to where the lines start
uniform float dot_size = 0.0022;

void fragment() {
	vec2 size = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 spot = (SCREEN_UV - 0.5) * vec2(size.x / size.y, 1.0);
	float away = length(spot);
	float pixel = 1.0 / size.y;
	float shade = smoothstep(radius * 0.8, radius, away) * 0.75;
	shade = mix(shade, 1.0, smoothstep(radius - pixel, radius + pixel, away));
	float across = min(abs(spot.x), abs(spot.y));
	float along = max(abs(spot.x), abs(spot.y));
	float width = along > radius * 0.45 ? thick : max(thin, pixel * 0.6);
	float line = (1.0 - smoothstep(width, width + pixel, across)) * step(open, along);
	float middle = 1.0 - smoothstep(dot_size, dot_size + pixel, away);
	COLOR = vec4(mix(vec3(0.0), vec3(0.85, 0.08, 0.05), middle), max(max(shade, line), middle));
}
