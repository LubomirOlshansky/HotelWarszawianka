shader_type spatial;
render_mode cull_disabled;
// The filmed Bolonez (film_car.gd, --film-car): videos only, never on a player's phone. One smooth
// shell whose panel gaps, windows, lamps and grille are drawn here from outlines measured in
// metres on the car (CUSTOM0 = the point before the nose and tail are raked), so an edge stays sharp with the
// camera a metre away. The paint keeps the game car's colour and its night glow (actor.gdshader
// part 8) and gains a wet clear coat: the real lamps of the street (the baked lamp map) slide over
// it as the car drives. Behind the glass a small ray march draws the seats, the dash and a driver.
//
// UV.x is the part (film_car.gd PART_*), UV.y its gloss; COLOR its colour (sRGB).

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"

global uniform float rain;
uniform vec3 paint : source_color = vec3(0.69, 0.125, 0.11);
uniform float paint_glow = 1.0;
// 1 in the turntable, which has no city: a row of lamps every 16 m instead of the baked map.
uniform float studio = 0.0;
// Water on the car: 0 follows the weather, above 0 forces it.
uniform float wet_min = 0.0;
// The wipers: seconds into their sweep, and whether they run (film_car.gd pose_wipers).
uniform float wipe_t = 0.0;
uniform float wiping = 0.0;
// Dark film on every window, 0 none (--film-tint, film_car.gd): the share of light it stops.
uniform float film_tint = 0.0;
uniform float lamps_on = 1.0;
// The lamps burn when the city's do.
#define LAMPS (lamps_on * max(lights_on, studio))
uniform float brake = 0.0;
// The angle (radians) a wheel turns while the shutter is open.
instance uniform float spin_blur = 0.0;
// How far the wheel has turned: what does not turn with it (the caliper) counts back.
instance uniform float spin_angle = 0.0;

varying vec3 rest;
varying vec3 wpos;
varying vec3 wnrm;
varying vec3 mnrm;
varying vec3 mview;
varying float part_id;
varying float gloss;
varying vec3 tint;

const int P_BODY = 0;
const int P_PLASTIC = 1;
const int P_TYRE = 2;
const int P_RIM = 3;
const int P_CHROME = 4;
const int P_SOLID = 5;
const int P_FOG = 6;
const int P_MIRROR = 7;

void vertex() {
	rest = CUSTOM0.xyz;
	part_id = UV.x;
	gloss = UV.y;
	tint = srgb_to_linear(COLOR.rgb);
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = mat3(MODEL_MATRIX) * NORMAL;
	mnrm = NORMAL;
	mview = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - VERTEX;
	if (PROJECTION_MATRIX[3][3] > 0.5) {
		// An orthographic camera (the game's own view) looks along one direction everywhere.
		mview = inverse(mat3(MODEL_MATRIX)) * INV_VIEW_MATRIX[2].xyz;
	}
}

// ---- outlines (metres; side view = (z, y), front and rear = (|x|, y), from above = (|x|, z)) ----

float seg(vec2 p, vec2 a, vec2 b) {
	vec2 e = b - a;
	vec2 w = p - a;
	return length(w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0));
}

float rrect(vec2 p, vec2 c, vec2 h, float r) {
	vec2 q = abs(p - c) - h + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

const vec2 FRONT_WIN[6] = vec2[](vec2(-0.76, 0.945), vec2(0.092, 0.945), vec2(0.108, 1.335), vec2(-0.285, 1.33), vec2(-0.37, 1.30), vec2(-0.765, 0.99));
const vec2 REAR_WIN[6] = vec2[](vec2(0.206, 0.945), vec2(1.04, 0.945), vec2(1.028, 1.0), vec2(0.80, 1.315), vec2(0.70, 1.333), vec2(0.222, 1.337));
const vec2 QUARTER[7] = vec2[](vec2(1.165, 0.95), vec2(1.47, 0.95), vec2(1.515, 0.97), vec2(1.51, 1.01), vec2(1.46, 1.045), vec2(1.02, 1.285), vec2(0.925, 1.305));
const vec2 HEAD[11] = vec2[](vec2(0.352, 0.600), vec2(0.90, 0.600), vec2(0.90, 0.780), vec2(0.56, 0.781), vec2(0.52, 0.777), vec2(0.485, 0.766), vec2(0.455, 0.749), vec2(0.430, 0.726), vec2(0.408, 0.698), vec2(0.388, 0.666), vec2(0.370, 0.634));
const vec2 GRILLE[4] = vec2[](vec2(-0.05, 0.612), vec2(0.335, 0.612), vec2(0.405, 0.752), vec2(-0.05, 0.758));
const vec2 TAIL[7] = vec2[](vec2(0.527, 0.588), vec2(0.90, 0.588), vec2(0.90, 0.832), vec2(0.622, 0.832), vec2(0.602, 0.829), vec2(0.588, 0.820), vec2(0.579, 0.806));

#define POLY(NAME, COUNT, ARR) \
float NAME(vec2 p) { \
	float d = dot(p - ARR[0], p - ARR[0]); \
	float s = 1.0; \
	for (int i = 0, j = COUNT - 1; i < COUNT; j = i, i++) { \
		vec2 e = ARR[j] - ARR[i]; \
		vec2 w = p - ARR[i]; \
		vec2 b = w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0); \
		d = min(d, dot(b, b)); \
		bvec3 c = bvec3(p.y >= ARR[i].y, p.y < ARR[j].y, e.x * w.y > e.y * w.x); \
		if (all(c) || all(not(c))) { s = -s; } \
	} \
	return s * sqrt(d); \
}

POLY(sd_front_win, 6, FRONT_WIN)
POLY(sd_rear_win, 6, REAR_WIN)
POLY(sd_quarter, 7, QUARTER)
POLY(sd_head, 11, HEAD)
POLY(sd_grille, 4, GRILLE)
POLY(sd_tail, 7, TAIL)

const float AXLE_Y = 0.295;
const float AXLE_F = -1.349;
const float AXLE_R = 1.16;
const float ARCH = 0.352;

float sd_arch(vec2 p) {
	float z = p.x < 0.0 ? AXLE_F : AXLE_R;
	vec2 q = vec2(p.x - z, max(p.y - AXLE_Y, 0.0));
	return length(q) - ARCH;
}

// How far in from the glass line's lean the top surfaces end at height y.
float top_edge(float y) {
	return 0.763 - (y - 0.909) * 0.31;
}

float sd_screens(vec3 p) {
	float side = abs(p.x) - top_edge(p.y) + 0.066;
	float front = max(max(-(p.z + 0.880), p.z + 0.432) * 1.27, side);
	float rear = max(max(-(p.z - 1.185), p.z - 1.765) * 1.12, side);
	return min(front, rear);
}

