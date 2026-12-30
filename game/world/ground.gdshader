shader_type spatial;
// The ground under the open sky (X302-A): a picture that repeats over the map by the place of each
// point, not by the piece of floor. So the road, the stops and the field have no seam between them.
// A second look at the same picture, much bigger, makes light and dark patches, so that nobody
// notices it repeats. Only two samples for each point, for the weak PCs.

uniform sampler2D picture : source_color, repeat_enable, filter_linear_mipmap;
uniform vec3 color : source_color = vec3(0.5); // the mean color of the floor
uniform float size = 3.0; // m of each copy of the picture
uniform float patches : hint_range(0.0, 1.0) = 0.5; // how strong the big patches are
uniform float shine : hint_range(0.0, 1.0) = 0.05;

const float PATCH_SIZE = 7.3; // times bigger than the picture
const float WHOLE = 20.0; // the smallest copy of the picture: a single point, with its mean color

varying vec2 place;
varying flat vec3 mean;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz / size;
	mean = max(textureLod(picture, vec2(0.5), WHOLE).rgb, vec3(0.001));
}

void fragment() {
	vec3 near = texture(picture, place).rgb / mean;
	float far = dot(texture(picture, place.yx / PATCH_SIZE).rgb / mean, vec3(1.0 / 3.0));
	ALBEDO = clamp(color * near * mix(1.0, far, patches), 0.0, 1.0);
	ROUGHNESS = 1.0 - shine;
	SPECULAR = 0.3;
}
