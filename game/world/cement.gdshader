shader_type spatial;
// Burnt cement (X109-A), drawn by code: soft stains between two tones.

#include "surface.gdshaderinc"

uniform vec3 dark_color : source_color = vec3(0.34, 0.34, 0.36);
uniform vec3 light_color : source_color = vec3(0.5, 0.5, 0.52);
uniform sampler2D stains : repeat_enable, filter_linear_mipmap;

void fragment() {
	vec2 wall = on_surface();
	float stain = texture(stains, wall * vec2(0.3, 0.45)).r * 0.6 + texture(stains, wall * 1.1).r * 0.4;
	ALBEDO = mix(dark_color, light_color, stain);
	ROUGHNESS = 0.7;
}
