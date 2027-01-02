shader_type spatial;
// The parody ads (street_ads.gd): the posters' atlas, and flat vertex colour for frames, feet and lamps
// (COLOR.a 1). Shaded like the city with the cloud shadows; at night the pictures and the lamps are
// lit. Holed and ghosted with the wall behind (wall_mark.gdshader's cuts, the same dither), so a sheet
// never floats in front of the car; main.gd sets the values as on the building material.

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"
#include "res://shaders/ghost.gdshaderinc"

uniform sampler2D posters : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float clouds = 0.18;
uniform float picture_glow = 0.6;
uniform bool soft_highlights = false;
uniform bool fairy_lights = true;
uniform float fade_radius = 7.5;
uniform float ghost_keep = 0.0;
varying vec3 world_pos;

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Only Sawa's flat-colour Christmas drops use a negative UV.
	bool fairy = UV.x < -1.0;
	if (fairy && (!fairy_lights || lights_on < 0.001)) {
		discard;
	}
	vec3 c = mix(texture(posters, UV).rgb, srgb_to_linear(COLOR.rgb), COLOR.a);
	ALBEDO = c * (1.0 - clouds * daylight * cloud_shadow(world_pos.xz, TIME));
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
	ivec2 p = ivec2(FRAGCOORD.xy) % 4;
	float threshold = (BAYER[p.y * 4 + p.x] + 0.5) / 16.0;
	float hole = 0.0;
	if (fade_radius > 0.0) {
		float d = length(VERTEX.xy - car_view.xy);
		hole = (1.0 - smoothstep(fade_radius * 0.5, fade_radius, d)) * step(car_view.z + 1.0, VERTEX.z) * step(-50000.0, car_view.z);  // unfed: whole
	}
	float ghost = ghost_fade(VERTEX.xy, world_pos.xz) * (1.0 - ghost_keep);
	if (threshold < max(hole * 0.92, ghost)) {
		discard;
	}
	// Two bright knots on the same opaque Christmas drop.
	float knots = max(step(0.47, UV.y) * step(UV.y, 0.63), step(0.82, UV.y));
	float headroom = 1.0;
	if (soft_highlights && !fairy) {
		// Protect flat white ink. The cream and blue coat highlights roll off before white.
		float peak = max(c.r, max(c.g, c.b));
		float floor_rgb = min(c.r, min(c.g, c.b));
		float white_ink = smoothstep(0.84, 0.97, floor_rgb) * (1.0 - smoothstep(0.015, 0.06, peak - floor_rgb));
		float luma = dot(c, vec3(0.2126, 0.7152, 0.0722));
		headroom = 1.0 / (1.0 + 1.65 * (1.0 - white_ink) * luma);
	}
	EMISSION = c * lights_on * (fairy ? mix(0.95, 2.4, knots) : picture_glow * headroom * (1.0 - COLOR.a));
}
