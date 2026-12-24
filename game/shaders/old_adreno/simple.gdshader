shader_type spatial;
// TEST: a small house shader for old Adrenos, the fallback if build 21's can't be made to draw there. Its own
// colours, one window grid, lit windows and street-lamp light at night, snow, the see-through window.
// No tables, no landmark skins, no house types.
render_mode cull_disabled, specular_disabled;

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"
#include "res://shaders/ghost.gdshaderinc"

global uniform float snow_cover;
global uniform float rain;
uniform float clouds = 0.18;
uniform float ghost_keep = 0.19;
varying vec3 world_pos;
varying vec3 world_n;
varying flat vec2 style;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	style = UV2;
}

// The 4 x 4 Bayer step at pixel `p`, worked out instead of read from a table.
float bayer(ivec2 p) {
	ivec2 a = p % 2;
	ivec2 b = (p / 2) % 2;
	return float(4 * ((a.x ^ a.y) * 2 + a.y) + (b.x ^ b.y) * 2 + b.y);
}

void fragment() {
	vec3 col = srgb_to_linear(COLOR.rgb);
	float wall = max(step(0.0, UV.x), step(-0.5, UV.y)) * step(abs(world_n.y), 0.5);
	float glassy = step(12.0, style.x) * step(style.x, 13.999);
	float seed = fract(style.x * 7.31);
	vec2 cell = vec2(mix(2.6 + seed, 1.5, glassy), 3.2);
	vec2 at = UV / cell;
	vec2 f = fract(at);
	vec2 soft = fwidth(at) + 0.001;
	vec2 lo = mix(vec2(0.28, 0.3), vec2(0.06, 0.12), glassy);
	vec2 hi = mix(vec2(0.72, 0.8), vec2(0.94, 0.96), glassy);
	vec2 in_pane = smoothstep(lo - soft, lo + soft, f) * (1.0 - smoothstep(hi - soft, hi + soft, f));
	float pane = in_pane.x * in_pane.y * wall * step(style.x, 13.999);
	pane *= 1.0 - smoothstep(0.35, 0.8, max(soft.x, soft.y)) * 0.6;
	float pick = hash12(floor(at) + seed * 31.0);
	vec3 glass = srgb_to_linear(mix(vec3(0.2, 0.26, 0.34), sky_colour, 0.15 + 0.25 * pick)) * (0.35 + 0.65 * daylight);
	col = mix(col, glass, pane * 0.85);
	float up = smoothstep(0.3, 0.55, normalize(world_n).y);
	col = mix(col, vec3(0.78, 0.82, 0.88), up * smoothstep(0.1, 0.6, snow_cover) * 0.9);
	ALBEDO = col * cloud_shade(world_pos.xz, TIME, clouds, daylight, rain);
	ROUGHNESS = 0.95;
	vec3 lit = mix(vec3(1.0, 0.72, 0.38), vec3(0.75, 0.85, 1.0), step(0.8, pick)) * step(0.68, fract(pick * 7.7)) * pane;
	vec3 lamp = col * vec3(1.0, 0.72, 0.42) * (1.0 - smoothstep(0.5, 9.0, UV.y)) * wall * 0.35;
	float fade = ghost_fade(VERTEX.xy, world_pos.xz);
	EMISSION = (lit * 0.9 + lamp) * lights_on * (1.0 - fade);
	if ((bayer(ivec2(FRAGCOORD.xy)) + 0.5) / 16.0 < fade * (1.0 - ghost_keep)) {
		discard;
	}
}
