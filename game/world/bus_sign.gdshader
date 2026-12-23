shader_type spatial;
// The sign of the bus: the text runs from the right to the left on little lamps, in a loop. The
// text comes as a picture, drawn only when it changes.
render_mode unshaded, shadows_disabled;

uniform sampler2D text : filter_linear, repeat_disable;
uniform float text_ratio = 8.0; // Width of the picture over its height
uniform float sign_ratio = 6.6; // Width of the sign over its height
uniform float rows = 20.0; // Of lamps
uniform float speed = 22.0; // Lamps per second
uniform vec3 on_color : source_color = vec3(1.0, 0.55, 0.08);
uniform vec3 off_color : source_color = vec3(0.05, 0.025, 0.01);

void fragment() {
	vec2 lamps = vec2(rows * sign_ratio, rows);
	vec2 lamp = floor(UV * lamps);
	float text_lamps = rows * text_ratio;
	float moved = mod(floor(TIME * speed), lamps.x + text_lamps);
	vec2 at = vec2((lamp.x + 0.5 - lamps.x + moved) / text_lamps, (lamp.y + 0.5) / rows);
	float inside = step(0.0, at.x) * step(at.x, 1.0);
	float lit = smoothstep(0.3, 0.6, textureLod(text, at, 0.0).r) * inside;
	// Far away, the lamps are too small to be drawn one by one.
	float blur = clamp(fwidth(UV.y * rows) * 1.5, 0.0, 1.0);
	float bulb = 1.0 - smoothstep(0.32, 0.5, length(fract(UV * lamps) - 0.5));
	ALBEDO = mix(off_color, on_color * 1.6, lit) * mix(bulb, 0.7, blur);
}
