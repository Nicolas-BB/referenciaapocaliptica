shader_type spatial;
// The bar over a zombie that a Deadline fills (H44-A): it always faces the camera, goes from
// yellow to red, and shines in the dark. The walls hide it, as they hide the zombie.
render_mode unshaded, cull_disabled, shadows_disabled;

uniform float fill : hint_range(0.0, 1.0) = 0.0;

const vec3 BACK = vec3(0.02, 0.02, 0.025);
const vec3 START = vec3(1.0, 0.8, 0.1);
const vec3 END = vec3(1.0, 0.08, 0.04);
const vec2 BORDER = vec2(0.03, 0.2); // shares of the width and of the height

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 inside = (UV - BORDER) / (1.0 - 2.0 * BORDER);
	bool lit = inside.x >= 0.0 && inside.x <= fill && inside.y >= 0.0 && inside.y <= 1.0;
	ALBEDO = lit ? mix(START, END, fill) : BACK;
}