// Distance to the nearest panel gap.
float sd_gaps(vec3 p) {
	vec2 s = p.zy;
	float ax = abs(p.x);
	float d = 1.0;
	if (ax > top_edge(p.y) - 0.055 && ax > 0.55 && abs(p.z) < 2.0) {
		// Doors.
		d = min(d, seg(s, vec2(-0.835, 0.335), vec2(-0.85, 0.55)));
		d = min(d, seg(s, vec2(-0.85, 0.55), vec2(-0.835, 0.70)));
		d = min(d, seg(s, vec2(-0.835, 0.70), vec2(-0.815, 0.93)));
		d = min(d, seg(s, vec2(-0.815, 0.93), vec2(-0.795, 1.005)));
		d = min(d, seg(s, vec2(-0.795, 1.005), vec2(-0.36, 1.335)));
		d = min(d, seg(s, vec2(-0.36, 1.335), vec2(-0.28, 1.362)));
		d = min(d, seg(s, vec2(-0.28, 1.362), vec2(0.80, 1.352)));
		d = min(d, seg(s, vec2(0.145, 0.335), vec2(0.152, 0.92)));
		d = min(d, seg(s, vec2(0.152, 0.92), vec2(0.166, 1.36)));
		d = min(d, seg(s, vec2(0.80, 1.352), vec2(1.085, 0.985)));
		d = min(d, seg(s, vec2(1.085, 0.985), vec2(1.092, 0.90)));
		d = min(d, seg(s, vec2(1.092, 0.90), vec2(1.075, 0.745)));
		d = min(d, seg(s, vec2(1.075, 0.745), vec2(1.02, 0.672)));
		d = min(d, seg(s, vec2(1.02, 0.672), vec2(0.86, 0.55)));
		d = min(d, seg(s, vec2(0.86, 0.55), vec2(0.775, 0.335)));
		d = min(d, seg(s, vec2(-0.835, 0.335), vec2(0.775, 0.335)));
		if (p.x < 0.0) {
			d = min(d, abs(rrect(s, vec2(1.745, 0.705), vec2(0.078, 0.052), 0.012)));
		}
	}
	// Bonnet: its two sides, the cowl, and the nose just above the lamps.
	if (p.z < -0.9 && p.y > 0.77) {
		float bx = 0.716 + (p.z + 2.07) * 0.026;
		d = min(d, seg(vec2(ax, p.z), vec2(bx - 0.012, -2.065), vec2(bx, -1.93)));
		d = min(d, max(abs(ax - bx), max(p.z + 1.03, -1.93 - p.z)));
	}
	if (p.z < -2.0) {
		d = min(d, max(abs(p.y - 0.792), ax - 0.712));
	}
	// The hatch.
	if (p.z > 1.0 && p.y > 0.86) {
		float hx = top_edge(p.y) - 0.022;
		d = min(d, max(abs(ax - hx), 1.105 - p.z));
		d = min(d, max(abs(p.z - 1.105), ax - hx));
	}
	if (p.z > 2.0) {
		d = min(d, seg(vec2(ax, p.y), vec2(0.735, 0.90), vec2(0.735, 0.846)));
		d = min(d, seg(vec2(ax, p.y), vec2(0.735, 0.846), vec2(0.60, 0.846)));
		d = min(d, seg(vec2(ax, p.y), vec2(0.60, 0.846), vec2(0.563, 0.82)));
		d = min(d, seg(vec2(ax, p.y), vec2(0.563, 0.82), vec2(0.512, 0.578)));
		d = min(d, seg(vec2(ax, p.y), vec2(0.512, 0.578), vec2(0.0, 0.578)));
	}
	return d;
}

// ---- light around the car ----

vec3 lamps_at(vec2 xz) {
	if (studio > 0.5) {
		vec2 q = vec2(abs(xz.x) - 5.5, mod(xz.y + 3.0, 16.0) - 8.0);
		return STREET_WARM * exp(-dot(q, q) / 14.0);
	}
	return lamp_light(xz);
}

// What a ray from the car sees: the street lamps 7.5 m up where the lamp map has them, lit
// windows on the walls 13 m away, the wet road, the night sky.
vec3 surroundings(vec3 at, vec3 r, float rough) {
	vec3 sky = mix(glass_sky_bottom, glass_sky_top, clamp(r.y * 1.4, 0.0, 1.0));
	if (studio > 0.5) {
		sky = mix(vec3(0.045, 0.03, 0.09), vec3(0.008, 0.01, 0.035), clamp(r.y * 1.4, 0.0, 1.0));
	}
	if (lights_on < 0.02 && studio < 0.5) {
		return r.y > 0.0 ? sky : vec3(0.10);
	}
	float on = max(lights_on, studio);
	if (studio < 0.5) {
		// The city's glass sky is tuned for flat windows; on a curved screen at 3 m it is milk.
		sky *= mix(1.0, 0.30, lights_on);
	}
	vec3 c = sky;
	if (r.y > 0.03) {
		float t = (7.5 - at.y) / r.y;
		vec2 h = at.xz + r.xz * min(t, 70.0);
		vec3 l = lamps_at(h);
		// The map holds 12 m pools that run together; the lamp itself is where it stands above the
		// ground 4 m around it. Without this a whole screen mirrors one flat pool: milk.
		float s = max(l.r, l.b);
		vec3 round_it = 0.25 * (lamps_at(h + vec2(4.0, 0.0)) + lamps_at(h - vec2(4.0, 0.0)) + lamps_at(h + vec2(0.0, 4.0)) + lamps_at(h - vec2(0.0, 4.0)));
		float peak = smoothstep(mix(0.10, 0.0, rough), mix(0.24, 0.40, rough), s - max(round_it.r, round_it.b));
		float core = peak * mix(3.4, 1.6, min(rough * 3.0, 1.0)) + 0.10 * min(s, 1.0);
		c += l * core * on * exp(-t * 0.028) * smoothstep(0.03, 0.12, r.y);
	}
	float flat_len = length(r.xz) + 1e-4;
	// Walls: windows that stay put in the city, so they slide along the flank.
	vec2 dir = r.xz / flat_len;
	float wt = 13.0 / flat_len;
	vec3 w = at + r * min(wt, 80.0);
	if (w.y > 0.0 && w.y < 19.0) {
		float along = abs(dir.x) > abs(dir.y) ? w.z : w.x;
		vec2 cell = vec2(along / 2.8, w.y / 3.2);
		vec2 id = floor(cell);
		vec2 f = abs(fract(cell) - 0.5);
		float lit = step(0.72, hash12(id));
		float soft = mix(0.05, 0.4, rough);
		float pane = (1.0 - smoothstep(0.26 - soft, 0.26 + soft, f.x)) * (1.0 - smoothstep(0.3 - soft, 0.3 + soft, f.y));
		vec3 warm = mix(vec3(1.0, 0.66, 0.34), vec3(0.75, 0.85, 1.0), step(0.8, hash12(id + 31.7)));
		if (id.y < 1.0) {
			// Shop fronts along the pavement: a long bright band.
			lit = step(0.45, hash12(id + 5.1));
			warm *= 0.9;
		}
		// Curtains, shelves: no pane is one flat colour.
		warm *= 0.35 + 0.65 * value_noise(vec2(along * 2.1, w.y * 1.4));
		vec3 wall = vec3(0.02, 0.018, 0.03) + 0.10 * lamps_at(w.xz);
		c = mix(c, wall + warm * lit * pane * 0.8, on * smoothstep(19.0, 15.0, w.y));
	}
	if (r.y < 0.0) {
		vec2 h = at.xz + r.xz * min(at.y / max(-r.y, 0.02), 40.0);
		vec3 road = vec3(0.012, 0.013, 0.02) + lamps_at(h) * 0.11 * on;
		c = mix(c, road, smoothstep(0.0, -0.06, r.y));
	}
	return c;
}

// ---- water ----

float hash1(vec2 p) {
	return hash12(p);
}

