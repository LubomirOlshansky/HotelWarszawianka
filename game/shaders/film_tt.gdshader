shader_type spatial;
render_mode cull_disabled;
// The filmed black coupe (film_tt.gd): videos only, never on a player's phone. One smooth shell whose
// windows, lamps, grille and panel gaps are drawn here from outlines in metres on the car, so an edge
// stays sharp from a metre away. Black paint is only what it mirrors: the street's lamps, lit windows,
// the snow, and the fireworks alight now (film_fireworks.gd hands their places over every frame).
//
// UV.x is the part, UV.y its gloss, COLOR its colour (sRGB). UV2 = metres round the car's plan from the
// middle of the nose and of the tail, on the shell only.

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"

const int BURSTS = 6;
uniform vec3 paint : source_color = vec3(0.0065, 0.0070, 0.0090);
// xyz the place a shell broke, w its radius; rgb its colour, a its age in seconds.
uniform vec4 burst_at[6];
uniform vec4 burst_col[6];
// 1 in the turntable, which has no city.
uniform float studio = 0.0;
uniform float lamps_on = 1.0;

varying vec3 rest;
varying vec3 wpos;
varying vec3 wnrm;
varying float part_id;
varying float gloss;
varying vec3 tint;
varying vec2 round_at;

const int P_BODY = 0;
const int P_PLASTIC = 1;
const int P_METAL = 2;
const int P_GLOSS = 3;
const int P_HEAD = 4;
const int P_TAIL = 5;

void vertex() {
	rest = VERTEX;
	part_id = UV.x;
	gloss = UV.y;
	round_at = UV2;
	tint = srgb_to_linear(COLOR.rgb);
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = mat3(MODEL_MATRIX) * NORMAL;
}

float seg(vec2 p, vec2 a, vec2 b) {
	vec2 e = b - a;
	vec2 w = p - a;
	return length(w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0));
}

