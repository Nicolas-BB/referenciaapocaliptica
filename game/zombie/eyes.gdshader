shader_type spatial;
// The yellow shine of the eyes of a zombie: a bright dot with a soft halo, drawn a little closer
// to the camera than the face, so the nose and the brow do not cut it. The back is not drawn: from
// behind the head, it does not show.
// It goes out little by little in the fog by itself: the fog of the game would paint the whole
// square, because this only adds light.
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_back, fog_disabled;

global uniform vec2 fog_depth; // m: where the fog starts and where it covers everything

uniform vec3 color : source_color = vec3(1.0, 0.72, 0.08);
uniform float core = 0.2; // Radius of the dot, as a share of the halo
uniform float halo = 0.4; // How strong the halo is
uniform float closer = 0.05; // m towards the camera
uniform float reach = 1.0; // How many times farther than everything else they show in the fog

void vertex() {
	vec3 seen = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	seen -= normalize(seen) * closer;
	POSITION = PROJECTION_MATRIX * vec4(seen, 1.0);
}

void fragment() {
	float from_middle = length(UV - 0.5) * 2.0;
	float dot_light = 1.0 - smoothstep(core * 0.6, core, from_middle);
	float halo_light = pow(max(0.0, 1.0 - from_middle), 2.0) * halo;
	float clear = 1.0 - smoothstep(fog_depth.x * reach, fog_depth.y * reach, length(VERTEX));
	ALBEDO = color * (dot_light + halo_light) * clear;
}