// One layer of drops on a plane: xy the slope, z how much of the pixel is water.
vec3 drops(vec2 p, float cell, float amount, float t) {
	float px = max(fwidth(p.x), fwidth(p.y)) / cell;
	float fade = 1.0 - smoothstep(0.08, 0.22, px);
	if (fade <= 0.0) {
		return vec3(0.0);
	}
	vec2 g = p / cell;
	vec2 id = floor(g);
	float life = fract(t * 0.11 * (0.5 + hash1(id + 3.3)) + hash1(id + 9.1));
	float gen = floor(t * 0.11 * (0.5 + hash1(id + 3.3)) + hash1(id + 9.1));
	vec2 rnd = vec2(hash1(id + gen * 7.7), hash1(id * 1.7 + gen * 3.1 + 11.0));
	float r = 0.12 + 0.24 * rnd.x * rnd.y;
	vec2 c = vec2(r) + rnd * (1.0 - 2.0 * r);
	vec2 q = fract(g) - c;
	// Never quite round.
	q *= 1.0 + 0.35 * (vec2(rnd.y, rnd.x) - 0.5);
	float d = length(q) / r;
	float here = step(hash1(id + 0.7 + gen), amount) * smoothstep(0.0, 0.05, life) * smoothstep(1.0, 0.93, life);
	float m = (1.0 - smoothstep(1.0 - min(px / r, 0.6), 1.0, d)) * here * fade;
	return vec3(q / r * m, m);
}

// How wet the glass is again since a wiper last crossed it: 0 just wiped, 1 never reached.
// `p` from the pivot, up the glass; `parked` the blade's angle at rest.
float since_wiped(vec2 p, float parked, float arc, float near, float far, float period) {
	float r = length(p);
	float s = (atan(p.y, p.x) - parked) / arc;
	if (r < near || r > far || s < 0.0 || s > 1.0) {
		return 1.0;
	}
	float up = acos(1.0 - 2.0 * s) / 6.2831853 * period;
	float ago = min(mod(wipe_t - up, period), mod(wipe_t + up, period));
	return smoothstep(0.05, 1.6, ago / period) * 0.8;
}

float wiped(vec3 p) {
	if (p.y < 0.93 || wiping < 0.5) {
		return 1.0;
	}
	if (p.z < -0.40) {
		float u = (p.z + 0.915) * 1.274;
		return min(since_wiped(vec2(p.x + 0.56, u), 0.173, 1.45, 0.07, 0.57, 1.35), since_wiped(vec2(p.x - 0.04, u), 0.173, 1.45, 0.07, 0.57, 1.35));
	}
	if (p.z > 1.17) {
		return since_wiped(vec2(p.x + 0.235, (1.835 - p.z) * 1.12), 0.297, 1.75, 0.18, 0.64, 2.1);
	}
	return 1.0;
}

// Drops that run down (v is up): a head and a broken trail.
vec3 runs(vec2 p, float cell, float t, float speed) {
	float px = max(fwidth(p.x), fwidth(p.y)) / cell;
	float fade = 1.0 - smoothstep(0.06, 0.18, px);
	if (fade <= 0.0) {
		return vec3(0.0);
	}
	vec2 g = p / vec2(cell, cell * 9.0);
	float col = floor(g.x);
	float k = hash1(vec2(col, 4.2));
	g.y += t * speed * (0.4 + k) + k * 17.0;
	vec2 id = vec2(col, floor(g.y));
	float r1 = hash1(id + 2.2);
	vec2 q = fract(g) - vec2(0.5 + 0.3 * sin(p.y * 40.0 + k * 20.0) * (r1 - 0.3), 0.12);
	float head = length(q * vec2(1.0, 9.0)) / 0.24;
	float trail = abs(q.x) / (0.12 * (1.0 - clamp(q.y, 0.0, 1.0)));
	float in_trail = step(0.0, q.y) * step(q.y, 0.8) * smoothstep(0.35, 0.6, value_noise(vec2(col * 3.0, p.y / cell * 0.9)));
	float m = max(1.0 - smoothstep(0.7, 1.0, head), (1.0 - smoothstep(0.6, 1.0, trail)) * in_trail * 0.7);
	m *= step(0.62, r1) * fade;
	return vec3(q.x / 0.24 * m, q.y * 6.0 * m * step(head, 1.0), m);
}

// ---- the cabin behind the glass ----

float rbox(vec3 p, vec3 h, float r) {
	vec3 q = abs(p) - h + r;
	return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r;
}

float capsule(vec3 p, vec3 a, vec3 b, float r) {
	vec3 e = b - a;
	vec3 w = p - a;
	return length(w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0)) - r;
}

// x the distance, y what it is: 1 seat, 2 dash, 3 wheel, 4 jacket, 5 skin, 6 hat, 7 the little tree.
vec2 cabin(vec3 p) {
	vec2 o = vec2(1e3, 0.0);
	vec3 s = vec3(abs(p.x) - 0.355, p.y, p.z);
	vec3 b = s - vec3(0.0, 0.80, 0.30);
	b.z -= b.y * 0.28;
	float seat = rbox(b, vec3(0.235, 0.30, 0.065), 0.055);
	// Bolsters and piping.
	seat -= 0.012 * smoothstep(0.12, 0.2, abs(b.x));
	seat = min(seat, rbox(s - vec3(0.0, 1.185, 0.42), vec3(0.125, 0.075, 0.045), 0.04));
	seat = min(seat, capsule(vec3(abs(s.x), s.yz), vec3(0.05, 1.05, 0.38), vec3(0.05, 1.14, 0.41), 0.008));
	seat = min(seat, rbox(p - vec3(0.0, 0.72, 1.06 + (p.y - 0.72) * 0.3), vec3(0.60, 0.26, 0.07), 0.06));
	o = vec2(seat, 1.0);
	float dash = rbox(p - vec3(0.0, 0.83, -0.62), vec3(0.70, 0.105, 0.19), 0.04);
	dash = min(dash, rbox(p - vec3(-0.355, 0.955, -0.56), vec3(0.19, 0.045, 0.10), 0.035));
	dash = min(dash, rbox(p - vec3(0.0, 0.925, 1.50), vec3(0.62, 0.012, 0.30), 0.01));
	dash = min(dash, rbox(p - vec3(0.0, 1.285, -0.30), vec3(0.105, 0.032, 0.014), 0.014));
	if (dash < o.x) { o = vec2(dash, 2.0); }
	// The steering wheel, leaning back.
	vec3 w = p - vec3(-0.355, 0.955, -0.33);
	w.yz = mat2(vec2(0.89, 0.45), vec2(-0.45, 0.89)) * w.yz;
	float wheel = length(vec2(length(w.xy) - 0.178, w.z)) - 0.014;
	wheel = min(wheel, rbox(w, vec3(0.17, 0.022, 0.01), 0.01));
	wheel = min(wheel, rbox(w, vec3(0.06, 0.05, 0.018), 0.015));
	if (wheel < o.x) { o = vec2(wheel, 3.0); }
	// Whoever drives at two in the morning: a jacket, a face, a woolly hat.
	vec3 d = p - vec3(-0.355, 0.0, 0.0);
	float coat = capsule(d, vec3(-0.12, 0.99, 0.19), vec3(0.12, 0.99, 0.19), 0.085);
	coat = min(coat, capsule(d, vec3(0.0, 0.70, 0.12), vec3(0.0, 0.94, 0.19), 0.155));
	coat = min(coat, capsule(d, vec3(-0.19, 0.97, 0.17), vec3(-0.21, 0.80, -0.03), 0.052));
	coat = min(coat, capsule(d, vec3(0.19, 0.97, 0.17), vec3(0.21, 0.80, -0.03), 0.052));
	coat = min(coat, capsule(d, vec3(-0.21, 0.80, -0.03), vec3(-0.155, 0.99, -0.29), 0.043));
	coat = min(coat, capsule(d, vec3(0.21, 0.80, -0.03), vec3(0.155, 0.99, -0.29), 0.043));
	if (coat < o.x) { o = vec2(coat, 4.0); }
	float skin = length((d - vec3(0.0, 1.165, 0.135)) * vec3(1.18, 0.88, 1.0)) - 0.092;
	skin = min(skin, capsule(d, vec3(0.0, 1.03, 0.18), vec3(0.0, 1.12, 0.15), 0.05));
	skin = min(skin, capsule(d, vec3(0.0, 1.172, 0.050), vec3(0.0, 1.150, 0.038), 0.011));
	vec3 hd = vec3(abs(d.x) - 0.155, d.y - 1.005, d.z + 0.315);
	skin = min(skin, length(hd) - 0.036);
	if (skin < o.x) { o = vec2(skin, 5.0); }
	vec3 hq = d - vec3(0.0, 1.195, 0.150);
	float hat = max(length(hq * vec3(1.1, 0.9, 0.98)) - 0.102, -(hq.y - 0.004 + hq.z * 0.25));
	if (hat < o.x) { o = vec2(hat, 6.0); }
	// The little pine tree under the mirror.
	vec3 tr = p - vec3(0.0, 1.17, -0.285);
	float tree = max(abs(tr.x) - 0.03 * clamp((0.045 - tr.y) / 0.09, 0.0, 1.0), max(abs(tr.y) - 0.045, abs(tr.z) - 0.003)) * 0.6;
	tree = min(tree, capsule(p, vec3(0.0, 1.20, -0.285), vec3(0.0, 1.27, -0.285), 0.0015));
	if (tree < o.x) { o = vec2(tree, 7.0); }
	return o;
}