float rrect(vec2 p, vec2 c, vec2 h, float r) {
	vec2 q = abs(p - c) - h + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

// Side view (z, y).
const vec2 DOOR_WIN[9] = vec2[](vec2(-0.60, 0.965), vec2(0.535, 0.978), vec2(0.50, 1.12), vec2(0.445, 1.258), vec2(0.25, 1.272), vec2(0.05, 1.252), vec2(-0.12, 1.205), vec2(-0.32, 1.12), vec2(-0.50, 1.02));
const vec2 QUARTER[8] = vec2[](vec2(0.585, 0.980), vec2(0.99, 0.994), vec2(1.045, 1.010), vec2(1.035, 1.035), vec2(0.93, 1.105), vec2(0.79, 1.180), vec2(0.64, 1.236), vec2(0.505, 1.256));
// (metres round the plan, y).
const vec2 HEAD[16] = vec2[](vec2(0.516, 0.599), vec2(0.6, 0.6), vec2(0.73, 0.6), vec2(0.86, 0.604), vec2(0.986, 0.611), vec2(1.034, 0.664), vec2(1.103, 0.722), vec2(1.171, 0.766), vec2(1.06, 0.774), vec2(0.985, 0.772), vec2(0.866, 0.765), vec2(0.76, 0.75), vec2(0.674, 0.728), vec2(0.617, 0.701), vec2(0.57, 0.664), vec2(0.533, 0.628));
const vec2 TAIL[7] = vec2[](vec2(0.425, 0.738), vec2(0.95, 0.716), vec2(1.24, 0.806), vec2(1.17, 0.858), vec2(1.00, 0.902), vec2(0.78, 0.926), vec2(0.545, 0.918));
// Front view (|x|, y).
const vec2 GRILLE[16] = vec2[](vec2(-0.6, 0.298), vec2(0.18, 0.298), vec2(0.268, 0.297), vec2(0.283, 0.301), vec2(0.294, 0.311), vec2(0.303, 0.326), vec2(0.36, 0.469), vec2(0.394, 0.565), vec2(0.408, 0.625), vec2(0.409, 0.643), vec2(0.404, 0.659), vec2(0.394, 0.671), vec2(0.378, 0.679), vec2(0.28, 0.691), vec2(0.16, 0.701), vec2(-0.6, 0.704));
const vec2 INTAKE[12] = vec2[](vec2(0.376, 0.24), vec2(0.7, 0.236), vec2(0.852, 0.238), vec2(0.868, 0.262), vec2(0.86, 0.335), vec2(0.815, 0.378), vec2(0.755, 0.41), vec2(0.7, 0.422), vec2(0.556, 0.43), vec2(0.44, 0.427), vec2(0.415, 0.375), vec2(0.385, 0.312));
const vec2 PLATE_WELL[4] = vec2[](vec2(-0.6, 0.555), vec2(0.250, 0.555), vec2(0.335, 0.742), vec2(-0.6, 0.742));
const vec2 DIFFUSER[6] = vec2[](vec2(-0.9, 0.185), vec2(0.72, 0.185), vec2(0.80, 0.265), vec2(0.73, 0.330), vec2(0.30, 0.345), vec2(-0.9, 0.345));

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

POLY(sd_door_win, 9, DOOR_WIN)
POLY(sd_quarter, 8, QUARTER)
POLY(sd_head, 16, HEAD)
POLY(sd_tail, 7, TAIL)
POLY(sd_grille, 16, GRILLE)
POLY(sd_intake, 12, INTAKE)
POLY(sd_well, 4, PLATE_WELL)
POLY(sd_diffuser, 6, DIFFUSER)

const float AXLE_F = -1.19;
const float AXLE_R = 1.28;
const float AXLE_Y = 0.325;
const float ARCH = 0.352;

float sd_arch(vec2 p) {
	float z = p.x < 0.0 ? AXLE_F : AXLE_R;
	return length(vec2(p.x - z, max(p.y - AXLE_Y, 0.0))) - ARCH;
}

// The windscreen and the rear glass, seen from above.
float sd_screens(vec3 p) {
	float ax = abs(p.x);
	float bow = ax * ax * 0.20;
	float f = rrect(vec2(ax - mix(0.0, 0.17, smoothstep(-0.80, -0.16, p.z)) * -1.0, p.z - bow), vec2(0.0, -0.485), vec2(0.735, 0.335), 0.06);
	float r = rrect(vec2(ax + 0.10 * smoothstep(1.62, 0.92, p.z), p.z + bow * 0.6), vec2(0.0, 1.275), vec2(0.585, 0.345), 0.13);
	return min(f, r);
}

float sd_gaps(vec3 p, bool on_top) {
	vec2 s = p.zy;
	float ax = abs(p.x);
	float d = 1.0;
	if (ax > 0.5 && !(on_top && p.y < 0.96 && ax < 0.70)) {
		d = min(d, seg(s, vec2(-0.735, 0.285), vec2(-0.755, 0.62)));
		d = min(d, seg(s, vec2(-0.755, 0.62), vec2(-0.690, 0.955)));
		d = min(d, seg(s, vec2(-0.735, 0.285), vec2(0.610, 0.285)));
		d = min(d, seg(s, vec2(0.610, 0.285), vec2(0.690, 0.40)));
		d = min(d, seg(s, vec2(0.690, 0.40), vec2(0.690, 0.66)));
		d = min(d, seg(s, vec2(0.690, 0.66), vec2(0.560, 0.975)));
		d = min(d, seg(s, vec2(0.560, 0.975), vec2(0.475, 1.262)));
	}
	if (ax > 0.5 && p.z < -0.70) {
		// The bonnet wraps over the wings: its edge runs from the lamp's top to the pillar.
		d = min(d, seg(s, vec2(-1.50, 0.782), vec2(-1.25, 0.821)));
		d = min(d, seg(s, vec2(-1.25, 0.821), vec2(-1.06, 0.845)));
		d = min(d, seg(s, vec2(-1.06, 0.845), vec2(-0.735, 0.883)));
	}
	if (on_top) {
		// The hatch.
		vec2 t = vec2(ax, p.z);
		d = min(d, seg(t, vec2(0.0, 0.865), vec2(0.40, 0.845)));
		d = min(d, seg(t, vec2(0.40, 0.845), vec2(0.535, 1.0)));
		d = min(d, seg(t, vec2(0.535, 1.0), vec2(0.655, 1.72)));
		d = min(d, seg(t, vec2(0.655, 1.72), vec2(0.60, 1.90)));
	}
	return d;
}

vec3 lamps_at(vec2 xz) {
	if (studio > 0.5) {
		vec2 q = vec2(abs(xz.x) - 5.5, mod(xz.y + 3.0, 16.0) - 8.0);
		return STREET_WARM * exp(-dot(q, q) / 14.0);
	}
	return lamp_light(xz);
}

// A shell seen in the paint: streaks out of a white heart, falling as they die.
vec3 fireworks(vec3 at, vec3 r, float rough) {
	vec3 c = vec3(0.0);
	for (int i = 0; i < BURSTS; i++) {
		float age = burst_col[i].a;
		if (age < 0.0 || age > 4.0) {
			continue;
		}
		vec3 to = burst_at[i].xyz - at;
		float far = length(to);
		vec3 d = to / far;
		float along = dot(r, d);
		if (along < 0.2) {
			continue;
		}
		vec3 side = normalize(cross(d, vec3(0.0, 1.0, 0.0)));
		vec3 up = cross(side, d);
		// Paint gathers a wide sky: a little larger than life, so a burst reads.
		vec2 q = vec2(dot(r, side), dot(r, up)) / along * far / burst_at[i].w * 0.72;
		q.y += 0.09 * age * age;
		float rad = length(q);
		float grown = 1.0 - exp(-age * 2.4);
		float a = atan(q.y, q.x);
		float n = 34.0;
		float id = floor(a / 6.2831853 * n);
		float f = abs(fract(a / 6.2831853 * n) - 0.5);
		float reach = grown * (0.72 + 0.28 * hash12(vec2(id, float(i) + 3.0)));
		float ray = 1.0 - smoothstep(0.06, 0.30 + rough, f);
		float body = smoothstep(reach + 0.03, reach - 0.02, rad) * smoothstep(reach * (0.10 + 0.55 * min(age, 1.2)), reach, rad);
		float inner = 1.0 - smoothstep(0.08, 0.30 + rough, abs(fract(a / 6.2831853 * 21.0 + 0.3) - 0.5));
		float body2 = smoothstep(reach * 0.62, reach * 0.56, rad) * smoothstep(0.0, reach * 0.6, rad) * 0.7;
		float die = exp(-age * 0.75);
		c += burst_col[i].rgb * (ray * body * 6.0 + inner * body2 * 3.0) * die;
		c += mix(burst_col[i].rgb, vec3(1.0), 0.6) * exp(-rad * rad * 9.0) * exp(-age * 7.0) * 9.0;
		c += burst_col[i].rgb * exp(-rad * rad * 1.1) * die * 0.35;
	}
	return c * mix(1.0, 0.30, smoothstep(0.25, 0.85, rough));  // a tight curve gathers it into a glint
}

vec3 surroundings(vec3 at, vec3 r, float rough) {
	vec3 low = vec3(0.075, 0.070, 0.115);
	vec3 high = vec3(0.012, 0.016, 0.040);
	vec3 c = mix(low, high, clamp(r.y * 1.5, 0.0, 1.0));
	if (studio > 0.5) {  // a plain evening sky over dark houses, as in the photos it is checked against
		vec3 sky = mix(vec3(0.50, 0.56, 0.68), vec3(0.030, 0.050, 0.105), pow(clamp(r.y * 1.15, 0.0, 1.0), 0.6));
		float roof = 0.34 + 0.05 * sin(atan(r.x, r.z) * 5.0);
		return mix(vec3(0.020, 0.022, 0.028) + 0.05 * smoothstep(-0.05, -0.5, r.y), sky, smoothstep(roof - 0.02 - rough, roof + 0.02 + rough, r.y));
	}
	float on = max(lights_on, studio);
	if (r.y > 0.03) {
		float t = (7.5 - at.y) / r.y;
		vec2 h = at.xz + r.xz * min(t, 70.0);
		vec3 l = lamps_at(h);
		float s = max(l.r, l.b);
		vec3 round_it = 0.25 * (lamps_at(h + vec2(4.0, 0.0)) + lamps_at(h - vec2(4.0, 0.0)) + lamps_at(h + vec2(0.0, 4.0)) + lamps_at(h - vec2(0.0, 4.0)));
		float peak = smoothstep(mix(0.10, 0.0, rough), mix(0.24, 0.40, rough), s - max(round_it.r, round_it.b));
		c += l * (peak * mix(3.4, 1.6, min(rough * 3.0, 1.0)) + 0.10 * min(s, 1.0)) * on * exp(-t * 0.028) * smoothstep(0.03, 0.12, r.y);
	}
	float flat_len = length(r.xz) + 1e-4;
	vec2 dir = r.xz / flat_len;
	float wt = 24.0 / flat_len;
	vec3 w = at + r * min(wt, 110.0);
	float roofs = 17.0 + 7.0 * step(0.5, hash12(floor((abs(dir.x) > abs(dir.y) ? vec2(w.z, 1.0) : vec2(w.x, 2.0)) / vec2(26.0, 1.0))));
	if (w.y > 0.0 && w.y < roofs) {
		float x = abs(dir.x) > abs(dir.y) ? w.z : w.x;
		vec2 cell = vec2(x / 2.8, w.y / 3.2);
		vec2 id = floor(cell);
		vec2 f = abs(fract(cell) - 0.5);
		float lit = step(0.64, hash12(id));
		float soft = mix(0.12, 0.4, rough);
		float far_off = smoothstep(0.18, 0.55, rough);
		float pane = (1.0 - smoothstep(0.26 - soft, 0.26 + soft, f.x)) * (1.0 - smoothstep(0.3 - soft, 0.3 + soft, f.y));
		vec3 warm = mix(vec3(1.0, 0.66, 0.34), vec3(0.75, 0.85, 1.0), step(0.8, hash12(id + 31.7)));
		if (id.y < 1.0) {
			lit = step(0.30, hash12(id + 5.1));
		}
		pane = mix(pane, 0.26, far_off);
		lit = mix(lit, 0.42, far_off);
		c = mix(c, vec3(0.022, 0.020, 0.034) + warm * lit * pane * mix(0.36, 0.30, clamp(rough * 3.0, 0.0, 1.0)), on);
		// A film light's licence: the shells show in the flanks too, over the roofs that would hide them.
		c += fireworks(at, r, rough) * 0.7 * smoothstep(0.02, 0.10, r.y);
	} else {
		c += fireworks(at, r, rough);
	}
	if (r.y < 0.0) {
		// Snow by the kerb, a dark wet lane under the car.
		vec2 h = at.xz + r.xz * min(at.y / max(-r.y, 0.02), 40.0);
		float away = length(h - at.xz);
		vec3 snow = mix(vec3(0.004, 0.005, 0.009), vec3(0.110, 0.125, 0.185), smoothstep(0.0, 0.25 + rough, away - 2.6 - 1.6 * value_noise(h * 0.8)) * (0.45 + 0.55 * exp(-away * 0.10))) + lamps_at(h) * mix(0.03, 0.20, smoothstep(1.0, 8.0, away)) * on;
		c = mix(c, snow, smoothstep(0.0, -0.05, r.y));
	}
	return c;
}

void fragment() {
	int part = int(part_id + 0.5);
	vec3 wn = normalize(wnrm);
	vec3 wv = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	bool inside = dot(wn, wv) < -0.05;
	if (inside) {
		wn = -wn;
	}
	float ax = abs(rest.x);
	float on = max(lights_on, studio);
	float px = max(length(fwidth(rest)), 1e-5);
	vec3 col = tint;
	vec3 em = vec3(0.0);
	vec3 metal = vec3(0.0);
	float coat = gloss;
	float rough = 0.08;
	float height = 0.0;

	if (part == P_BODY) {
		bool on_top = gloss > 0.5;
		vec2 s = rest.zy;
		if (!on_top && ax > 0.55 && sd_arch(s) < 0.0 && rest.y < 0.75) {
			discard;
		}
		col = paint;
		coat = 1.0;
		// A breath of its own, so the flank never drops out of the picture.
		em = vec3(0.0012, 0.0015, 0.0024) * on;
		float side_win = ax > 0.36 && on_top ? min(sd_door_win(s), sd_quarter(s)) : 1.0;
		float screens = on_top ? sd_screens(rest) : 1.0;
		// The pillars keep the two apart.
		if (abs(wn.y) < 0.30) { screens = max(screens, 0.02); }
		float glass = min(side_win, screens);
		float head = !on_top && round_at.x < 1.4 && ax > 0.38 ? sd_head(vec2(round_at.x, rest.y)) : 1.0;
		float tail = round_at.y < 1.45 && rest.y < 0.94 && ax > 0.36 ? sd_tail(vec2(round_at.y, rest.y)) : 1.0;
		float grille = rest.z < -1.7 && !on_top ? sd_grille(vec2(round_at.x, rest.y)) + 0.013 : 1.0;
		float intake = rest.z < -1.5 && !on_top ? sd_intake(vec2(round_at.x, rest.y)) : 1.0;
		float well = rest.z > 1.7 && !on_top ? sd_well(vec2(ax, rest.y)) - 0.015 : 1.0;
		float diffuser = rest.z > 1.6 && !on_top ? sd_diffuser(vec2(ax, rest.y)) : 1.0;

		float gap = min(glass, min(head, tail)) > 0.006 ? sd_gaps(rest, on_top) : 1.0;
		if (rest.z > 1.7 && !on_top) { gap = min(gap, abs(well - 0.030)); }
		if (!on_top) {
			// The bumpers' seams, down to the arches.
			if (rest.z > AXLE_R + 0.2) { gap = min(gap, max(abs(rest.y - 0.512), -(diffuser))); }
			if (rest.z < AXLE_F - 0.2) { 
				vec2 rn = vec2(round_at.x, rest.y);
				gap = min(gap, min(seg(rn, vec2(0.409, 0.590), vec2(0.52, 0.597)), seg(rn, vec2(0.862, 0.328), vec2(1.45, 0.318))));
				gap = min(gap, min(seg(rn, vec2(0.986, 0.609), vec2(0.905, 0.335)), abs(rrect(rn, vec2(0.790, 0.539), vec2(0.056, 0.021), 0.010)) + 0.0008)); }
			// The filler and handle side.
			vec2 q = s - vec2(0.455, 0.770);
			float cup = length(q / vec2(1.0, 1.0)) - 0.052;
			float cm = 1.0 - smoothstep(-px, px, cup);
			float bar = rrect(q, vec2(0.0), vec2(0.092, 0.0145), 0.012);
			float bm = 1.0 - smoothstep(-px, px, bar);
			height -= 0.004 * smoothstep(0.004, -0.010, cup);
			height += 0.008 * smoothstep(0.003, -0.004, bar);
			coat = mix(coat, 0.5, cm * (1.0 - bm));
		}
		float slot = (1.0 - smoothstep(0.0018 - px * 0.5, 0.0026 + px * 0.6, gap)) * min(1.0, 0.005 / px);
		height -= 0.0016 * exp(-gap * gap / 0.000016);
		// The mirrors' sky ends at a sharp crease along the flank, as pressed steel does.
		coat *= 1.0 - slot;
		em *= 1.0 - slot;

		if (glass < 0.022) {
			float m = 1.0 - smoothstep(-px, px, glass - 0.012);
			float g = 1.0 - smoothstep(-px, px, glass);
			col = mix(col, mix(vec3(0.004), vec3(0.003, 0.0045, 0.006), g), m);
			// Someone is home: the dash glows a little behind the tint.
			float dash = exp(-pow((rest.y - 0.985) / 0.05, 2.0)) * smoothstep(0.15, -0.45, rest.z);
			em = mix(em, vec3(0.006, 0.008, 0.012) * on + vec3(0.10, 0.030, 0.012) * dash * 0.16 * on, m * g);
			coat = mix(coat, mix(0.25, 1.45, g), m);
			rough = mix(rough, 0.02, m);
			height += 0.003 * smoothstep(0.012, 0.006, glass) - 0.004 * smoothstep(0.003, -0.002, glass);
			if (screens < 0.0 && rest.z > 0.9) {
				float wire = abs(fract(rest.z / 0.034) - 0.5) * 0.034;
				em += vec3(0.020, 0.012, 0.008) * (1.0 - smoothstep(0.0006, 0.0006 + px, wire)) * min(1.0, 0.0015 / px) * on * step(screens, -0.04);
			}
		}
		if (grille < 0.016) {
			float m = 1.0 - smoothstep(-px, px, grille - 0.013);
			float in_it = 1.0 - smoothstep(-px, px, grille);
			// The bright frame, then bars in pairs over black.
			// Two pairs over the plate, three under it, and a plain grey band behind it.
			bool band = rest.y > 0.402 && rest.y < 0.562;
			float b = min(min(abs(rest.y - 0.643), abs(rest.y - 0.592)), min(abs(rest.y - 0.382), abs(rest.y - 0.340)));
			float bar = smoothstep(0.0024 + px * 0.6, 0.0016 - px * 0.4, abs(b - 0.0065));
			bar = mix(bar, 0.14, smoothstep(0.003, 0.012, px));
			float tick = 1.0 - smoothstep(0.0015, 0.0025 + px, abs(fract(ax / 0.052) - 0.5) * 0.052);
			bar = band ? 0.0 : max(bar, tick * 0.05 * (1.0 - smoothstep(0.003, 0.008, px)));
			col = mix(col, vec3(0.002), m);
			em *= 1.0 - m;
			metal = mix(metal, mix(vec3(0.85), band ? vec3(0.26, 0.27, 0.29) : vec3(0.90) * bar, in_it), m);
			em += (mix(vec3(0.16), band ? vec3(0.030, 0.031, 0.036) : vec3(0.09) * bar, in_it)) * m * on;
			coat = mix(coat, mix(1.0, band ? 0.8 : bar, in_it), m);
			height += 0.006 * smoothstep(0.013, 0.004, grille) - 0.006 * smoothstep(0.003, -0.004, grille);
		} else if (intake < 0.0) {
			float m = 1.0 - smoothstep(-px, 0.0, intake);
			// Honeycomb, six walls to a cell, a little wider than high.
			vec2 hx = vec2(round_at.x / 0.036, rest.y / 0.042);
			vec2 ha = (fract(hx) - 0.5) * vec2(1.0, 1.7320508);
			vec2 hb = (fract(hx + 0.5) - 0.5) * vec2(1.0, 1.7320508);
			vec2 hc = abs(dot(ha, ha) < dot(hb, hb) ? ha : hb);
			float wall = (0.5 - max(hc.x, dot(hc, vec2(0.5, 0.8660254)))) * 0.036;
			float mesh_it = mix(1.0 - smoothstep(0.0018 - px * 0.4, 0.0030 + px * 0.6, wall), 0.22, smoothstep(0.004, 0.012, px));
			col = mix(col, vec3(0.002) + vec3(0.034) * mesh_it, m);
			em *= 1.0 - m;
			coat = mix(coat, 0.20 * mesh_it, m);
			em += vec3(0.010, 0.011, 0.014) * mesh_it * m * on;
			vec2 iu = vec2(round_at.x, rest.y);
			float strip = (1.0 - smoothstep(-px, px, min(min(seg(iu, vec2(0.361, 0.322), vec2(0.390, 0.314)), seg(iu, vec2(0.390, 0.314), vec2(0.560, 0.320))), seg(iu, vec2(0.560, 0.320), vec2(0.705, 0.329))) - 0.0055));
			metal = mix(metal, vec3(0.85), strip);
			coat = mix(coat, 1.0, strip);
			float ring = length((iu - vec2(0.771, 0.329)) * vec2(0.74, 1.0));
			float rm = 1.0 - smoothstep(-px, px, abs(ring - 0.049) - 0.0040);
			metal = mix(metal, vec3(0.85), rm);
			em += vec3(0.17, 0.17, 0.18) * max(strip, rm) * on;
			float eye = 1.0 - smoothstep(-px, px, ring - 0.045);
			float glassy = smoothstep(0.045, 0.010, length((iu - vec2(0.785, 0.347)) * vec2(0.8, 1.6)));
			col = mix(col, vec3(0.004), eye);
			em = mix(em, vec3(0.012, 0.014, 0.018) + vec3(0.05, 0.06, 0.08) * glassy * on, eye);
			coat = mix(coat, 0.9, max(rm, eye));
			metal *= 1.0 - eye;
			height += 0.004 * max(strip, rm);
		}
		if (intake > 0.0 && intake < 0.09 && rest.y > 0.30) {
			// The bumper swells over each mouth.
			height += 0.012 * smoothstep(0.075, 0.020, intake) - 0.010 * smoothstep(0.012, 0.0, intake);
		}
		if (head < 0.010) {
			float m = 1.0 - smoothstep(-px, px, head);
			vec2 u = vec2(round_at.x, rest.y);
			// The projector outside, the silver bowl inside it, one long silver sweep under both, the day lamps along the foot.
			const vec2 EYE_1 = vec2(0.945, 0.722);
			const vec2 EYE_2 = vec2(0.773, 0.713);
			float e1 = length(u - EYE_1);
			float e2 = length(u - EYE_2);
			float sweep = min(min(seg(u, vec2(0.540, 0.632), vec2(0.710, 0.634)), seg(u, vec2(0.710, 0.634), vec2(0.866, 0.644))),
					min(seg(u, vec2(0.866, 0.644), vec2(0.950, 0.664)), min(seg(u, vec2(0.950, 0.664), vec2(1.020, 0.698)), seg(u, vec2(1.020, 0.698), vec2(1.115, 0.752)))));
			float wide = mix(0.0075, 0.0030, smoothstep(0.98, 1.12, u.x));
			float fork = min(seg(u, vec2(0.715, 0.636), vec2(0.815, 0.675)), seg(u, vec2(0.815, 0.675), vec2(0.862, 0.727)));
			float bl = max(1.0 - smoothstep(wide - px, wide + px, sweep), 1.0 - smoothstep(0.004 - px, 0.004 + px, fork));
			vec3 warm = vec3(1.0, 0.94, 0.82);
			vec3 le = mix(vec3(0.034, 0.045, 0.060), vec3(0.135, 0.160, 0.200), smoothstep(0.63, 0.78, u.y) * 0.7 + 0.3 * smoothstep(0.6, 1.1, u.x));
			le += warm * (0.065 * exp(-e1 * e1 / 0.0100) + 0.03 * exp(-e2 * e2 / 0.0040)) * lamps_on;
			le *= 1.0 - 0.6 * smoothstep(0.010, 0.0, sweep - wide) * step(u.y, 0.70);  // the sweep's shadow
			le = mix(le, vec3(0.40, 0.43, 0.48) * mix(0.75, 1.25, smoothstep(0.62, 0.74, u.y)) + warm * 0.22 * exp(-e1 * e1 / 0.0120) * lamps_on, bl);
			for (int k = 0; k < 2; k++) {
				float e = k == 0 ? e1 : e2;
				float er = k == 0 ? 0.045 : 0.040;
				vec2 q = (u - (k == 0 ? EYE_1 : EYE_2)) / er;
				float a = atan(q.y, q.x);
				float rim_it = smoothstep(0.88, 0.93, length(q));
				vec3 eye;
				if (k == 0) {
					eye = mix(vec3(0.012, 0.016, 0.024), vec3(0.10, 0.11, 0.13), smoothstep(0.72, 0.80, length(q)));
					eye += vec3(0.16, 0.20, 0.27) * smoothstep(0.42, 0.10, length((q - vec2(-0.22, 0.32)) * vec2(0.8, 1.3)));
					eye += warm * 3.2 * exp(-dot(q, q) / 0.17) * lamps_on;
				} else {
					float facet = 0.55 + 0.45 * step(0.5, fract(a / 6.2831853 * 12.0));
					eye = vec3(0.17, 0.185, 0.21) * facet * (0.55 + 0.55 * q.y) + vec3(0.03);
					eye *= smoothstep(0.24, 0.34, length(q));
					eye += warm * 0.16 * exp(-dot(q, q) / 0.10) * lamps_on;
				}
				eye = mix(eye, vec3(0.42, 0.44, 0.48) * (0.60 + 0.40 * q.y), rim_it);
				le *= mix(0.35, 1.0, smoothstep(er, er + 0.016, e));
				le = mix(le, eye, 1.0 - smoothstep(-px, px, e - er));
			}
			float n = clamp(round((u.x - 0.535) / 0.039), 0.0, 11.0);
			float led = 1.0 - smoothstep(-px, px + 0.001, rrect(u, vec2(0.535 + 0.039 * n, 0.6125), vec2(0.0115, 0.0035), 0.003));
			le += vec3(1.0, 0.98, 0.93) * (1.35 * led + 0.10 * exp(-pow((u.y - 0.6125) / 0.010, 2.0)) * step(0.50, u.x) * step(u.x, 0.99)) * lamps_on;
			le *= mix(0.12, 1.0, smoothstep(0.6035, 0.6065, u.y));  // the smoked border under it
			le *= mix(0.25, 1.0, smoothstep(0.0, -0.006, head));
			col = mix(col, vec3(0.05), m);
			em = mix(em, le * on, m);
			coat = mix(coat, 0.8, m);
			height += 0.003 * smoothstep(0.0, -0.006, head);
		}
		if (tail < 0.010) {
			float m = 1.0 - smoothstep(-px, px, tail);
			vec2 u = vec2(round_at.y, rest.y);
			// The bright hook of light along the foot, two boxes over it, dark red between.
			float foot = min(seg(u, vec2(0.47, 0.758), vec2(0.94, 0.736)), seg(u, vec2(0.94, 0.736), vec2(1.185, 0.812)));
			float box1 = rrect(u, vec2(0.660, 0.852), vec2(0.056, 0.038), 0.010);
			float box2 = rrect(u, vec2(0.825, 0.846), vec2(0.056, 0.038), 0.010);
			float boxes = min(box1, box2);
			vec2 pr = fract(u / 0.008) - 0.5;
			float prism = mix(1.0, 0.75 + 0.6 * (0.5 - max(abs(pr.x), abs(pr.y))), 1.0 - smoothstep(0.0015, 0.005, px));
			vec3 le = vec3(1.0, 0.045, 0.028) * (0.055 + 2.4 * (1.0 - smoothstep(0.007, 0.014 + px, foot)) + 0.42 * (1.0 - smoothstep(-0.006, 0.006 + px, boxes)));
			col = mix(col, vec3(0.10, 0.004, 0.004), m);
			em = mix(em, le * prism * on * lamps_on, m);
			coat = mix(coat, 1.0, m);
			height += 0.003 * smoothstep(0.0, -0.006, tail);
		}
		if (well < 0.0) {
			float m = 1.0 - smoothstep(-px, 0.0, well);
			em = mix(em, vec3(0.010, 0.009, 0.008) * on, m);
			coat = mix(coat, 0.45, m);
			height -= 0.010 * smoothstep(0.0, -0.02, well);
		}
		if (diffuser < 0.0) {
			float m = 1.0 - smoothstep(-px, 0.0, diffuser);
			float mouth = rrect(vec2(ax, rest.y), vec2(0.0, 0.235), vec2(0.36, 0.030), 0.012);
			float mm = 1.0 - smoothstep(-px, px, mouth);
			metal = mix(metal, vec3(0.50, 0.51, 0.53) * (1.0 - mm), m);
			coat = mix(coat, 1.0 - mm, m);
			rough = mix(rough, 0.35, m);
			height += 0.008 * smoothstep(0.0, -0.012, diffuser);
			em += vec3(0.085, 0.087, 0.092) * m * (1.0 - mm) * smoothstep(0.17, 0.34, rest.y) * on;
		}
		if (on_top && rest.z > 1.80 && !inside) {
			// The third lamp, a red line on the tail's edge.
			float third = rrect(vec2(ax, rest.z), vec2(0.0, 1.960), vec2(0.19, 0.007), 0.004);
			em += vec3(1.0, 0.045, 0.028) * 1.6 * (1.0 - smoothstep(-px, px, third)) * on * lamps_on;
		}
		// Winter: salt along the sills and behind the wheels.
		float low = smoothstep(0.40, 0.20, rest.y) * (0.3 + 0.7 * value_noise(rest.zy * vec2(9.0, 26.0))) * step(0.8, ax) * float(!on_top);
		col = mix(col, vec3(0.10, 0.10, 0.11), low * 0.35);
		coat *= 1.0 - low * 0.4;
	} else if (part == P_METAL) {
		metal = tint;
		col = tint * 0.25;
		em = tint * 0.05 * on;
		rough = mix(0.35, 0.04, gloss);
		coat = 1.0;
	} else if (part == P_GLOSS) {
		em = tint * 0.16 * on;
	} else if (part == P_HEAD) {
		em = tint * 5.0 * on * lamps_on;
	} else if (part == P_TAIL) {
		em = tint * 2.5 * on * lamps_on;
	} else {
		em = tint * 0.10 * on;
		coat = 0.12;
		rough = 0.5;
	}
	if (inside && part == P_BODY) {
		col = vec3(0.004);
		em = vec3(0.0);
		metal = vec3(0.0);
		coat = 0.0;
	}
	if (height != 0.0) {
		vec3 dx = dFdx(wpos);
		vec3 dy = dFdy(wpos);
		vec3 r1 = cross(dy, wn);
		vec3 r2 = cross(wn, dx);
		float det = dot(dx, r1);
		vec3 grad = sign(det) * (dFdx(height) * r1 + dFdy(height) * r2) / max(abs(det), 1e-9);
		grad *= min(1.0, 1.0 / max(length(grad), 1e-4)) * (1.0 - smoothstep(0.004, 0.012, px));
		wn = normalize(wn - grad);
	}
	float nv = clamp(dot(wn, wv), 0.0, 1.0);
	// Clear coat over black: more of a mirror than physics gives it, as car films light it.
	float fres = 0.10 + 0.90 * pow(1.0 - nv, 4.0);
	vec3 mirror = reflect(-wv, wn);
	// A tight curve gathers more than one window in a pixel: blurred there, or it sparkles.
	vec3 spread = fwidth(mirror);
	rough = min(rough + 3.2 * max(spread.x, max(spread.y, spread.z)), 0.9);
	vec3 env = coat > 0.001 || metal.r > 0.0 ? surroundings(wpos, mirror, rough) : vec3(0.0);
	vec3 refl = env * fres * coat * 1.55 * (1.0 - step(0.01, metal.r)) + env * metal * 1.7;
	refl *= mix(0.55, 1.0, smoothstep(0.1, 0.40, wpos.y - NODE_POSITION_WORLD.y + (part == P_BODY ? 0.0 : 0.3)));
	vec3 street = lamps_at(wpos.xz) * on;
	ALBEDO = col;
	ROUGHNESS = 0.6;
	SPECULAR = 0.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	EMISSION = em + refl + col * street * 1.2;
}
