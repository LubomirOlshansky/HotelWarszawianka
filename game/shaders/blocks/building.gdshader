shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// The Blocks level's buildings (block_city.gd's meshes; UV.x = BLOCK_TAG - kind, UV.y the wall's
// foot, COLOR.a its height over that in 510 m), and any other mesh with the buildings' material in its
// plain colours. Windows sit in the middle of each block, lit at night like lamps in a wall.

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
const vec3 STREET_PANE = vec3(0.060, 0.105, 0.155);
const vec3 GLASS_LOW = vec3(0.10, 0.24, 0.36);
const vec3 GLASS_HIGH = vec3(0.22, 0.38, 0.50);
const vec3 LIT_WARM = vec3(1.0, 0.62, 0.20);
const vec3 LIT_PALE = vec3(1.0, 0.86, 0.56);
varying vec3 world_pos;
varying vec3 grid_pos;               // the same point and normal in the blocks' grid
varying vec3 grid_n;
varying vec3 world_n;
varying flat float kind;
varying flat float foot;

// A contact wire (map_builder.gd `_wire`) is a strip wide enough to show from above; its UV carries each corner's
// way to the middle. A street lens gets it tilted, so that it has a thickness from the side too, and never thinner than
// THIN_PIXELS (a thinner line is drawn as a row of dashes). It narrows from THIN_NEAR.y metres and is gone at THIN_NEAR.x
// (never a beam over the car, nor a cable cut off in the air where the lens begins to see), and at THIN_FAR.y.
// `pixel`: metres a pixel covers there. `gone`: no shadow, which was a chain of stains on the road.
const vec2 THIN_NEAR = vec2(12.0, 18.0);
const vec2 THIN_FAR = vec2(150.0, 220.0);
const float THIN_PIXELS = 1.3;
vec3 thin_wire(vec3 at, vec2 uv, float away, float pixel, float lens, float gone) {
	vec2 off = (uv + vec2(20.0, 9000.0)) * 0.01;
	float wide = clamp((away - THIN_NEAR.x) / (THIN_NEAR.y - THIN_NEAR.x), 0.0, 1.0) * clamp((THIN_FAR.y - away) / (THIN_FAR.y - THIN_FAR.x), 0.0, 1.0);
	wide *= max(1.0, THIN_PIXELS * pixel / max(length(off), 0.001));
	at.xz -= off * max((1.0 - wide) * lens, gone);
	at.y += 0.5 * sign(off.x + 0.37 * off.y) * length(off) * wide * lens * (1.0 - gone);
	return at;
}

void vertex() {
	if (UV.y < -8000.0) {
		float away = distance((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, CAMERA_POSITION_WORLD);
		VERTEX = thin_wire(VERTEX, UV, away, 2.0 * away / (VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1].y)), 1.0 - PROJECTION_MATRIX[3].w, 0.0);
	}
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	grid_pos = vec3(to_grid(world_pos.xz), world_pos.y).xzy;
	grid_n = vec3(to_grid(world_n.xz), world_n.y).xzy;
	kind = UV.x < BLOCK_TAG + 0.5 ? BLOCK_TAG - UV.x : 4.0;
	foot = UV.y;
}

