shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// The Blocks level's buildings (block_city.gd's meshes; UV.x = BLOCK_TAG - kind, UV.y the wall's
// foot), and any other mesh with the buildings' material in its plain colours. Windows are whole
// blocks counted from the world's axes, lit at night like lamps in a wall.

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"
#include "res://shaders/ghost.gdshaderinc"
#include "res://shaders/tunnel_cut.gdshaderinc"
#include "res://shaders/blocks/blocks.gdshaderinc"

global uniform float snow_cover;
uniform float fade_radius = 7.5;
uniform float ghost_keep = 0.0;
const float BLOCK_TAG = -4000.0;   // block_city.gd TAG
const vec3 PANE = vec3(0.045, 0.085, 0.13);
const vec3 GLASS_LOW = vec3(0.10, 0.24, 0.36);
const vec3 GLASS_HIGH = vec3(0.22, 0.38, 0.50);
const vec3 LIT_WARM = vec3(1.0, 0.62, 0.20);
const vec3 LIT_PALE = vec3(1.0, 0.86, 0.56);
varying vec3 world_pos;
varying vec3 world_n;
varying flat float kind;
varying flat float foot;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	kind = UV.x < BLOCK_TAG + 0.5 ? BLOCK_TAG - UV.x : 4.0;
	foot = UV.y;
}

void fragment() {
	vec3 n = normalize(world_n);
	vec3 col = srgb_to_linear(COLOR.rgb);
	float dither = block_dither(FRAGCOORD.xy);
	float fade = ghost_fade(VERTEX.xy, world_pos.xz);
	if (dither < fade * 1.2 - ghost_keep) {   // the middle of the hole is clear: a dot is five pixels of the screen here
		discard;
	}
	float near = length(VERTEX.xy - car_view.xy);
	if (VERTEX.z > car_view.z + 1.0 && near < fade_radius && dither < smoothstep(fade_radius, fade_radius * 0.5, near)) {
		discard;
	}
	if (tunnel_cut.z > 0.0 && tunnel_test(world_pos).x < 0.0 && world_pos.y > tunnel_cut.w - 1.0) {
		discard;
	}
	vec3 inside = world_pos - n * 0.05;
	vec3 glow = vec3(0.0);
	float wall = step(abs(n.y), 0.5);
	if (kind < 3.5) {
		col *= block_edge(wall < 0.5 ? world_pos.xz : vec2(abs(n.x) > 0.5 ? world_pos.z : world_pos.x, world_pos.y));
	}
	col *= block_grain(floor(inside / TEXEL), 0.12) * (1.0 + 0.07 * (block_hash(floor(inside * vec3(0.5, 1.0, 0.5)) + 7.0) - 0.5));
	if (kind > 0.5 && kind < 3.5) {
		float u = floor(abs(n.x) > 0.5 ? world_pos.z : world_pos.x);
		float h = world_pos.y - foot - 1.0;
		float row = floor(h);
		float story;
		float pane;
		float wide = 1.0;
		if (kind < 1.5) {
			// a house: a window in every other block, two blocks high, a floor each three
			story = floor(row / 3.0);
			float up = row - story * 3.0;
			pane = step(0.5, mod(u, 2.0)) * step(0.5, up);
			if (h < 3.0) {
				// the street floor: shop windows with a post every fourth block
				pane = step(0.5, mod(u, 4.0)) * step(0.5, h) * step(h, 2.5);
				wide = 4.0;
			}
			col *= up < 0.5 ? 0.93 : 1.0;
		} else if (kind < 2.5) {
			// an office: glass with a frame every fourth block both ways
			story = floor(row / 4.0);
			pane = step(0.5, mod(u, 4.0)) * step(0.5, row - story * 4.0);
			wide = 4.0;
		} else {
			// a landmark's stone: slits between piers
			story = floor(row / 5.0);
			pane = step(2.5, mod(u, 4.0)) * step(0.5, row - story * 5.0);
		}
		pane *= step(0.0, h);
		vec3 room = vec3(floor(u / wide), story, floor(foot) + abs(n.x) * 40.0 + floor(dot(inside.xz, abs(n.xz)) * 0.5));
		float pick = block_hash(room);
		vec3 glass = PANE * (0.7 + 0.9 * pick) * (0.25 + 0.75 * daylight);
		if (kind > 1.5 && kind < 2.5) {
			// each pane its own blue, paler towards the top, with a bright corner
			float shine = step(0.72, block_hash(floor(inside / TEXEL) + 3.0));
			glass = mix(GLASS_LOW, GLASS_HIGH, clamp(h / 60.0, 0.0, 0.7) + 0.3 * pick);
			// half of it the building's own colour, so a grey tower is not a blue one
			glass = mix(glass, col * 0.8, 0.45) * (1.0 + 0.3 * shine) * (0.12 + 0.88 * daylight);
		}
		float share = h < 3.0 && kind < 1.5 ? night_share.z : (kind < 1.5 ? night_share.x : night_share.y);
		float lit = pane * step(pick, share * 0.8) * lights_on;
		col = mix(col, glass, pane);
		glow = mix(LIT_WARM, LIT_PALE, step(0.6, fract(pick * 17.0))) * lit * (h < 3.0 ? 1.1 : 0.85);
	}
	if (snow_cover > 0.001 && n.y > 0.35) {
		col = mix(col, SNOW * 0.92 * block_grain(floor(inside / TEXEL), 0.07),
				step(block_hash(floor(inside / 1.0) + 11.0), snow_cover * 1.5));
	}
	vec3 lit_col = col * block_light(n) * (wall < 0.5 ? mix(0.7, 1.0, daylight) : 1.0);
	if (lights_on > 0.001) {
		float low = 1.0 - smoothstep(0.5, 12.0, world_pos.y - foot - 1.0);
		if (wall > 0.5 && low > 0.0) {
			glow += col * lamp_light(world_pos.xz + n.xz * 1.2) * low * 1.6 * lights_on;
		}
		glow += col * night_sky * 1.2 * (1.0 - daylight) * wall;
	}
	if (!FRONT_FACING && kind < 3.5 && ghost_region(VERTEX.xy) > 0.01) {
		lit_col = srgb_to_linear(mix(vec3(0.15, 0.15, 0.24), vec3(0.3, 0.31, 0.34), daylight));
		glow = vec3(0.0);
	}
	ALBEDO = lit_col + glow * (1.0 - fade);
}
