shader_type spatial;
// Billboard posters (eggs.gd): a pixel-art texture drawn with pixel_font.gd, crisp
// (nearest filtering), shaded like the city. At night the billboard's lamps light
// it: it glows a little, enough for the bloom to pick up the brightest colours.

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"

uniform sampler2D poster : source_color, filter_nearest, repeat_disable;
uniform float clouds = 0.18;
uniform bool poster_band_motion_enabled = true;
// Opt-in, phase in turns, and the first and last texel centres of this atlas row.
instance uniform vec4 poster_band_motion = vec4(0.0);
// 86 turns per default TIME rollover (3600 s) keeps the ~42 s turn continuous.
const float POSTER_BAND_TURNS_PER_SECOND = 86.0 / 3600.0;
varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 poster_uv = UV;
	if (poster_band_motion_enabled && poster_band_motion.x > 0.0) {
		float phase = fract(TIME * POSTER_BAND_TURNS_PER_SECOND + poster_band_motion.y);
		// U=0 and U=1 meet on the cylinder. Wrap both to the same sample before scrolling.
		poster_uv.x = fract(fract(UV.x) - phase);
		// Keep the original V mapping, pinning only the edge samples to texels in this row.
		poster_uv.y = clamp(UV.y, poster_band_motion.z, poster_band_motion.w);
	}
	vec3 c = texture(poster, poster_uv).rgb;
	ALBEDO = c * (1.0 - clouds * daylight * cloud_shadow(world_pos.xz, TIME));
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
	if (lights_on > 0.001) {
		EMISSION = c * 0.7 * lights_on;
	}
}