// How far to where the ray leaves the cabin: the floor, the lining, the leaning sides, the screens.
float way_out(vec3 p, vec3 d) {
	float t = 4.0;
	vec4 planes[6] = vec4[](vec4(0.0, 1.0, 0.0, 1.385), vec4(0.0, -1.0, 0.0, -0.5),
			vec4(1.0, 0.31, 0.0, 1.0448), vec4(-1.0, 0.31, 0.0, 1.0448),
			vec4(0.0, 0.7848, -0.6198, 1.2916), vec4(0.0, 0.8926, 0.4508, 1.6826));
	for (int i = 0; i < 6; i++) {
		float k = dot(planes[i].xyz, d);
		if (k > 1e-4) {
			t = min(t, max((planes[i].w - dot(planes[i].xyz, p)) / k, 0.0));
		}
	}
	return t;
}

vec3 look_inside(vec3 p, vec3 dir, mat3 to_world, vec3 street) {
	float last = way_out(p + dir * 0.04, dir) + 0.04;
	float t = 0.01;
	vec2 h = vec2(1.0, 0.0);
	bool hit = false;
	for (int i = 0; i < 48; i++) {
		vec3 q = p + dir * t;
		h = cabin(q);
		if (h.x < 0.002) {
			hit = true;
			break;
		}
		t += max(h.x * 0.9, 0.003);
		if (t > last) {
			t = last;
			break;
		}
	}
	vec3 q = p + dir * t;
	if (!hit) {
		// Out through the far glass, or onto a door card or the roof lining.
		bool glazed = q.y > 0.945 && q.y < 1.335 && min(sd_front_win(q.zy), min(sd_rear_win(q.zy), sd_quarter(q.zy))) < 0.0;
		glazed = glazed || (abs(q.x) < top_edge(q.y) - 0.06 && q.y > 0.95 && (q.z < -0.40 || q.z > 1.15));
		vec3 wp = wpos + to_world * (dir * t);
		if (glazed) {
			return surroundings(wp, normalize(to_world * dir), 0.35) * 0.55;
		}
		return vec3(0.010, 0.010, 0.013) + street * 0.015;
	}
	vec2 e = vec2(0.003, 0.0);
	vec3 n = normalize(vec3(cabin(q + e.xyy).x, cabin(q + e.yxy).x, cabin(q + e.yyx).x) - h.x);
	vec3 a = vec3(0.10, 0.105, 0.13);
	if (h.y > 1.5) { a = vec3(0.035, 0.036, 0.042); }
	if (h.y > 2.5) { a = vec3(0.03); }
	if (h.y > 3.5) { a = vec3(0.10, 0.12, 0.10); }
	if (h.y > 4.5) { a = vec3(0.55, 0.33, 0.22); }
	if (h.y > 5.5) { a = mix(vec3(0.16, 0.15, 0.17), vec3(0.5), step(0.5, fract(q.y * 26.0)) * step(q.y, 1.235)); }
	if (h.y > 6.5) { a = vec3(0.10, 0.42, 0.12); }
	if (h.y < 1.5) {
		// Ribbed velour.
		a *= 0.75 + 0.25 * smoothstep(-0.3, 0.3, sin(q.x * 150.0));
	}
	// The street through the windows, and the dials: amber, from under the hood.
	vec3 light = street * (0.35 + 0.65 * max(n.y, 0.0) + 0.35 * abs(n.x)) + vec3(0.02, 0.025, 0.05);
	vec3 to_dial = vec3(-0.355, 0.955, -0.45) - q;
	float dd = dot(to_dial, to_dial);
	light += vec3(1.0, 0.52, 0.16) * max(dot(n, normalize(to_dial)), 0.0) * 0.030 / (dd + 0.03) * LAMPS;
	vec3 to_radio = vec3(0.0, 0.86, -0.40) - q;
	light += vec3(0.25, 1.0, 0.6) * max(dot(n, normalize(to_radio)), 0.0) * 0.008 / (dot(to_radio, to_radio) + 0.03) * LAMPS;
	vec3 c = a * light;
	if (h.y > 1.5 && h.y < 2.5 && LAMPS > 0.0) {
		// The dials and the radio's green digits.
		vec2 g = vec2(q.x + 0.355, q.y - 0.955);
		float face = smoothstep(-0.462, -0.455, q.z) * step(q.z, -0.4);
		float ring = min(abs(length(g - vec2(-0.075, 0.0)) - 0.032), abs(length(g - vec2(0.075, 0.0)) - 0.032));
		c += vec3(1.0, 0.50, 0.14) * (1.0 - smoothstep(0.002, 0.006, ring)) * face * 0.9;
		c += vec3(0.2, 1.0, 0.55) * (1.0 - smoothstep(0.0, 0.003, rrect(q.xy, vec2(0.0, 0.86), vec2(0.045, 0.010), 0.002)))
				* step(-0.45, q.z) * step(q.z, -0.4) * 0.8;
	}
	return c;
}

// ---- the wheel's face: height and what it is made of at (angle, radius) ----

