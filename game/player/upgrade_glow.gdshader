shader_type spatial;
// The blue shine of an upgraded gun (X230-A), drawn over its own material: weak on the faces that
// look at the camera and strong on the edges. It does not blink.
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

uniform vec3 color : source_color = vec3(0.1, 0.45, 1.0);
uniform float base = 0.12;
uniform float edge = 0.9;

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = color * (base + edge * rim);
}
