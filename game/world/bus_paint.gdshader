shader_type spatial;
// The paint of the old bus: the color of each vertex, with rust that eats it in stains, more of it
// near the ground, and dirt all over. One material for the whole body, so it is drawn at once.
// The alpha of the color is how much a part rusts.

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 dark_rust : source_color = vec3(0.2, 0.11, 0.07);
uniform vec3 light_rust : source_color = vec3(0.47, 0.28, 0.15);

varying vec2 place; // On the wall or, lying flat, on the floor
varying float height;

void vertex() {
	vec2 wall = vec2(VERTEX.x + VERTEX.z, VERTEX.y);
	place = abs(NORMAL.y) > 0.8 ? VERTEX.xz : wall;
	height = VERTEX.y;
}

void fragment() {
	float big = texture(noise, place * 0.21).r;
	float small = texture(noise, place * 0.93 + 0.4).r;
	float low = 1.0 - smoothstep(0.3, 1.5, height);
	float eaten = big * 0.6 + small * 0.4 + low * 0.13;
	float rust = smoothstep(0.63, 0.7, eaten) * COLOR.a;
	// Rusty water runs down around the stains.
	float stained = smoothstep(0.5, 0.66, eaten) * 0.45 * COLOR.a;
	vec3 paint = pow(COLOR.rgb, vec3(2.2)) * mix(0.65, 1.05, small);
	paint = mix(paint, paint * vec3(0.62, 0.42, 0.26), stained);
	ALBEDO = mix(paint, mix(dark_rust, light_rust, small), rust);
	EMISSION = ALBEDO * 0.08; // The blue night has no yellow: without this, the sides are black
	ROUGHNESS = mix(0.6, 1.0, rust);
	SPECULAR = mix(0.4, 0.1, rust);
}