// x the height (m), y how open (a vent), z how dark.
// x the height of the face, y how open it is, z how dark: five forked spokes in a riveted lip.
vec3 rim_at(float a, float r) {
	float k = 6.2831853 / 5.0;
	float u = abs((mod(a, k) - k * 0.5) * r);
	// Each spoke leaves the hub as one bar and forks on its way out.
	float fork = 0.031 * smoothstep(0.066, 0.150, r);
	float leg = abs(u - fork) - mix(0.0165, 0.0088, smoothstep(0.05, 0.115, r));
	float metal_d = min(leg, min(r - 0.054, 0.1485 - r));
	float open = smoothstep(-0.0008, 0.0008, metal_d);
	// A bevel along every edge, a groove down the middle of the bar.
	float h = -0.004 * smoothstep(-0.0045, 0.0, metal_d);
	h -= 0.002 * (1.0 - smoothstep(0.0015, 0.004, u)) * smoothstep(0.052, 0.060, r) * (1.0 - smoothstep(0.085, 0.10, r));
	float dark = 0.0;
	// Four bolts in their wells.
	float k4 = 6.2831853 / 4.0;
	float qa = mod(a + 0.4, k4) - k4 * 0.5;
	float bolt = length(vec2(sin(qa) * r, cos(qa) * r - 0.042));
	h += 0.005 * (1.0 - smoothstep(0.0055, 0.007, bolt)) - 0.004 * (1.0 - smoothstep(0.0085, 0.0105, bolt));
	dark += 0.85 * (1.0 - smoothstep(0.0085, 0.0100, bolt)) * smoothstep(0.0055, 0.0068, bolt);
	dark += 0.7 * (1.0 - smoothstep(0.0006, 0.0018, abs(r - 0.0265)));
	// The rivets that hold the lip.
	float k20 = 6.2831853 / 20.0;
	float qr = (mod(a, k20) - k20 * 0.5) * r;
	float rivet = length(vec2(qr, r - 0.1545));
	h += 0.003 * (1.0 - smoothstep(0.0018, 0.0034, rivet));
	dark += 0.6 * (1.0 - smoothstep(0.0034, 0.0046, rivet)) * smoothstep(0.0026, 0.0034, rivet);
	return vec3(h, open, dark);
}

// What shows between the spokes: a drilled brake disc that turns, a red caliper that does not.
vec3 brake_at(vec2 q, float spin, float px) {
	float r = length(q);
	float a = atan(q.y, q.x);
	vec3 c = vec3(0.006, 0.006, 0.008);
	float disc = 1.0 - smoothstep(0.1215, 0.1230, r);
	float hole = length(vec2((mod(a + r * 9.0, 0.5236) - 0.2618) * r, mod(r - 0.066, 0.017) - 0.0085));
	vec3 steel = vec3(0.26, 0.265, 0.28) * (0.80 + 0.20 * sin(r * 2600.0) * (1.0 - smoothstep(0.0004, 0.0009, px))) * smoothstep(0.0024, 0.0034, hole);
	c = mix(c, mix(vec3(0.03, 0.028, 0.026), steel, smoothstep(0.062, 0.064, r)), disc);
	float still = mod(a - spin + 3.14159, 6.2831853) - 3.14159;
	float cal = max(abs(still) * r - 0.052, abs(r - 0.101) - 0.029);
	float pad = max(abs(still) * r - 0.020, abs(r - 0.101) - 0.016);
	vec3 red = mix(vec3(0.62, 0.030, 0.018), vec3(0.34, 0.016, 0.010), 1.0 - smoothstep(0.0, 0.0025, abs(pad)));
	return mix(c, red, 1.0 - smoothstep(-0.0006, 0.0006, cal));
}

