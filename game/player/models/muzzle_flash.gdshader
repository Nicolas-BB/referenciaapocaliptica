shader_type spatial;
// The fire out of a gun with real bullets, for a moment: a star seen from the front, or, with
// [along], a flame that goes forward, seen from the side.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

uniform bool along = false;
uniform vec3 core : source_color = vec3(1.0, 0.95, 0.75);
uniform vec3 edge : source_color = vec3(1.0, 0.45, 0.08);

void fragment() {
	float heat;
	if (along) {
		// UV.y goes from the end of the flame (0) to the gun (1).
		float side = abs(UV.x - 0.5) * 2.0;
		float wide = sin(PI * pow(1.0 - UV.y, 0.45)) * 0.8;
		heat = clamp(1.0 - side / max(wide, 0.001), 0.0, 1.0) * smoothstep(0.0, 0.5, UV.y);
	} else {
		vec2 spot = (UV - 0.5) * 2.0;
		float far = length(spot);
		float point = pow(abs(cos(atan(spot.y, spot.x) * 2.5)), 3.0);
		heat = clamp(1.0 - far / mix(0.4, 1.0, point), 0.0, 1.0);
	}
	ALBEDO = mix(edge, core, smoothstep(0.25, 0.8, heat)) * smoothstep(0.0, 0.45, heat) * 1.6;
}
