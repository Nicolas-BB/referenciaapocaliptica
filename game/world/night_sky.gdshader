shader_type sky;
// The picture of the sky (RF-72). It has only the part over the horizon. It turns by itself for the
// moon of the picture to be where the light of the moon comes from, and gets brighter together
// with it, in the lightnings of the storm. In the fog, all of it gets the color of the fog.

global uniform vec4 sky_cover; // the color of the fog, and how much of the sky it covers

uniform sampler2D picture : source_color, filter_linear, repeat_enable;
uniform float moon_place = 0.503; // of the width of the picture
uniform float bottom = 0.514; // of the whole sky, from the top, where the picture ends
uniform float calm_moon = 0.7; // LIGHT0_ENERGY with no lightning, or a bit more
uniform float lightning = 0.2; // how much a lightning adds to the sky
uniform vec3 ground : source_color = vec3(0.03, 0.04, 0.07); // the land too far to be drawn

void sky() {
	if (AT_CUBEMAP_PASS) {
		COLOR = ground; // nothing reflects the sky
	} else {
		float turn = atan(EYEDIR.z, EYEDIR.x);
		if (LIGHT0_ENABLED) {
			turn -= atan(LIGHT0_DIRECTION.z, LIGHT0_DIRECTION.x);
		}
		float down = acos(clamp(EYEDIR.y, -1.0, 1.0)) / PI;
		vec2 place = vec2(turn / TAU + moon_place, min(down / bottom, 0.96));
		vec3 night = textureLod(picture, place, 0.0).rgb;
		// Straight up, all the columns of the picture meet in one point: there, a piece of its
		// clouds is laid flat instead.
		vec2 flat_place = vec2(0.17, 0.42) + EYEDIR.xz * vec2(0.13, 0.5);
		vec3 top = textureLod(picture, flat_place, 0.0).rgb;
		night = mix(night, top, smoothstep(0.78, 0.95, EYEDIR.y));
		if (LIGHT0_ENABLED) {
			night *= 1.0 + max(0.0, LIGHT0_ENERGY - calm_moon) * lightning;
		}
		night = mix(night, ground, smoothstep(0.03, -0.01, EYEDIR.y));
		COLOR = mix(night, sky_cover.rgb, sky_cover.a);
	}
}