void fragment() {
	int part = int(part_id + 0.5);
	mat3 to_world = mat3(MODEL_MATRIX);
	vec3 n = normalize(mnrm);
	vec3 v = normalize(mview);
	float ax = abs(rest.x);
	float side = rest.x < 0.0 ? -1.0 : 1.0;
	bool inside = dot(n, v) < -0.08;
	if (inside) {
		n = -n;
	}
	float on = max(lights_on, studio);
	float wet = max(rain, wet_min);
	vec3 street = lamps_at(wpos.xz) * on;

	vec3 col = tint;
	vec3 em = vec3(0.0);
	float coat = gloss;  // how much of a mirror the surface is
	float rough = 0.15;
	float beads = 1.0;
	float painted = 0.0;
	vec3 metal = vec3(0.0);  // above 0: the reflection's own colour
	float height = 0.0;  // bump, in metres
	float px = max(length(fwidth(rest)), 1e-5);

	if (part == P_BODY) {
		vec2 s = rest.zy;
		float arch = sd_arch(s);
		if (ax > 0.45 && arch < 0.0 && rest.y < 0.70) {
			discard;
		}
		if (rest.y < 0.53 && (rest.z < AXLE_F - 0.2 || rest.z > AXLE_R + 0.2)) {
			discard;  // behind the bumpers
		}
		col = paint;
		coat = 1.0;
		painted = 1.0;
		rough = 0.14;
		em = (paint + vec3(0.0, 0.028, 0.008)) * paint_glow * (0.75 + 0.25 * max(n.y, 0.0)) * mix(0.66, 1.06, smoothstep(0.30, 0.92, rest.y)) * on;
		// Flakes in the clear coat and the faintest orange peel.
		height += 0.00004 * value_noise(rest.zy * 160.0 + rest.x * 90.0) * (1.0 - smoothstep(0.001, 0.004, px));

		float win = 1.0;
		if (ax > 0.55 && rest.y > 0.90) {
			win = min(sd_front_win(s), min(sd_rear_win(s), sd_quarter(s))) - 0.006;
		}
		float screens = rest.y > 0.93 && ax < top_edge(rest.y) - 0.02 ? sd_screens(rest) : 1.0;
		float glass = min(win, screens);
		float round_x = ax + max(abs(rest.z) - 2.07, -0.12) * -1.0;
		float head = rest.z < -1.95 ? sd_head(vec2(round_x, rest.y)) : 1.0;
		float tail = rest.z > 1.95 ? sd_tail(vec2(round_x, rest.y)) : 1.0;
		float grille = rest.z < -2.0 ? sd_grille(vec2(ax, rest.y)) - 0.006 : 1.0;

		// Panel gaps: a dark slot with a rolled edge that catches the light.
		float gap = min(glass, min(head, min(tail, grille))) > 0.004 ? sd_gaps(rest) : 1.0;
		float slot = 1.0 - smoothstep(0.0018 - px * 0.5, 0.0024 + px * 0.6, gap);
		slot *= min(1.0, 0.0045 / px);
		height -= 0.0016 * exp(-gap * gap / 0.000016);
		// Pressed lines: the bonnet's two ribs, the crease along the doors, the plate's recess.
		if (rest.z > 2.0) {
			float rec = rrect(vec2(rest.x, rest.y), vec2(0.0, 0.707), vec2(0.315, 0.092), 0.02);
			height -= 0.003 * (1.0 - smoothstep(-0.005, 0.005, rec));
		}
		col = mix(col, vec3(0.004), slot);
		em *= 1.0 - slot;
		coat *= 1.0 - slot;

		// The cowl's slats in front of the screen.
		if (rest.z > -1.02 && rest.z < -0.925 && ax < 0.66 && rest.y > 0.88) {
			float cow = max(abs(rest.z + 0.972) - 0.036, ax - 0.63);
			float m = 1.0 - smoothstep(-px, px, cow);
			float slat = smoothstep(0.25, 0.4, abs(fract(rest.x / 0.021) - 0.5));
			slat = mix(slat, 0.5, smoothstep(0.004, 0.014, px));
			col = mix(col, mix(vec3(0.002), vec3(0.022), slat), m);
			em *= 1.0 - m;
			coat = mix(coat, 0.25 * slat, m);
		}
		// Door handles: a moulded pocket and the flap over it.
		if (ax > 0.7 && rest.y > 0.7 && rest.y < 0.86) {
			for (int i = 0; i < 2; i++) {
				vec2 c = vec2(i == 0 ? 0.030 : 0.945, 0.792);
				float pocket = rrect(s, c, vec2(0.078, 0.034), 0.010);
				if (pocket < 0.01) {
					float m = 1.0 - smoothstep(-px, px, pocket);
					float flap = rrect(s, c + vec2(-0.010, 0.008), vec2(0.056, 0.017), 0.006);
					float lock_d = length(s - c - vec2(0.062, -0.004)) - 0.009;
					vec3 pc = mix(vec3(0.003), vec3(0.020), 1.0 - smoothstep(-px, px, flap));
					pc = mix(vec3(0.018), pc, smoothstep(-0.006, -0.004, pocket) < 0.5 ? 1.0 : 0.0);
					pc = mix(pc, vec3(0.30), 1.0 - smoothstep(-px, px, lock_d));
					height = mix(height, -0.006 * smoothstep(0.0, -0.006, pocket) + 0.006 * smoothstep(0.0, -0.004, flap), m);
					col = mix(col, pc, m);
					em *= 1.0 - m;
					coat = mix(coat, 0.15, m);
				}
			}
			// The side repeater on the front wing.
			float rep = rrect(s, vec2(-1.045, 0.752), vec2(0.040, 0.018), 0.006);
			float rm = 1.0 - smoothstep(-px, px, rep);
			float lens = 1.0 - smoothstep(-px, px, rep + 0.005);
			col = mix(col, mix(vec3(0.012), vec3(0.85, 0.26, 0.03), lens), rm);
			em = mix(em, vec3(0.9, 0.28, 0.03) * 0.25 * lens * on, rm);
			height += 0.004 * smoothstep(0.0, -0.006, rep) + 0.0006 * sin(rest.z * 1400.0) * lens * (1.0 - smoothstep(0.001, 0.003, px));
		}

		if (glass < 0.022) {
			// Rubber, a bright fillet round the screens, then glass set a little deeper.
			float m = 1.0 - smoothstep(-px, px, glass - 0.013);
			float g = 1.0 - smoothstep(-px, px, glass);
			vec3 seal = vec3(0.010, 0.010, 0.012);
			height += 0.003 * smoothstep(0.013, 0.008, glass) - 0.005 * smoothstep(0.003, -0.002, glass);
			vec3 gl = vec3(0.0);
			vec3 gem = vec3(0.0);
			if (g > 0.0) {
				gem = look_inside(rest, -v, to_world, street * 0.8 + vec3(0.02));
				gem *= vec3(0.80, 0.90, 0.88);
				if (film_tint > 0.0) {
					// The street goes in through the film and comes out through it again: twice darker.
					gem *= (1.0 - film_tint) * (1.0 - film_tint);
					// What the film itself gives back, and the water where no blade has been.
					gem += vec3(0.0030, 0.0031, 0.0034) * on + (street * 0.030 + vec3(0.0035) * on) * wet * wiped(rest) * film_tint;
				}
				// Shaded band at the very edge (the ceramic print) and the heater's wires.
				gem *= mix(0.15, 1.0, smoothstep(0.0, 0.018, -glass));
				if (rest.z > 1.1 && screens < 0.0) {
					float wire = abs(fract(rest.z / 0.043) - 0.5) * 0.043;
					float wa = (1.0 - smoothstep(0.0005, 0.0005 + px, wire)) * min(1.0, 0.002 / px);
					gem = mix(gem, vec3(0.05, 0.022, 0.010) * (0.3 + street), wa * step(ax, top_edge(rest.y) - 0.10) * 0.8);
				}
				// The rear door's fixed quarter light has a post; the front one its triangle.
				if (ax > 0.55) {
					float post = abs(rest.z - 0.802) - 0.011;
					float tri = max(-(rest.z + 0.655), 0.0) > 0.0 ? 1.0 : 0.0;
					float solid = max(1.0 - smoothstep(-px, px, post), tri * step(rest.y, 1.10));
					gem *= 1.0 - solid;
					g *= 1.0 - solid;
				}
			}
			col = mix(col, mix(seal, gl, g), m);
			em = mix(em, gem * g, m);
			coat = mix(coat, mix(0.25, 1.35 + 0.45 * film_tint, g), m);
			rough = mix(rough, mix(0.5, 0.02, g), m);
			painted *= 1.0 - m;
		}

		if (grille < 0.012) {
			float m = 1.0 - smoothstep(-px, px, grille);
			// Five blades, each catching light on its upper lip, black behind.
			float b = fract((rest.y - 0.608) / 0.030);
			float blade = smoothstep(0.42, 0.50, b) * (1.0 - smoothstep(0.93, 1.0, b));
			float lip = smoothstep(0.80, 0.90, b) * (1.0 - smoothstep(0.93, 1.0, b));
			vec3 gc = mix(vec3(0.0015), mix(vec3(0.016), vec3(0.085), lip), blade);
			gc += street * 0.03 * lip;
			col = mix(col, gc, m);
			em = mix(em, (vec3(0.006) * blade + vec3(0.040, 0.038, 0.036) * lip) * on, m);
			coat = mix(coat, 0.3 * blade, m);
			beads *= 1.0 - m;
		}

		if (head < 0.012) {
			float m = 1.0 - smoothstep(-px, px, head);
			float in_lens = 1.0 - smoothstep(-px, px, head + 0.007);
			vec2 u = vec2(round_x, rest.y);
			// The indicator at the corner, the lamp inboard of it.
			float split = u.x - 0.700;
			float flute = sin(u.x * 6.2831853 / 0.0075);
			float fine = 1.0 - smoothstep(0.0015, 0.005, px);
			vec3 d = -v;
			vec2 deep = vec2(ax, rest.y) + vec2(d.x * side, d.y) / max(d.z, 0.25) * 0.085;
			deep.x += flute * 0.010 * fine;
			vec3 lc;
			vec3 le;
			if (split < 0.0) {
				vec2 q = (deep - vec2(0.560, 0.690)) / vec2(0.135, 0.085);
				float bowl = length(q);
				float core = exp(-bowl * bowl * 5.5);
				float rings = 0.75 + 0.25 * sin(bowl * 16.0);
				float shade = smoothstep(1.35, 0.75, bowl);
				lc = vec3(0.30, 0.31, 0.32) * (0.25 + 0.75 * shade);
				le = vec3(1.0, 0.90, 0.70) * (core * 7.0 + 0.62 * shade * rings + 0.13) * (0.90 + 0.10 * flute * fine) * LAMPS;
				// Ribbed glass in blocks, with a clear band where the beam is cut.
				float block = 1.0 - smoothstep(0.0006, 0.0006 + px, abs(rest.y - 0.722));
				le *= 1.0 - 0.35 * block;
			} else {
				float bulb = length((deep - vec2(0.752, 0.690)) / vec2(0.05, 0.075));
				lc = mix(vec3(0.55, 0.20, 0.06), vec3(0.55, 0.5, 0.45), 0.35);
				le = vec3(1.0, 0.42, 0.10) * (0.10 + 0.55 * exp(-bulb * bulb * 3.0)) * LAMPS;
			}
			float rib = 1.0 - smoothstep(0.002, 0.002 + px, abs(split));
			lc *= 1.0 - rib;
			le *= 1.0 - rib;
			col = mix(col, mix(vec3(0.008), lc, in_lens), m);
			em = mix(em, le * in_lens, m);
			height += 0.0005 * flute * fine * in_lens + 0.003 * smoothstep(0.0, -0.007, head);
			coat = mix(coat, 1.0, m);
			rough = mix(rough, 0.05, m);
			painted *= 1.0 - m;
		}

		if (tail < 0.012) {
			float m = 1.0 - smoothstep(-px, px, tail);
			float in_lens = 1.0 - smoothstep(-px, px, tail + 0.006);
			vec2 u = vec2(round_x, rest.y);
			vec3 d = -v;
			vec2 deep = u + vec2(d.x * side, d.y) / max(-d.z, 0.3) * 0.045;
			float fine = 1.0 - smoothstep(0.0012, 0.004, px);
			// Tiny prisms.
			vec2 pr = fract(u / 0.0055) - 0.5;
			float prism = (0.82 + 0.36 * (0.5 - max(abs(pr.x), abs(pr.y))) * 2.0);
			prism = mix(1.0, prism, fine);
			vec3 lc;
			vec3 le;
			float seams = 1.0;
			if (u.y > 0.730) {
				float white = rrect(u, vec2(0.655, 0.780), vec2(0.056, 0.034), 0.006);
				float wm = 1.0 - smoothstep(-px, px, white);
				float bulb = length((deep - vec2(0.76, 0.78)) / vec2(0.06, 0.05));
				lc = mix(vec3(0.55, 0.15, 0.01), vec3(0.45, 0.45, 0.42), wm);
				le = mix(vec3(1.0, 0.30, 0.03) * (0.16 + 0.30 * exp(-bulb * bulb * 2.0)), vec3(0.10, 0.08, 0.07), wm);
				seams = smoothstep(0.0008, 0.0008 + px, abs(white));
			} else {
				float bulb = length((deep - vec2(0.622, 0.655)) / vec2(0.050, 0.055));
				float outer = length((deep - vec2(0.785, 0.660)) / vec2(0.055, 0.060));
				float glow_r = 0.42 + 1.9 * exp(-bulb * bulb * 2.2) + 1.6 * exp(-outer * outer * 2.2);
				float mid = step(0.672, u.x) * step(u.x, 0.742);
				// The reflector's ribs between the two lamps.
				float bars = smoothstep(0.10, 0.22, abs(fract((u.y - 0.592) / 0.0225) - 0.5));
				glow_r = mix(glow_r, 0.34 * mix(1.0, 0.35 + 0.9 * bars, 1.0 - smoothstep(0.006, 0.015, px)), mid);
				glow_r += brake * 2.4 * (0.5 + exp(-bulb * bulb));
				lc = vec3(0.30, 0.012, 0.010);
				le = vec3(1.0, 0.045, 0.028) * glow_r;
				seams = smoothstep(0.0008, 0.0008 + px, min(abs(u.x - 0.672), abs(u.x - 0.742)));
			}
			seams *= smoothstep(0.0012, 0.0012 + px, abs(u.y - 0.730));
			col = mix(col, mix(vec3(0.006), lc * prism * seams, in_lens), m);
			em = mix(em, le * prism * mix(0.35, 1.0, seams) * in_lens * LAMPS, m);
			height += 0.003 * smoothstep(0.0, -0.006, tail) - 0.0006 * (1.0 - seams);
			coat = mix(coat, 1.0, m);
			rough = mix(rough, 0.05, m);
			painted *= 1.0 - m;
		}
		// Road dirt thrown up behind the wheels.
		float low = smoothstep(0.52, 0.24, rest.y);
		float dirt = low * (0.35 + 0.65 * value_noise(rest.zy * vec2(9.0, 26.0))) * step(0.7, ax);
		col = mix(col, vec3(0.02, 0.018, 0.016), dirt * 0.55);
		em *= 1.0 - dirt * 0.45;
		coat *= 1.0 - dirt * 0.5;
	} else if (part == P_PLASTIC) {
		if (ax > 0.45 && gloss < 0.9 && sd_arch(rest.zy) < 0.0 && abs(rest.z) < 2.0 && rest.y < 0.62) {
			discard;
		}
		// Grained black plastic, greying a little on top where the sun has been at it.
		float grain = value_noise(rest.xy * 700.0 + rest.z * 500.0);
		height += 0.00005 * grain * (1.0 - smoothstep(0.0008, 0.003, px));
		col *= (0.85 + 0.4 * max(n.y, 0.0)) * (0.9 + 0.2 * grain);
		coat = 0.42;
		rough = 0.45;
		beads = 0.5;
	} else if (part == P_TYRE) {
		vec2 q = vec2(rest.z, rest.y);
		float r = length(q);
		float a = atan(q.y, q.x);
		float still = 1.0 - smoothstep(0.02, 0.12, spin_blur);
		if (r < 0.284 && r > 0.21) {
			// The side wall: two rings and a band of raised blocks.
			height += 0.0012 * (1.0 - smoothstep(0.001, 0.003, abs(r - 0.262))) + 0.0010 * (1.0 - smoothstep(0.001, 0.0025, abs(r - 0.219)));
			float letters = step(0.35, value_noise(vec2(a * 26.0, 3.0))) * step(abs(r - 0.241), 0.010) * step(0.15, sin(a * 2.0));
			height += 0.0010 * letters * still;
			col *= 1.0 + 0.5 * letters * still;
		} else if (r >= 0.284) {
			float groove = min(abs(gloss - 0.33), min(abs(gloss - 0.5), abs(gloss - 0.67)));
			float block = abs(fract(a * 72.0 / 6.2831853 + abs(gloss - 0.5) * 2.5) - 0.5);
			col *= mix(0.25, 1.0, smoothstep(0.018, 0.03, groove));
			col *= mix(1.0, mix(0.35, 1.0, smoothstep(0.06, 0.12, block)), still);
		}
		// Wet rubber is dark grey, not black: its round has to read against the dark under the car.
		em = col * (0.16 * on + 0.5 * street);
		coat = 0.35;
		rough = 0.5;
		beads = 0.0;
	} else if (part == P_RIM) {
		vec2 q = vec2(rest.z, rest.y) / 1.16;  // the drawing is a 13-inch wheel's
		float r = length(q);
		float a = atan(q.y, q.x);
		// The shutter: what passes this point while it is open. Behind the face the ray goes on
		// down the sides of the spokes, to the brake 5 cm in.
		vec2 slant = -vec2(v.z, v.y) / max(abs(v.x), 0.25);
		vec3 sum = vec3(0.0);
		vec3 sr = vec3(0.0);
		float wall = 0.0;
		const int N = 8;
		const int DEEP = 6;
		for (int i = 0; i < N; i++) {
			float turn = spin_blur * ((float(i) + 0.5) / float(N) - 0.5);
			vec3 face = rim_at(a + turn, r);
			sum += face;
			sr += rim_at(a + turn, r + 0.0015);
			if (face.y > 0.5) {
				for (int d = 1; d <= DEEP; d++) {
					vec2 p = q + slant * 0.026 * float(d) / float(DEEP);
					if (rim_at(atan(p.y, p.x) + turn, length(p)).y < 0.5) {
						wall += 1.0 - 0.55 * float(d) / float(DEEP);
						break;
					}
				}
			}
		}
		sum /= float(N);
		sr /= float(N);
		wall = clamp(wall / float(N), 0.0, 1.0);
		float still = 1.0 - smoothstep(0.10, 0.30, spin_blur);
		height = sum.x * still;
		vec2 rad = q / max(r, 1e-4);
		n = normalize(n - vec3(0.0, rad.y, rad.x) * (sr.x - sum.x) / 0.0015 * (1.0 - still));
		float shown = (1.0 - sum.y) * (1.0 - min(sum.z, 1.0));
		vec3 behind = brake_at(q + slant * 0.050, spin_angle, px) * (0.35 * on + 1.1 * street);
		behind = mix(behind, vec3(0.10, 0.105, 0.115) * (0.35 * on + street), wall / max(sum.y, 0.05));
		metal = vec3(0.86, 0.87, 0.90) * shown;
		col = vec3(0.42, 0.425, 0.44) * shown;
		// Machined faces: bright enough to follow round from across the street.
		em = vec3(0.115, 0.115, 0.120) * shown * on + behind * sum.y;
		coat = 1.0 - sum.y;
		rough = 0.20;
		beads = still * (1.0 - sum.y);
	} else if (part == P_CHROME) {
		metal = tint;
		col = tint * 0.2;
		rough = 0.05;
	} else if (part == P_FOG) {
		float fine = 1.0 - smoothstep(0.0015, 0.005, px);
		vec2 q = vec2((ax - 0.537) / 0.085, (rest.y - 0.305) / 0.037);
		float ribs = sin(rest.x * 6.2831853 / 0.0085);
		em = vec3(1.0, 0.86, 0.58) * (0.55 + 3.2 * exp(-dot(q, q) * 2.0)) * (0.88 + 0.12 * ribs * fine) * LAMPS * on;
		col = vec3(0.3);
		height += 0.0004 * ribs * fine;
		coat = 0.8;
	} else if (part == P_MIRROR) {
		metal = vec3(0.75, 0.80, 0.85);
		col = vec3(0.01);
		rough = 0.02;
	}
	if ((part == P_SOLID || part == P_PLASTIC) && abs(rest.z) < 2.0 && rest.y < 0.75 && sd_arch(rest.zy) < 0.12) {
		beads = 0.0;  // no lamp and no rain reaches the inside of an arch
	}
	if (part == P_SOLID) {
		if (gloss > 0.85) {
			em += col * 0.22 * on;  // badges and script: they catch every lamp in turn
		}
		if (rest.z < -2.12 && abs(rest.y - 0.425) < 0.07 && ax < 0.27) {
			em += col * vec3(1.0, 0.94, 0.84) * 0.16 * LAMPS * on;  // the spill of its own headlights
		}
		if (rest.z > 2.0 && rest.y > 0.63 && rest.y < 0.80 && ax < 0.27) {
			// The number plate's own lamps, from above.
			em += col * vec3(1.0, 0.90, 0.72) * 0.42 * smoothstep(0.60, 0.80, rest.y) * LAMPS * on;
		}
	}
	if (inside && part != P_TYRE) {
		// The back of a panel, seen through an arch: undercoat.
		col = vec3(0.006);
		em = vec3(0.0);
		coat = 0.0;
		beads = 0.0;
		metal = vec3(0.0);
	}

	// Bumps from the height's screen derivatives.
	vec3 wn = normalize(to_world * n);
	if (height != 0.0) {
		vec3 dx = dFdx(wpos);
		vec3 dy = dFdy(wpos);
		vec3 r1 = cross(dy, wn);
		vec3 r2 = cross(wn, dx);
		float det = dot(dx, r1);
		vec3 grad = sign(det) * (dFdx(height) * r1 + dFdy(height) * r2) / max(abs(det), 1e-9);
		// Where a pixel is wider than the bump, an edge would sparkle.
		grad *= min(1.0, 1.1 / max(length(grad), 1e-4)) * (1.0 - smoothstep(0.0025, 0.007, px));
		wn = normalize(wn - grad);
	}

	// Rain on it: drops that sit, drops that run.
	float film = 0.0;
	if (wet > 0.01 && beads > 0.01) {
		vec3 an = abs(n);
		vec2 p;
		vec3 tu;
		vec3 tv;
		bool level_face = an.y > max(an.x, an.z);
		if (level_face) {
			p = rest.xz;
			tu = vec3(1.0, 0.0, 0.0);
			tv = vec3(0.0, 0.0, 1.0);
		} else if (an.x > an.z) {
			p = vec2(rest.z, rest.y);
			tu = vec3(0.0, 0.0, 1.0);
			tv = vec3(0.0, 1.0, 0.0);
		} else {
			p = vec2(rest.x, rest.y);
			tu = vec3(1.0, 0.0, 0.0);
			tv = vec3(0.0, 1.0, 0.0);
		}
		float amount = clamp(wet * 1.9, 0.0, 1.0) * wiped(rest);
		vec3 dr = drops(p, 0.024, 0.85 * amount, TIME);
		vec3 d2 = drops(p + 4.7, 0.012, 0.75 * amount, TIME * 1.3);
		dr = dr.z > 0.02 ? dr : d2;
		vec3 d3 = drops(p + 9.1, 0.046, 0.50 * amount, TIME * 0.7);
		dr = d3.z > 0.02 ? d3 : dr;
		if (!level_face) {
			vec3 ru = runs(p, 0.030, TIME, 0.9);
			dr = ru.z > 0.05 ? ru : dr;
		}
		dr *= beads;
		vec3 bump = to_world * (tu * dr.x + tv * dr.y);
		wn = normalize(wn + bump * 0.75);
		film = dr.z;
		// A drop darkens the paint's edge under it and gathers light at its lower rim.
		em *= 1.0 - 0.35 * film - (level_face ? 0.0 : 0.5 * dr.y);
		// The one lamp each drop holds as a point.
		vec2 at_drop = dr.xy / max(film, 0.05) - vec2(-0.32, 0.42);
		em += (street * 0.9 + vec3(0.22, 0.24, 0.30) * on) * film * beads * (1.0 - smoothstep(0.12, 0.46, length(at_drop)));
		coat = mix(coat, max(coat, 1.0), film);
		rough = mix(rough, 0.03, film);
		// Wet all over: everything shines more.
		coat = max(coat, 0.55 * amount * step(0.01, coat));
	}

	vec3 wv = normalize(to_world * v);
	float nv = clamp(dot(wn, wv), 0.0, 1.0);
	float fres = 0.05 + 0.95 * pow(1.0 - nv, 5.0);
	vec3 r = reflect(-wv, wn);
	vec3 env = surroundings(wpos, r, rough);
	vec3 refl = metal.r > 0.0 ? env * metal * mix(1.0, 1.6, fres) * 1.6 : env * fres * coat * 1.7;
	// The street's light on red paint stays red: a white veil along the flank reads as faded paint.
	refl *= mix(vec3(1.0), vec3(0.85, 0.34, 0.28), painted * (1.0 - film) * 0.8);
	refl *= 1.0 + 1.5 * film;
	// Under the sills it is dark.
	refl *= mix(0.35, 1.0, smoothstep(0.1, 0.5, wpos.y - NODE_POSITION_WORLD.y));

	ALBEDO = col;
	ROUGHNESS = mix(0.75, 0.32, coat * 0.6);
	SPECULAR = 0.0;  // the mirror is worked out above; the moon's own highlight turned the glass to milk
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	EMISSION = em + refl + col * street * 1.4;
}
