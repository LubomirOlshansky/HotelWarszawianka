// The Blocks level's own light and grain (tiers.gd `blocks`; docs/design/blocks-level.md). Unlit
// materials: the sun, the moon and the sky's fill come in as three globals (time_of_day.gd), so a
// weak phone runs none of the engine's light code per pixel and old Adrenos have little to link.

// The sun's (at night the moon's) light and the sky's fill, linear; the way to the sun.
global uniform vec3 block_sun;
global uniform vec3 block_sun_dir;
global uniform vec3 block_ambient;

// The side of a texel of the blocks' pattern, metres.
const float TEXEL = 0.5;

// The blocks' grid is turned to the streets of the centre: block_city.gd TURN's cosine and sine.
const vec2 GRID = vec2(0.943801, -0.330514);

// The orthographic picture uses the original palette. Select the street values without another branch.
#define BLOCK_LOOK(above, street) mix((above), (street), 1.0 - PROJECTION_MATRIX[3].w)

vec2 to_grid(vec2 xz) {
	return vec2(dot(xz, GRID), dot(xz, vec2(-GRID.y, GRID.x)));
}

vec2 from_grid(vec2 g) {
	return vec2(g.x * GRID.x - g.y * GRID.y, g.x * GRID.y + g.y * GRID.x);
}

// 1 where a texel is at least two pixels of the picture, 0 where it is under one and a pattern of texels
// would only flicker (from the air). `metres` a pixel.
float block_near(float metres) {
	return 1.0 - smoothstep(0.3, 0.65, metres);
}

// A face's light: the sun by its angle, and a fixed step between the two pairs of sides, so a
// corner reads even where the sun hits both alike.
vec3 block_light(vec3 n, float face_difference) {
	return (block_ambient + block_sun * max(dot(n, block_sun_dir), 0.0)) * (1.0 - face_difference * abs(dot(n.xz, GRID)));
}

// 1, less along two edges of every 2 m cube: what says "blocks" on a big wall. `at` in metres along the face.
float block_edge(vec2 at, float edge) {
	vec2 in_cube = floor(mod(at, 2.0) / TEXEL);
	return min(in_cube.x, in_cube.y) < 0.5 ? edge : 1.0;
}

// The wet and the white: snow stays a step under the lane paint.
const vec3 SNOW = vec3(0.64, 0.70, 0.78);

// A cheap random number of a cell (0..1).
float block_hash(vec3 c) {
	c = fract(c * vec3(0.1031, 0.1130, 0.0973));
	c += dot(c, c.yzx + 33.33);
	return fract((c.x + c.y) * c.z);
}

// Four flat shades round 1, `depth` apart in all.
float block_grain(vec3 cell, float depth) {
	return 1.0 + (floor(block_hash(cell) * 4.0) / 3.0 - 0.55) * depth;
}

// Blocks use large dots. Clear all of them in the core of the cutaway, including on storefronts.
#define BLOCK_GHOST_THRESHOLD(fade, keep) ((fade) * 1.2 - (keep))

// The 4 x 4 Bayer step worked out, no table (an old Adreno draws nothing with one indexed per pixel).
float block_dither(vec2 frag) {
	ivec2 p = ivec2(frag) % 4;
	ivec2 b1 = p % 2;
	ivec2 b2 = (p / 2) % 2;
	return (float(4 * ((b1.x ^ b1.y) * 2 + b1.y) + (b2.x ^ b2.y) * 2 + b2.y) + 0.5) / 16.0;
}
