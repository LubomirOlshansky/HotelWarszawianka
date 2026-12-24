shader_type spatial;
render_mode cull_disabled;
// The New Year reel's Maluch (film_maluch.gd): videos only, never on a player's phone. Its windows, lamps,
// gaps and louvres are outlines in metres on the shell, as on the coupe (film_tt.gdshader).
//
// UV.x is the part, UV.y its gloss, COLOR its colour (sRGB). UV2 = metres round the car's plan from the
// middle of the nose and of the tail, on the shell only.

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"
#include "res://shaders/film_paint.gdshaderinc"

uniform vec3 paint : source_color = vec3(0.93, 0.085, 0.055);
uniform vec3 roof_paint : source_color = vec3(0.93, 0.91, 0.85);
uniform float lamps_on = 1.0;

varying vec3 rest;
varying vec3 rnrm;
varying vec3 wpos;
varying vec3 wnrm;
varying float part_id;
varying float gloss;
varying vec3 tint;
varying vec2 round_at;

const int P_BODY = 0;
const int P_METAL = 2;
const int P_GLOSS = 3;
const int P_PAINTED = 6;

void vertex() {
	rest = VERTEX;
	rnrm = NORMAL;
	part_id = UV.x;
	gloss = UV.y;
	round_at = UV2;
	tint = srgb_to_linear(COLOR.rgb);
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = mat3(MODEL_MATRIX) * NORMAL;
}

// Side view (z, y).
const vec2 DOOR_WIN[5] = vec2[](vec2(-0.470, 0.868), vec2(0.370, 0.868), vec2(0.370, 1.190), vec2(-0.170, 1.184), vec2(-0.205, 1.160));
const vec2 QUARTER[7] = vec2[](vec2(0.475, 0.868), vec2(1.050, 0.868), vec2(1.085, 0.890), vec2(1.075, 0.925), vec2(0.870, 1.165), vec2(0.835, 1.190), vec2(0.475, 1.190));
const vec2 VENT[4] = vec2[](vec2(1.015, 0.800), vec2(1.205, 0.800), vec2(1.275, 0.715), vec2(1.060, 0.715));
// (|x|, y).
const vec2 SCREEN[4] = vec2[](vec2(-0.7, 0.842), vec2(0.600, 0.842), vec2(0.512, 1.196), vec2(-0.7, 1.206));
const vec2 BACK_WIN[4] = vec2[](vec2(-0.7, 0.930), vec2(0.572, 0.930), vec2(0.490, 1.176), vec2(-0.7, 1.186));

POLY(sd_door_win, 5, DOOR_WIN)
POLY(sd_quarter, 7, QUARTER)
POLY(sd_vent, 4, VENT)
POLY(sd_screen, 4, SCREEN)
POLY(sd_back, 4, BACK_WIN)

