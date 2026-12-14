// Loop 3d-2b: the baked maps per sector (scripts/city_maps.gd). The AO (tools/bake_ao.py), the
// street-lamp light (tools/bake_lights.py) and the surface map (tools/bake_water.py) are no longer
// one texture each over the whole map: each loaded sector's slice sits in a layer of an array,
// and a table of one texel per sector says which layer (+ 1; 0 = not loaded). A slice holds the
// whole map's texels at the same places, CITY_MARGIN round the sector, so reading it at a point
// is what reading the whole map was; two sectors meet without a seam. Where no sector is loaded
// the maps read empty: no shade, no lamp light, nothing that reflects.

#ifndef CITY_MAPS_INC
#define CITY_MAPS_INC

global uniform sampler2DArray city_ao : filter_linear, repeat_disable;
global uniform sampler2DArray city_light : filter_linear, repeat_disable;
global uniform sampler2DArray city_surface : filter_linear, repeat_disable;
global uniform sampler2D city_slots : filter_nearest, repeat_disable;
// The table's first sector (i, j) and its size in sectors.
global uniform vec4 city_slots_grid;
// The AO and light maps' grid: x0, z0, metres a texel, a slice's texels a side; the surface map's.
global uniform vec4 city_fine_map;
global uniform vec4 city_surface_map;

const float CITY_SECTOR = 512.0;
const float CITY_MARGIN = 2.0;

// The layer holding the sector under xz, -1 when none is loaded.
float city_slot(vec2 xz) {
	vec2 cell = floor(xz / CITY_SECTOR) - city_slots_grid.xy;
	if (cell.x < 0.0 || cell.y < 0.0 || cell.x >= city_slots_grid.z || cell.y >= city_slots_grid.w) {
		return -1.0;
	}
	return floor(texelFetch(city_slots, ivec2(cell), 0).r * 255.0 + 0.5) - 1.0;
}

// Where xz falls in its sector's slice of a map with the grid `map`.
vec2 city_slice_uv(vec2 xz, vec4 map) {
	vec2 start = floor((floor(xz / CITY_SECTOR) * CITY_SECTOR - map.xy) / map.z) - CITY_MARGIN;
	return ((xz - map.xy) / map.z - start) / map.w;
}

// The AO map at xz: RG building and small-object shade, BA bare-ground green and asphalt.
vec4 city_ao_at(vec2 xz) {
	float slot = city_slot(xz);
	if (slot < 0.0) {
		return vec4(1.0, 1.0, 0.0, 0.0);
	}
	return texture(city_ao, vec3(city_slice_uv(xz, city_fine_map), slot));
}

// The lamp-light map at xz: red sodium, green LED (160/255 = one lamp's full brightness).
vec2 city_light_at(vec2 xz) {
	float slot = city_slot(xz);
	if (slot < 0.0) {
		return vec2(0.0);
	}
	return texture(city_light, vec3(city_slice_uv(xz, city_fine_map), slot)).rg;
}

// The surface map at xz (tools/bake_water.py: shore distance, flow, what reflects, deck height).
// Reel branch only (time-weather reel, F 14 Dec): extra standing water along the Aleje from the
// museum to Smolna 23, so the lit fronts mirror in the road. 0 = off (the game never sets it).
global uniform float reel_puddle;

float reel_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float reel_vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(reel_hash(i), reel_hash(i + vec2(1.0, 0.0)), u.x),
			mix(reel_hash(i + vec2(0.0, 1.0)), reel_hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

vec4 city_surface_at(vec2 xz) {
	float slot = city_slot(xz);
	if (slot < 0.0) {
		return vec4(0.0);
	}
	vec4 s = texture(city_surface, vec3(city_slice_uv(xz, city_surface_map), slot));
	if (reel_puddle > 0.0 && xz.x > -175.0 && xz.x < 60.0) {
		float zc = 139.5 + (75.0 - xz.x) * 0.339;
		if (abs(xz.y - zc) < 17.0) {
			float n = reel_vnoise(xz * 0.16 + 5.1) * 0.65 + reel_vnoise(xz * 0.55 + 2.3) * 0.35;
			// In front of SOGO (x -100..-30, its side of the road) the water lies wider, so the
			// club's violet glass shows in it (F 14 Dec).
			float sogo = step(-100.0, xz.x) * step(xz.x, -30.0) * step(xz.y, zc + 2.0);
			float lo = mix(0.52, 0.36, sogo);
			s.g = max(s.g, smoothstep(lo, lo + 0.08, n) * 0.95 * reel_puddle);
		}
	}
	return s;
}

// ADR-0036: the rain's standing water on dry land (bake_water.py, the G byte on road and paving
// with no deck over it, clear of water): 0..1 at this surface sample for the street's wetness.
// The deepest water (a kerb's gutter, a dip) shows first and stays longest as the street dries.
// Exactly 0 where G holds none, on water (R), under or near a deck (A) and off road and paving (B).
float city_standing_water(vec4 surf, float wet) {
	float t = mix(0.8, 0.36, smoothstep(0.25, 0.9, wet));
	float land = step(surf.r, 0.0) * step(surf.a, 0.0) * step(0.2, surf.b) * step(surf.b, 0.6);
	return smoothstep(t - 0.06, t + 0.06, surf.g) * smoothstep(0.25, 0.4, wet) * land * step(0.004, surf.g);
}

#endif