void fragment() {
	vec3 n = normalize(world_n);
	vec3 col = srgb_to_linear(COLOR.rgb);
	float dither = block_dither(FRAGCOORD.xy);
	float fade = ghost_fade(VERTEX.xy, world_pos.xz);
	if (dither < BLOCK_GHOST_THRESHOLD(fade, ghost_keep)) {
		discard;
	}
	float close = length(VERTEX.xy - car_view.xy);
	if (VERTEX.z > car_view.z + 1.0 && close < fade_radius && dither < smoothstep(fade_radius, fade_radius * 0.5, close)) {
		discard;
	}
	// inside the hole: no backs of walls, and no block a step proud of its house round the car
	if (kind < 3.5 && block_wall_ghost(VERTEX.xy, world_pos.xz, n.y, !FRONT_FACING, dither)) {
		discard;
	}
	if (tunnel_cut.z > 0.0 && tunnel_test(world_pos).x < 0.0 && world_pos.y > tunnel_cut.w - 1.0) {
		discard;
	}
	vec3 gn = normalize(grid_n);
	vec3 inside = grid_pos - gn * 0.05;
	vec3 glow = vec3(0.0);
	float wall = step(abs(n.y), 0.5);
	float along = abs(gn.x) > 0.5 ? grid_pos.z : grid_pos.x;
	vec3 pixel = fwidth(world_pos);
	float metres = max(pixel.x, max(pixel.y, pixel.z));
	float near = block_near(metres);
	if (kind < 0.5 || (kind < 3.5 && wall < 0.5)) {
		col *= mix(1.0, block_edge(wall < 0.5 ? grid_pos.xz : vec2(along, world_pos.y), BLOCK_LOOK(0.88, 0.92)), near);
	}
	col *= block_grain(floor(inside / TEXEL), 0.10 * near);
	if (kind > 0.5 && kind < 3.5) {
		// From the air every second window, twice as big: the pattern stays wider than a pixel.
		float zoom = metres > 0.65 ? 2.0 : 1.0;
		float h = world_pos.y - foot;
		float tall = COLOR.a * 510.0;
		float bay = floor(along / (2.0 * zoom));
		float u = floor((along - bay * 2.0 * zoom) / (TEXEL * zoom));   // 0 to 3 across a block
		float story_high = (kind < 1.5 ? 3.0 : (kind < 2.5 ? 4.0 : 5.0)) * zoom;
		float story = floor(h / story_high);
		float up = floor((h - story * story_high) / (TEXEL * zoom));      // texels over the storey's floor
		float street = kind < 1.5 && h < 3.0 && tall > 5.0 ? 1.0 : 0.0;
		float middle = step(0.5, u) * step(u, 2.5);
		float pane;
		if (kind < 1.5) {
			// a house: a window in the middle of each block, a pale sill under it
			pane = middle * step(1.5, up) * step(up, 4.5);
			col *= 1.0 + 0.22 * middle * (up > 0.5 && up < 1.5 ? 1.0 : 0.0) * near;
			col *= 1.0 + 0.10 * (up > 4.5 ? 1.0 : 0.0) * near;
			if (street > 0.5) {
				// the street floor: every second stretch of 12 m a shop under one awning
				float shop = block_hash(vec3(floor(along / 12.0), floor(foot), 5.0 + floor(dot(inside.xz, abs(gn.xz)) / 8.0)));
				up = floor(h / TEXEL);
				pane = middle * step(1.5, up) * step(up, 4.5);
				if (shop > 0.45) {
					pane = step(0.5, u) * step(0.5, up) * step(up, 3.5);
					if (up > 3.5 && up < 4.5) {
						// no table: an old Adreno draws nothing with one indexed per pixel
						col = (shop < 0.58 ? vec3(0.42, 0.07, 0.05) : (shop < 0.72 ? vec3(0.05, 0.22, 0.12)
								: (shop < 0.86 ? vec3(0.62, 0.36, 0.06) : vec3(0.07, 0.14, 0.32)))) * (mod(u, 2.0) < 0.5 ? 1.0 : 1.25);
					}
				}
			}
		} else if (kind < 2.5) {
			// an office: a pane a block, a light frame round it
			pane = step(0.5, u) * step(0.5, up);
			col = mix(col, vec3(dot(col, vec3(0.33))) + 0.10, 0.6);
		} else {
			// a landmark's stone: a tall window with a bar across it and a pale sill, between piers
			pane = middle * step(1.5, up) * step(up, 8.5) * (up > 5.5 && up < 6.5 ? 0.0 : 1.0);
			col *= 1.0 + 0.22 * middle * (up > 0.5 && up < 1.5 ? 1.0 : 0.0) * near;
		}
		float under = tall - h;
		if (kind < 1.5 || kind > 2.5) {
			// a cornice and a plinth: a wall has a top and a foot
			if (under < 1.0 && tall > 3.0) {
				pane = 0.0;
				col *= under < 0.5 ? 1.22 : 0.9;
			}
			col *= h < 0.5 ? 0.78 : 1.0;
		}
		pane *= step(0.0, h);
		vec3 room = vec3(bay, story, floor(foot) + abs(gn.x) * 40.0 + floor(dot(inside.xz, abs(gn.xz)) * 0.5));
		float pick = block_hash(room);
		vec3 glass = BLOCK_LOOK(PANE, STREET_PANE) * (0.8 + 0.8 * pick) * (0.25 + 0.75 * daylight);
		if (kind > 1.5 && kind < 2.5) {
			// each pane its own blue, paler towards the top, one glint in its corner
			glass = mix(GLASS_LOW, GLASS_HIGH, clamp(h / 60.0, 0.0, 0.7) + 0.3 * pick);
			glass = mix(glass, srgb_to_linear(COLOR.rgb) * 0.8, 0.4) * (0.12 + 0.88 * daylight);
			glass *= 1.0 + 0.5 * near * (pick > 0.5 && u + up > 7.5 && u + up < 8.5 ? 1.0 : 0.0);
		}
		float share = street > 0.5 ? night_share.z : (kind < 1.5 ? night_share.x : night_share.y);
		float lit = pane * step(pick, share * 0.8) * lights_on;
		col = mix(col, glass, pane);
		glow = mix(LIT_WARM, LIT_PALE, step(0.6, fract(pick * 17.0))) * lit * (street > 0.5 ? 1.1 : 0.85);
	}
	if (snow_cover > 0.001 && n.y > 0.35) {
		col = mix(col, SNOW * 0.92 * block_grain(floor(inside / TEXEL), 0.07 * near),
				step(block_hash(floor(inside / 2.0) + 11.0), snow_cover * 1.1));
	}
	vec3 lit_col = col * block_light(n, BLOCK_LOOK(0.14, 0.20)) * (wall < 0.5 ? mix(0.7, 1.0, daylight) : 1.0);
	if (lights_on > 0.001) {
		float low = 1.0 - smoothstep(0.5, 12.0, world_pos.y - foot - 1.0);
		if (wall > 0.5 && low > 0.0) {
			glow += col * lamp_light(world_pos.xz + n.xz * 1.2) * low * 1.6 * lights_on;
		}
		glow += col * night_sky * 1.2 * (1.0 - daylight) * wall;
	}
	ALBEDO = lit_col + glow * (1.0 - fade);
}