float line_mask(float d, float half_wide, float px) {
	return (1.0 - smoothstep(half_wide - px * 0.5, half_wide + px * 0.7, d)) * min(1.0, half_wide * 2.5 / px);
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
		vec3 n = normalize(rnrm);
		vec2 s = rest.zy;
		float axle = rest.z < 0.0 ? -0.92 : 0.92;
		if (!on_top && ax > 0.45 && rest.y < 0.62 && length(vec2(rest.z - axle, max(rest.y - 0.262, 0.0))) < 0.294) {
			discard;
		}
		float roof = on_top ? smoothstep(-px, px, rest.y - 1.2185) : 0.0;
		col = mix(paint, roof_paint, roof);
		coat = 0.55;
		em = col * 0.085 * on;

		bool flank = abs(n.x) > 0.62;
		bool ahead = on_top && n.z < -0.30 && rest.y > 0.80 && !flank;
		bool behind = on_top && n.z > 0.30 && rest.y > 0.70 && !flank;
		float glass = 1.0;
		if (on_top && flank) { glass = min(sd_door_win(s), sd_quarter(s)) - 0.012; }
		if (ahead) { glass = sd_screen(vec2(ax, rest.y)) - 0.014; }
		if (behind) { glass = sd_back(vec2(ax, rest.y)) - 0.020; }

		// Gaps and pressed lines.
		float gap = 1.0;
		if (ax > 0.5) {
			gap = min(gap, seg(s, vec2(-0.640, 0.800), vec2(-0.640, 0.390)));
			gap = min(gap, seg(s, vec2(-0.640, 0.390), vec2(-0.600, 0.275)));
			gap = min(gap, seg(s, vec2(-0.600, 0.275), vec2(-0.530, 0.245)));
			gap = min(gap, seg(s, vec2(-0.530, 0.245), vec2(0.345, 0.245)));
			gap = min(gap, seg(s, vec2(0.345, 0.245), vec2(0.400, 0.290)));
			gap = min(gap, seg(s, vec2(0.400, 0.290), vec2(0.422, 0.470)));
			gap = min(gap, seg(s, vec2(0.422, 0.470), vec2(0.422, 1.205)));
		}
		if (rest.z < -0.55) {
			// The bonnet shuts over the nose and the wings, then climbs to the pillar.
			float shut = rest.z < -0.79 || ax < 0.60 ? abs(rest.y - 0.626) : 1.0;
			if (ax > 0.5) { shut = min(shut, seg(s, vec2(-0.79, 0.626), vec2(-0.655, 0.785))); }
			if (!on_top || ax > 0.6) { gap = min(gap, shut - 0.0015); }
		}
		if (behind || (rest.z > 1.45 && !flank)) {
			gap = min(gap, abs(ax - mix(0.505, 0.545, smoothstep(0.42, 0.90, rest.y))) + step(0.905, rest.y));
			gap = min(gap, seg(vec2(ax, rest.y), vec2(0.0, 0.900), vec2(0.545, 0.900)));
		}
		if (glass > 0.004) {
			float slot = line_mask(gap, 0.0024, px);
			col *= 1.0 - 0.94 * slot;
			em *= 1.0 - slot;
			coat *= 1.0 - slot;
			height -= 0.0016 * exp(-gap * gap / 0.000016);
		}
		// The dark rubber line where the side meets roof and tail.
		if (on_top) {
			float along = min(seg(s, vec2(-0.625, 0.835), vec2(-0.215, 1.207)), min(seg(s, vec2(-0.215, 1.207), vec2(0.995, 1.207)), seg(s, vec2(0.995, 1.207), vec2(1.480, 0.722))));
			if (flank) {
				float trim = line_mask(along, 0.0062, px);
				col = mix(col, vec3(0.006), trim);
				em *= 1.0 - trim;
				height += 0.004 * trim;
			}
		}

		if (glass < 0.004) {
			float seal = 1.0 - smoothstep(-px, px, glass);
			float pane = 1.0 - smoothstep(-px, px, glass + 0.014);
			float thin = 1.0 - smoothstep(0.0022, 0.0030 + px, abs(glass + 0.006));
			col = mix(col, vec3(0.005), seal);
			em *= 1.0 - seal;
			coat = mix(coat, 0.15, seal);
			metal = mix(metal, vec3(0.80), thin);  // a chrome bead in the rubber
			coat = mix(coat, 1.0, max(thin, pane));
			metal *= 1.0 - pane;
			if (on_top && flank) {
				float bar = line_mask(seg(s, vec2(-0.075, 0.86), vec2(-0.045, 1.20)), 0.008, px);
				pane *= 1.0 - bar;
				col = mix(col, vec3(0.005), bar);
			}
			// A warm little cabin: the seats' backs and the wheel dark against it.
			vec3 room = vec3(0.30, 0.145, 0.050) * smoothstep(0.80, 1.15, rest.y) + vec3(0.055, 0.026, 0.012);
			float shape = 1.0;
			if (ahead || behind) {
				float seat = rrect(vec2(ax, rest.y), vec2(0.275, 0.90), vec2(0.165, 0.135), 0.05);
				float head = rrect(vec2(ax, rest.y), vec2(0.275, 1.075), vec2(0.085, 0.050), 0.03);
				shape = smoothstep(-0.006, 0.010, min(seat, head));
				if (ahead) {
					float ring = abs(length((vec2(rest.x + 0.275, rest.y) - vec2(0.0, 0.885)) * vec2(1.0, 1.25)) - 0.125) - 0.008;
					shape *= smoothstep(-0.002, 0.004, ring);
				}
			} else {
				float seat = min(rrect(s, vec2(0.200, 0.920), vec2(0.075, 0.150), 0.05), rrect(s, vec2(0.93, 0.86), vec2(0.13, 0.10), 0.05));
				shape = smoothstep(-0.006, 0.012, seat);
			}
			col = mix(col, vec3(0.004), pane);
			em = mix(em, room * mix(0.12, 1.0, shape) * on, pane);
			coat = mix(coat, 1.25, pane);
			rough = mix(rough, 0.02, pane);
		}

		if (!on_top && rest.z < -0.95) {
			// The square lamps under the bonnet's edge, the amber blinkers under them.
			vec2 u = vec2(round_at.x, rest.y);
			float hole = rrect(u, vec2(0.520, 0.538), vec2(0.108, 0.076), 0.018);
			float lens = rrect(u, vec2(0.520, 0.538), vec2(0.092, 0.061), 0.020);
			float hm = 1.0 - smoothstep(-px, px, hole);
			float lm = 1.0 - smoothstep(-px, px, lens);
			col = mix(col, vec3(0.005), hm);
			em *= 1.0 - hm;
			coat = mix(coat, 0.2, hm);
			height += 0.006 * smoothstep(0.004, -0.006, hole) - 0.004 * smoothstep(0.002, -0.004, lens);
			vec2 q = (u - vec2(0.520, 0.538)) / vec2(0.092, 0.061);
			float ribs = 0.80 + 0.20 * sin(u.x * 520.0) * (1.0 - smoothstep(0.002, 0.005, px));
			vec3 le = vec3(0.30, 0.29, 0.26) * (0.7 + 0.5 * q.y) + vec3(1.0, 0.90, 0.68) * (2.6 * exp(-dot(q, q) * 2.6) + 0.35) * lamps_on;
			em = mix(em, le * ribs * on, lm);
			coat = mix(coat, 0.8, lm);
			float amber = rrect(u, vec2(0.548, 0.445), vec2(0.082, 0.0215), 0.006);
			float am = 1.0 - smoothstep(-px, px, amber);
			col = mix(col, vec3(0.60, 0.16, 0.01), am);
			em = mix(em, vec3(1.0, 0.33, 0.03) * 0.65 * on, am);
			height += 0.008 * smoothstep(0.002, -0.004, amber);
			// The plain pressed panel between them.
			float panel = rrect(vec2(ax, rest.y), vec2(0.0, 0.535), vec2(0.385, 0.066), 0.022);
			height -= 0.006 * smoothstep(0.010, -0.010, panel);
		}
		if (!on_top && rest.z > 1.30) {
			// Tall lamps round the corners: amber over red, a reflector in the foot.
			vec2 u = vec2(round_at.y, rest.y);
			float box = rrect(u, vec2(0.640, 0.580), vec2(0.066, 0.106), 0.012);
			float bm = 1.0 - smoothstep(-px, px, box);
			float lens = 1.0 - smoothstep(-px, px, box + 0.008);
			col = mix(col, vec3(0.006), bm);
			em *= 1.0 - bm;
			float split = smoothstep(0.614 - px, 0.614 + px, u.y);
			vec2 glow = (u - vec2(0.640, mix(0.548, 0.650, split))) / vec2(0.055, 0.045);
			vec3 le = mix(vec3(1.0, 0.035, 0.020), vec3(1.0, 0.34, 0.03), split) * (0.55 + 1.7 * exp(-dot(glow, glow) * 1.1) * mix(1.0, 0.35, split)) * lamps_on;
			le *= 1.0 - 0.8 * line_mask(abs(u.y - 0.614), 0.003, px);
			le *= 0.85 + 0.15 * sin(u.y * 700.0) * (1.0 - smoothstep(0.002, 0.004, px));
			em = mix(em, le * on, lens);
			coat = mix(coat, 0.9, bm);
			height += 0.010 * smoothstep(0.003, -0.006, box);
			float press = rrect(vec2(ax, rest.y), vec2(0.330, 0.570), vec2(0.130, 0.070), 0.02);
			height += 0.005 * smoothstep(0.008, -0.008, press);
		}
		if (flank && on_top == false || flank && rest.y < 0.84) {
			// The engine's louvres behind the window, and the little lamp on the wing.
			float vent = sd_vent(s);
			float vm = 1.0 - smoothstep(-px, px, vent);
			float slats = smoothstep(0.35, 0.5, abs(fract((s.y - 0.715) / 0.0142) - 0.5));
			slats = mix(slats, 0.3, smoothstep(0.003, 0.009, px));
			col = mix(col, vec3(0.004) + vec3(0.030) * slats, vm);
			em = mix(em, vec3(0.012) * slats * on, vm);
			coat = mix(coat, 0.25 * slats, vm);
			height -= 0.005 * smoothstep(0.004, -0.004, vent);
			float wink = 1.0 - smoothstep(-px, px, rrect(s, vec2(-0.735, 0.560), vec2(0.022, 0.013), 0.010));
			em = mix(em, vec3(1.0, 0.33, 0.03) * 0.9 * on, wink);
			// A chrome strip along the sill's top.
			float strip = line_mask(seg(s, vec2(-0.610, 0.395), vec2(0.590, 0.395)), 0.0075, px) * step(rest.z, 0.60) * step(-0.62, rest.z);
			metal = mix(metal, vec3(0.80), strip);
			coat = mix(coat, 1.0, strip);
		}
		// Salt and slush low down.
		float low = smoothstep(0.36, 0.20, rest.y) * (0.3 + 0.7 * value_noise(rest.zy * vec2(9.0, 26.0))) * float(!on_top);
		col = mix(col, vec3(0.16, 0.16, 0.17), low * 0.5);
		coat *= 1.0 - low * 0.5;
	} else if (part == P_METAL) {
		metal = tint;
		col = tint * 0.25;
		em = tint * mix(0.10, 0.05, gloss) * on;
		rough = mix(0.35, 0.04, gloss);
		coat = 1.0;
	} else if (part == P_PAINTED) {
		col = paint;
		em = paint * 0.085 * on;
		coat = 0.55;
	} else {
		em = tint * 0.10 * on;
		coat = max(gloss, 0.12);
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
	float fres = 0.07 + 0.93 * pow(1.0 - nv, 4.5);
	vec3 mirror = reflect(-wv, wn);
	vec3 spread = fwidth(mirror);
	rough = min(rough + 3.2 * max(spread.x, max(spread.y, spread.z)), 0.9);
	vec3 env = coat > 0.001 || metal.r > 0.0 ? surroundings(wpos, mirror, rough) : vec3(0.0);
	vec3 refl = env * fres * coat * 1.45 * (1.0 - step(0.01, metal.r)) + env * metal * 1.7;
	refl *= mix(0.55, 1.0, smoothstep(0.1, 0.40, wpos.y - NODE_POSITION_WORLD.y + (part == P_BODY ? 0.0 : 0.3)));
	vec3 street = lamps_at(wpos.xz) * on;
	ALBEDO = col;
	ROUGHNESS = 0.6;
	SPECULAR = 0.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	EMISSION = em + refl + col * street * 0.55;
}
