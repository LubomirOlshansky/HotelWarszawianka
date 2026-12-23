shader_type spatial;
// The filming rain's hits (film_rain.gd, --film-rain; videos at Max only): small rings that open and
// fade where a drop lands, on road, paving and water (never grass, roofs or the underside of a tree),
// clearest in standing water. Placed in the
// world from the depth buffer, so they keep their size when the camera comes close; from far they
// shrink to a sparkle. Drawn after the post pass, adding light only.
render_mode unshaded, blend_add, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/city_maps.gdshaderinc"

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
global uniform float daylight;
global uniform float wetness;
uniform float clock = 0.0;
uniform float share = 0.4;
uniform float strength = 1.0;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

vec3 at(vec2 uv, mat4 inv) {
	vec4 v = inv * vec4(uv * 2.0 - 1.0, textureLod(depth_tex, uv, 0.0).r, 1.0);
	return v.xyz / v.w;
}

// One grid of hits, `cell` metres wide; `m` is a pixel's size on the ground.
float hits(vec2 xz, float cell, float m, float seed) {
	vec2 id = floor(xz / cell);
	float life = 0.34;
	float phase = hash12(id + seed) * 7.0;
	float turn = floor(clock / life + phase);
	float age = fract(clock / life + phase);
	vec2 k = id + turn * vec2(17.3, 9.1) + seed;
	if (hash12(k) > share) {
		return 0.0;
	}
	vec2 mid = (id + 0.32 + 0.36 * vec2(hash12(k + 3.7), hash12(k + 8.9))) * cell;
	float d = length(xz - mid);
	float r = cell * 0.3 * sqrt(age);
	float line = max(m * 0.75, cell * 0.022);
	float ring = exp(-pow((d - r) / line, 2.0)) * (1.0 - age) * (1.0 - age);
	float hit = exp(-pow(d / max(m, cell * 0.05), 2.0)) * smoothstep(0.35, 0.0, age);
	// From far only the sparkle is left: a ring a few pixels wide reads as a snowflake.
	return ring * 0.8 * smoothstep(0.03, 0.012, m) + hit * 1.2;
}

void fragment() {
	vec2 px = 1.0 / VIEWPORT_SIZE;
	vec3 c = at(SCREEN_UV, INV_PROJECTION_MATRIX);
	vec3 r = at(SCREEN_UV + vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	vec3 l = at(SCREEN_UV - vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	vec3 d = at(SCREEN_UV + vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	vec3 u = at(SCREEN_UV - vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	vec3 h = abs(r.z - c.z) < abs(c.z - l.z) ? r - c : c - l;
	vec3 v = abs(u.z - c.z) < abs(c.z - d.z) ? u - c : c - d;
	vec3 n_view = normalize(cross(h, v));
	// Towards the lens, whichever way the picture's rows run.
	vec3 look = abs(PROJECTION_MATRIX[3][3]) > 0.5 ? vec3(0.0, 0.0, -1.0) : c;
	n_view *= -sign(dot(n_view, look));
	vec3 n = (INV_VIEW_MATRIX * vec4(n_view, 0.0)).xyz;
	float level = smoothstep(0.86, 0.95, n.y);
	vec2 xz = (INV_VIEW_MATRIX * vec4(c, 1.0)).xz;
	vec4 surf = city_surface_at(xz);
	float street = step(0.2, surf.b) * step(surf.b, 0.6);
	level *= max(street * (0.4 + 0.6 * city_standing_water(surf, wetness)), step(0.004, surf.r) * 0.6);
	float m = length(h);  // the narrow way across a pixel
	float s = 0.0;
	if (level > 0.0) {
		// Two octaves of cells, blended, keep the hits a few pixels wide at any zoom.
		float o = log2(max(m * 13.0, 0.26) / 0.26);
		float f = floor(o);
		float a = 0.26 * exp2(f);
		s = mix(hits(xz, a, m, 1.0 + f), hits(xz, a * 2.0, m, 2.0 + f), smoothstep(0.3, 0.7, o - f));
	}
	vec3 light = textureLod(screen_tex, SCREEN_UV, 3.0).rgb * 1.2 + textureLod(screen_tex, SCREEN_UV, 6.0).rgb * 0.7
			+ mix(vec3(0.012, 0.015, 0.022), vec3(0.12), daylight);
	ALBEDO = min(light, vec3(1.2)) * s * level * strength;
}
