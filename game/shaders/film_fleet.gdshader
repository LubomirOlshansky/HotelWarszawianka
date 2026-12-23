shader_type spatial;
render_mode cull_disabled;
// The filmed cars other than the Bolonez (film_fleet.gd, --reel rigs): videos only, never on a
// player's phone. The body is one smooth shell; what is drawn on it (panel gaps, windows, lamps,
// stripes, stickers) comes from four pictures of the car, from the left, the right, the ends and
// above, drawn at load from its data file at about 1 mm a pixel. Each picture has three layers:
//   *_ink   the colour
//   *_what  red glass, green lamp, blue height (0.5 level, under it a groove)
//   *_skin  red matt, green chrome, blue carbon weave
// Behind the glass a ray march draws the cabin (film_lib.gdshaderinc).
//
// UV.x is the part (film_fleet.gd), UV.y its gloss; COLOR its colour (sRGB).

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"

global uniform float rain;
// 1 in the turntable, which has no city.
uniform float studio = 0.0;
uniform float studio_night = 0.0;
uniform float wet_min = 0.0;
uniform float film_tint = 0.0;
uniform float lamps_on = 1.0;
uniform float brake = 0.0;
uniform float paint_glow = 1.0;
uniform vec3 base_paint : source_color = vec3(1.0);
// The paint itself: 0 gloss, 1 turns to `flip` at a slant (a chameleon wrap), 2 matt, 3 chrome wrap.
uniform int finish = 0;
uniform vec3 flip : source_color = vec3(0.1, 0.8, 0.9);
// Metal flakes in the paint, 0 to 1.
uniform float flake = 0.25;

// The pictures lie over z0..z1 (side, top), -half..half (front, rear, top) and 0..tall.
uniform vec2 pic_z = vec2(-2.3, 2.3);
uniform float pic_half = 1.0;
uniform float pic_tall = 1.5;
uniform sampler2D left_ink : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D left_what : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D left_skin : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D right_ink : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D right_what : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D right_skin : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D front_ink : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D front_what : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D front_skin : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D rear_ink : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D rear_what : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D rear_skin : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D top_ink : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D top_what : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D top_skin : filter_linear_mipmap_anisotropic, repeat_disable;
// Above these heights the nose and the tail are drawn from above.
uniform float front_to = 0.8;
uniform float rear_to = 0.9;
// How much flatter than upright a surface must lie to be drawn from above, and how far round a corner the ends reach.
uniform float side_from = 0.62;

// The wheel openings: (z, y, radius) front and rear.
uniform vec3 arch_f = vec3(-1.3, 0.3, 0.33);
uniform vec3 arch_r = vec3(1.2, 0.3, 0.33);
// The cabin of film_lib is the Bolonez's: where this car's lies and how much smaller it is.
uniform vec3 cabin_at = vec3(0.0);
uniform vec3 cabin_size = vec3(1.0);
uniform vec3 seats : source_color = vec3(0.35, 0.36, 0.40);
uniform float cage = 0.0;
uniform vec3 cage_ink : source_color = vec3(0.9, 0.2, 0.1);

// The wheel: its drawing, its colour, how much of a metal it is, the caliper.
uniform int rim_kind = 0;
uniform vec3 rim_ink : source_color = vec3(0.7);
uniform vec3 rim_edge : source_color = vec3(0.8);
uniform float rim_metal = 1.0;
uniform vec3 caliper : source_color = vec3(0.7, 0.03, 0.02);
uniform vec3 tyre_word : source_color = vec3(0.24);

instance uniform float spin_blur = 0.0;
instance uniform float spin_angle = 0.0;
// The radius of the wheel's face and of its tyre.
instance uniform float rim_r = 0.18;
instance uniform float tyre_r = 0.3;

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
const int P_LAMP = 6;
const int P_MIRROR = 7;
const int P_PAINT = 8;
const int P_CARBON = 9;
const int P_LENS = 10;

#define NIGHT max(lights_on * (1.0 - studio), studio_night)
#define DAY (1.0 - NIGHT)

#include "res://shaders/film_lib.gdshaderinc"

void vertex() {
	rest = CUSTOM0.xyz;
	part_id = UV.x;
	gloss = UV.y;
	tint = srgb_to_linear(COLOR.rgb);
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = mat3(MODEL_MATRIX) * NORMAL;
	mnrm = NORMAL;
	mview = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - VERTEX;
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (PROJECTION_MATRIX[3][3] > 0.5) {
		mview = inverse(mat3(MODEL_MATRIX)) * INV_VIEW_MATRIX[2].xyz;
		// ground.gdshader pulls its layers up to this many metres towards such a camera, which drew the
		// road over the lowest few centimetres of the tyres. The car comes along (never in a shadow map).
		view.z += IN_SHADOW_PASS ? 0.0 : 0.5;
	}
	POSITION = PROJECTION_MATRIX * view;
}

// What a ray from the car sees. By day a bright sky that pales to the horizon, sunlit walls 14 m off
// with windows in them, grey asphalt: the line where they meet is what makes paint look polished.
vec3 surroundings(vec3 at, vec3 r, float rough) {
	float flat_len = length(r.xz) + 1e-4;
	vec2 dir = r.xz / flat_len;
	vec3 w = at + r * min(14.0 / flat_len, 80.0);
	float along = abs(dir.x) > abs(dir.y) ? w.z : w.x;
	float up = clamp(r.y, 0.0, 1.0);
	float soft = mix(0.02, 0.35, rough);

	vec3 day = mix(vec3(0.80, 0.86, 0.93), vec3(0.20, 0.40, 0.78), pow(up, 0.55));
	// A few soft clouds, or a bonnet is one flat blue.
	float cloud = value_noise(r.xz / max(r.y + 0.25, 0.1) * 1.7 + 3.1);
	day = mix(day, vec3(0.95), smoothstep(0.52, 0.78, cloud) * 0.55 * smoothstep(0.05, 0.3, r.y));
	float roofs = 7.0 + 6.0 * hash12(vec2(floor(along / 11.0), 3.0));
	float house = smoothstep(roofs + 2.0 * soft * 10.0, roofs - 2.0 * soft * 10.0, w.y) * smoothstep(0.75, 0.55, up);
	vec2 cell = vec2(along / 2.6, w.y / 3.2);
	vec2 f = abs(fract(cell) - 0.5);
	float pane = (1.0 - smoothstep(0.24 - soft, 0.24 + soft, f.x)) * (1.0 - smoothstep(0.3 - soft, 0.3 + soft, f.y));
	vec3 wall = mix(vec3(0.40, 0.34, 0.27), vec3(0.30, 0.31, 0.33), hash12(vec2(floor(along / 11.0), 9.0)));
	day = mix(day, mix(wall, vec3(0.10, 0.13, 0.17), pane * 0.8), house);
	day = mix(day, vec3(0.13, 0.13, 0.14), smoothstep(0.02, -0.03 - soft * 0.4, r.y));

	if (NIGHT < 0.02) {
		return day;
	}
	vec3 c = studio > 0.5 ? mix(vec3(0.045, 0.03, 0.09), vec3(0.008, 0.01, 0.035), clamp(r.y * 1.4, 0.0, 1.0))
			: mix(glass_sky_bottom, glass_sky_top, clamp(r.y * 1.4, 0.0, 1.0)) * 0.30;
	if (r.y > 0.03) {
		float t = (7.5 - at.y) / r.y;
		vec2 h = at.xz + r.xz * min(t, 70.0);
		vec3 l = lamps_at(h);
		float s = max(l.r, l.b);
		vec3 round_it = 0.25 * (lamps_at(h + vec2(4.0, 0.0)) + lamps_at(h - vec2(4.0, 0.0)) + lamps_at(h + vec2(0.0, 4.0)) + lamps_at(h - vec2(0.0, 4.0)));
		float peak = smoothstep(mix(0.10, 0.0, rough), mix(0.24, 0.40, rough), s - max(round_it.r, round_it.b));
		c += l * (peak * mix(3.4, 1.6, min(rough * 3.0, 1.0)) + 0.10 * min(s, 1.0)) * exp(-t * 0.028) * smoothstep(0.03, 0.12, r.y);
	}
	if (w.y > 0.0 && w.y < 19.0) {
		vec2 id = floor(vec2(along / 2.8, w.y / 3.2));
		vec2 g = abs(fract(vec2(along / 2.8, w.y / 3.2)) - 0.5);
		float lit = step(id.y < 1.0 ? 0.45 : 0.72, hash12(id));
		float p = (1.0 - smoothstep(0.26 - soft, 0.26 + soft, g.x)) * (1.0 - smoothstep(0.3 - soft, 0.3 + soft, g.y));
		vec3 warm = mix(vec3(1.0, 0.66, 0.34), vec3(0.75, 0.85, 1.0), step(0.8, hash12(id + 31.7)));
		warm *= 0.35 + 0.65 * value_noise(vec2(along * 2.1, w.y * 1.4));
		c = mix(c, vec3(0.02, 0.018, 0.03) + 0.10 * lamps_at(w.xz) + warm * lit * p * 0.8, smoothstep(19.0, 15.0, w.y));
	}
	if (r.y < 0.0) {
		vec2 h = at.xz + r.xz * min(at.y / max(-r.y, 0.02), 40.0);
		c = mix(c, vec3(0.012, 0.013, 0.02) + lamps_at(h) * 0.11, smoothstep(0.0, -0.06, r.y));
	}
	return mix(day, c, NIGHT);
}

vec2 side_uv(vec3 p) {
	return vec2((p.z - pic_z.x) / (pic_z.y - pic_z.x), 1.0 - p.y / pic_tall);
}

vec2 end_uv(vec3 p) {
	return vec2(p.x / (2.0 * pic_half) + 0.5, 1.0 - p.y / pic_tall);
}

vec2 top_uv(vec3 p) {
	return vec2(p.x / (2.0 * pic_half) + 0.5, (p.z - pic_z.x) / (pic_z.y - pic_z.x));
}

// The car's own cabin in the Bolonez's measures.
vec3 to_cabin(vec3 p) {
	return (p - cabin_at) / cabin_size;
}

float bars(vec3 p) {
	vec3 q = vec3(abs(p.x), p.yz);
	float d = capsule(q, vec3(0.58, 0.55, 0.48), vec3(0.50, 1.27, 0.48), 0.022);
	d = min(d, capsule(q, vec3(0.50, 1.27, 0.48), vec3(0.0, 1.30, 0.48), 0.022));
	d = min(d, capsule(q, vec3(0.50, 1.27, 0.48), vec3(0.50, 1.25, -0.28), 0.022));
	d = min(d, capsule(q, vec3(0.50, 1.25, -0.28), vec3(0.62, 0.90, -0.72), 0.022));
	d = min(d, capsule(q, vec3(0.50, 1.24, 0.50), vec3(0.52, 0.80, 1.25), 0.022));
	d = min(d, capsule(p, vec3(-0.50, 1.24, 0.48), vec3(0.56, 0.66, 0.48), 0.020));
	return d;
}

vec3 look_inside(vec3 at, vec3 dir_car, mat3 to_world, vec3 street) {
	vec3 p = to_cabin(at);
	vec3 dir = normalize(dir_car / cabin_size);
	float t = 0.01;
	vec2 h = vec2(1.0, 0.0);
	bool hit = false;
	for (int i = 0; i < 56; i++) {
		vec3 q = p + dir * t;
		h = cabin(q);
		if (cage > 0.5) {
			float b = bars(q);
			if (b < h.x) { h = vec2(b, 9.0); }
		}
		if (h.x < 0.002) {
			hit = true;
			break;
		}
		t += max(h.x * 0.9, 0.003);
		// Out through the floor, the roof, the sides or the ends.
		if (t > 0.05 && (q.y > 1.40 || q.y < 0.5 || abs(q.x) > 0.80 || q.z < -1.0 || q.z > 1.95)) {
			break;
		}
	}
	vec3 q = p + dir * t;
	if (!hit && h.x < 0.03 && abs(q.x) < 0.78 && q.y < 1.38) {
		hit = true;  // ran out of steps along a surface
	}
	if (!hit) {
		vec3 out_at = q * cabin_size + cabin_at;
		float clear = 0.0;
		if (abs(q.x) > 0.60) {
			clear = textureLod(left_what, side_uv(out_at), 2.0).r;
		} else {
			clear = textureLod(top_what, top_uv(out_at), 2.0).r;
			if (dir.z > 0.0 && out_at.y < rear_to) { clear = max(clear, textureLod(rear_what, end_uv(out_at), 2.0).r); }
		}
		vec3 wdir = normalize(to_world * dir_car);
		vec3 shut = vec3(0.012) + street * 0.015;
		return mix(shut, surroundings(wpos + to_world * dir_car * 2.0, wdir, 0.35) * 0.60, clear);
	}
	vec2 e = vec2(0.003, 0.0);
	vec3 n = vec3(0.0, 1.0, 0.0);
	vec3 a = vec3(0.10, 0.105, 0.13);
	if (h.y > 8.0) {
		n = normalize(vec3(bars(q + e.xyy), bars(q + e.yxy), bars(q + e.yyx)) - h.x);
		a = cage_ink;
	} else {
		n = normalize(vec3(cabin(q + e.xyy).x, cabin(q + e.yxy).x, cabin(q + e.yyx).x) - h.x);
		a = seats * (0.75 + 0.25 * smoothstep(-0.3, 0.3, sin(q.x * 150.0)));
		if (h.y > 1.5) { a = vec3(0.035, 0.036, 0.042); }
		if (h.y > 2.5) { a = vec3(0.03); }
		if (h.y > 3.5) { a = vec3(0.10, 0.12, 0.10); }
		if (h.y > 4.5) { a = vec3(0.55, 0.33, 0.22); }
		if (h.y > 5.5) { a = mix(vec3(0.16, 0.15, 0.17), vec3(0.5), step(0.5, fract(q.y * 26.0)) * step(q.y, 1.235)); }
		if (h.y > 6.5) { a = vec3(0.10, 0.42, 0.12); }
	}
	vec3 light = street * (0.35 + 0.65 * max(n.y, 0.0) + 0.35 * abs(n.x)) + vec3(0.02, 0.025, 0.05);
	light += DAY * vec3(0.55, 0.58, 0.62) * (0.35 + 0.4 * abs(n.x) + 0.35 * max(n.y, 0.0));
	vec3 to_dial = vec3(-0.355, 0.955, -0.45) - q;
	light += vec3(1.0, 0.52, 0.16) * max(dot(n, normalize(to_dial)), 0.0) * 0.030 / (dot(to_dial, to_dial) + 0.03) * NIGHT;
	return a * light;
}

float box2(vec2 p, vec2 h, float r) {
	vec2 q = abs(p) - h + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float bar2(vec2 p, vec2 a, vec2 b) {
	vec2 e = b - a;
	vec2 w = p - a;
	return length(w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0));
}

// The wheel's face at (angle, radius as a share of its own): x height (m), y how open, z how dark,
// w 1 where it is the edge colour.
vec4 rim_at(float a, float r) {
	const float T = 6.2831853;
	float d = 1.0;  // under 0 is metal
	float h = 0.0;
	float dark = 0.0;
	float edge = 0.0;
	if (rim_kind == 0) {
		// Pressed steel: a ring of slots and a domed chrome cap with a rib.
		float k = T / 10.0;
		float u = (mod(a, k) - k * 0.5) * r;
		d = -box2(vec2(u, r - 0.735), vec2(0.13, 0.055), 0.05);
		h = 0.006 * smoothstep(0.86, 0.80, r) - 0.004 * smoothstep(0.62, 0.56, r);
		edge = 1.0 - smoothstep(0.545, 0.555, r);
		h += edge * 0.022 * (1.0 - r * r / 0.31) + edge * 0.002 * (1.0 - smoothstep(0.01, 0.03, abs(r - 0.36)));
	} else if (rim_kind == 1) {
		// Five broad petals, polished edges round a dark face.
		float k = T / 5.0;
		float u = abs(mod(a, k) - k * 0.5) * r;
		float wide = mix(0.115, 0.265, smoothstep(0.22, 0.86, r)) * smoothstep(1.06, 0.84, r) + 0.012;
		d = min(max(u - wide, r - 0.965), min(r - 0.30, 1.0));
		d = max(d, -(1.0 - r) * 0.0);
		h = -0.010 * smoothstep(-0.05, 0.0, d) + 0.004 * (1.0 - smoothstep(0.0, 0.05, u));
		edge = smoothstep(-0.040, -0.030, d);
	} else if (rim_kind == 2) {
		// A cross-spoke basket: two sets of bars leaning against each other.
		float n = 16.0;
		float k = T / n;
		float lean = (r - 0.32) * 1.15;
		float u1 = abs(mod(a + lean * k * 1.5, k) - k * 0.5) * r;
		float u2 = abs(mod(a - lean * k * 1.5, k) - k * 0.5) * r;
		d = min(min(u1, u2) - 0.024, r - 0.33);
		d = min(d, 0.94 - r);
		h = -0.005 * smoothstep(-0.018, 0.0, d);
		edge = 1.0 - smoothstep(0.16, 0.17, r);
		h += 0.006 * edge;
	} else if (rim_kind == 3) {
		// Six straight spokes with a groove down each.
		float k = T / 6.0;
		float u = abs(mod(a, k) - k * 0.5) * r;
		d = min(u - mix(0.105, 0.075, r), r - 0.27);
		d = min(d, 0.90 - r);
		h = -0.006 * smoothstep(-0.03, 0.0, d) - 0.003 * (1.0 - smoothstep(0.018, 0.028, u)) * smoothstep(0.42, 0.48, r);
	} else {
		// A blower disc: closed, twenty raked fins.
		float k = T / 20.0;
		float u = (mod(a + r * 0.7, k) - k * 0.5) * r;
		d = -box2(vec2(u, r - 0.66), vec2(0.020 + 0.02 * r, 0.20), 0.02);
		h = 0.007 * smoothstep(-0.10, 0.06, u) * smoothstep(0.95, 0.88, r) * smoothstep(0.36, 0.44, r);
		edge = 1.0 - smoothstep(0.30, 0.31, r);
	}
	if (rim_kind > 0) {
		// Bolts in their wells round a cap.
		float kb = T / 5.0;
		float qa = mod(a + 0.3, kb) - kb * 0.5;
		float bolt = length(vec2(sin(qa) * r, cos(qa) * r - 0.225));
		h += 0.005 * (1.0 - smoothstep(0.026, 0.034, bolt)) - 0.004 * (1.0 - smoothstep(0.046, 0.056, bolt));
		dark += 0.8 * (1.0 - smoothstep(0.044, 0.054, bolt)) * smoothstep(0.026, 0.034, bolt);
		dark += 0.7 * (1.0 - smoothstep(0.004, 0.012, abs(r - 0.135)));
	}
	return vec4(h, smoothstep(-0.006, 0.006, d), dark, edge);
}

float weave(vec2 p) {
	vec2 g = p / 0.0045;
	float twill = mod(floor(g.x) + floor(g.y), 4.0);
	float px = max(fwidth(g.x), fwidth(g.y));
	return mix(step(1.5, twill), 0.5, smoothstep(0.35, 0.9, px));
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
	float on = NIGHT;
	float wet = max(rain, wet_min);
	vec3 street = lamps_at(wpos.xz) * on;

	vec3 col = tint;
	vec3 em = vec3(0.0);
	float coat = gloss;
	float rough = 0.12;
	float beads = 1.0;
	vec3 metal = vec3(0.0);
	float height = 0.0;
	float px = max(length(fwidth(rest)), 1e-5);
	float painted = 0.0;
	float matt = 0.0;
	float glass = 0.0;
	float carbon = 0.0;

	if (part == P_BODY) {
		vec3 a = rest.z < (arch_f.x + arch_r.x) * 0.5 ? arch_f : arch_r;
		if (ax > 0.42 && rest.y < a.y + a.z && length(vec2(rest.z - a.x, max(rest.y - a.y, 0.0))) < a.z) {
			discard;
		}
		vec4 ink;
		vec3 what;
		vec3 skin;
		vec3 an = abs(n);
		// The slope to a lamp's inside: what lies behind the lens moves against the eye.
		vec2 deep = vec2(0.0);
		if (an.x > side_from && an.x > an.z * 0.9) {
			vec2 uv = side_uv(rest);
			if (side < 0.0) {
				ink = texture(left_ink, uv);
				what = texture(left_what, uv).rgb;
				skin = texture(left_skin, uv).rgb;
			} else {
				ink = texture(right_ink, uv);
				what = texture(right_what, uv).rgb;
				skin = texture(right_skin, uv).rgb;
			}
		} else if (rest.z < 0.0 && rest.y < front_to && an.z > 0.30) {
			vec2 uv = end_uv(rest);
			what = texture(front_what, uv).rgb;
			deep = -v.xy / max(abs(v.z), 0.35) * 0.030 * what.g / vec2(2.0 * pic_half, -pic_tall);
			ink = texture(front_ink, uv + deep);
			skin = texture(front_skin, uv).rgb;
		} else if (rest.z > 0.0 && rest.y < rear_to && an.z > 0.30) {
			vec2 uv = end_uv(rest);
			what = texture(rear_what, uv).rgb;
			deep = -v.xy / max(abs(v.z), 0.35) * 0.018 * what.g / vec2(2.0 * pic_half, -pic_tall);
			ink = texture(rear_ink, uv + deep);
			skin = texture(rear_skin, uv).rgb;
		} else {
			vec2 uv = top_uv(rest);
			ink = texture(top_ink, uv);
			what = texture(top_what, uv).rgb;
			skin = texture(top_skin, uv).rgb;
		}
		col = ink.rgb;
		glass = what.r;
		float lamp = what.g;
		matt = skin.r;
		carbon = skin.b;
		painted = (1.0 - glass) * (1.0 - lamp) * (1.0 - skin.g);
		coat = mix(1.0, 0.16, matt);
		rough = mix(0.10, 0.6, matt);
		height = (what.b - 0.5) * 0.012;
		coat *= mix(1.0, smoothstep(0.1, 0.45, what.b), 1.0 - glass);
		if (skin.g > 0.01) {
			metal = mix(vec3(0.0), vec3(0.86, 0.88, 0.91), skin.g);
			col = mix(col, vec3(0.10), skin.g);
		}
		em = col * paint_glow * 0.62 * mix(0.62, 1.0, smoothstep(0.25, 0.9, rest.y)) * on * painted;
		// Lamps: lit from inside by night, a pale reflector by day.
		vec3 lit = col * (2.4 + 2.2 * smoothstep(0.55, 0.95, min(col.r, min(col.g, col.b))));
		if (rest.z > 0.0) {
			lit = col * (1.1 + 2.2 * brake * step(col.g, col.r * 0.35));
		}
		em = mix(em, lit * lamps_on * on + col * 0.10 * (1.0 - on) + lit * brake * step(0.0, rest.z) * 0.6 * (1.0 - on), lamp);
		// Fluted lenses.
		float fine = 1.0 - smoothstep(0.0012, 0.004, px);
		height += lamp * 0.0004 * sin(rest.x * 900.0) * fine;
		if (glass > 0.01) {
			vec3 gem = look_inside(rest, -v, to_world, street * 0.8 + vec3(0.02) * on);
			gem *= vec3(0.80, 0.90, 0.88);
			gem *= (1.0 - film_tint) * (1.0 - film_tint);
			// The picture under the glass: a sunstrip or a sticker is opaque there (its `what` is no glass).
			em = mix(em, gem, glass);
			col = mix(col, vec3(0.0), glass);
			coat = mix(coat, 1.30, glass);
			rough = mix(rough, 0.02, glass);
		}
		float low = smoothstep(0.34, 0.12, rest.y) * step(0.6, ax);
		col = mix(col, vec3(0.05, 0.045, 0.04), low * 0.35 * value_noise(rest.zy * vec2(9.0, 26.0)));
	} else if (part == P_PAINT) {
		painted = 1.0;
		coat = 1.0;
		em = col * paint_glow * 0.62 * on;
	} else if (part == P_CARBON) {
		carbon = 1.0;
		coat = 1.0;
	} else if (part == P_PLASTIC) {
		float grain = value_noise(rest.xy * 700.0 + rest.z * 500.0);
		height += 0.00005 * grain * (1.0 - smoothstep(0.0008, 0.003, px));
		col *= (0.85 + 0.4 * max(n.y, 0.0)) * (0.9 + 0.2 * grain);
		coat = 0.35;
		rough = 0.45;
		beads = 0.5;
	} else if (part == P_TYRE) {
		vec2 q = vec2(rest.z, rest.y);
		float r = length(q);
		float a = atan(q.y, q.x);
		float still = 1.0 - smoothstep(0.02, 0.12, spin_blur);
		float wall = tyre_r - rim_r;
		float s = (r - rim_r) / wall;
		if (s < 0.90) {
			// The side wall: rings and raised words.
			height += 0.0012 * (1.0 - smoothstep(0.02, 0.06, abs(s - 0.82))) + 0.0010 * (1.0 - smoothstep(0.02, 0.05, abs(s - 0.30)));
			float letters = step(0.35, value_noise(vec2(a * 26.0, 3.0))) * step(abs(s - 0.58), 0.13) * step(0.35, sin(a * 2.0));
			height += 0.0010 * letters * still;
			col = mix(col, tyre_word, letters * still * 0.9);
		} else {
			float groove = min(abs(gloss - 0.30), min(abs(gloss - 0.5), abs(gloss - 0.70)));
			float block = abs(fract(a * 72.0 / 6.2831853 + abs(gloss - 0.5) * 2.5) - 0.5);
			col *= mix(0.25, 1.0, smoothstep(0.018, 0.03, groove));
			col *= mix(1.0, mix(0.35, 1.0, smoothstep(0.06, 0.12, block)), still);
		}
		em = col * (0.16 * on + 0.5 * street);
		coat = 0.30;
		rough = 0.5;
		beads = 0.0;
	} else if (part == P_RIM) {
		vec2 q = vec2(rest.z, rest.y) / rim_r;
		float r = length(q);
		float a = atan(q.y, q.x);
		vec2 slant = -vec2(v.z, v.y) / max(abs(v.x), 0.25);
		vec4 sum = vec4(0.0);
		float sr = 0.0;
		float wall = 0.0;
		const int N = 8;
		const int DEEP = 6;
		for (int i = 0; i < N; i++) {
			float turn = spin_blur * ((float(i) + 0.5) / float(N) - 0.5);
			vec4 face = rim_at(a + turn, r);
			sum += face;
			sr += rim_at(a + turn, r + 0.01).x;
			if (face.y > 0.5) {
				for (int d = 1; d <= DEEP; d++) {
					vec2 p = q + slant * 0.026 / rim_r * float(d) / float(DEEP);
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
		n = normalize(n - vec3(0.0, rad.y, rad.x) * (sr - sum.x) / (0.01 * rim_r) * (1.0 - still));
		float shown = (1.0 - sum.y) * (1.0 - min(sum.z, 1.0));
		vec3 ink = mix(rim_ink, rim_edge, sum.w);
		float met = max(rim_metal, sum.w);
		// The brake is drawn for a 0.155 m face.
		vec3 b = brake_at((q + slant * 0.050 / rim_r) * 0.150, spin_angle, px);
		b = mix(b, caliper * dot(b, vec3(1.0)) * 1.5, step(b.g * 3.0, b.r));
		float lit = 0.35 * on + 0.22 * DAY;
		vec3 behind = b * (lit + 1.1 * street.r);
		behind = mix(behind, ink * 0.25 * (lit + street.r), wall / max(sum.y, 0.05));
		metal = ink * 1.05 * shown * met;
		col = ink * shown * mix(1.0, 0.45, met);
		em = ink * (0.13 * on + 0.16 * DAY) * shown + behind * sum.y;
		coat = (1.0 - sum.y) * mix(0.8, 1.0, met);
		rough = 0.18;
		beads = still * (1.0 - sum.y);
	} else if (part == P_CHROME) {
		metal = tint;
		col = tint * 0.2;
		rough = 0.04;
	} else if (part == P_LAMP) {
		// A lens over a bright bowl: `gloss` says how bright it burns.
		float rim = clamp(dot(n, v), 0.0, 1.0);
		float fine = 1.0 - smoothstep(0.0012, 0.004, px);
		float ribs = sin(rest.x * 700.0) * fine;
		em = tint * (0.30 + 0.08 * ribs) * DAY + tint * gloss * (0.8 + 2.6 * rim * rim) * (0.9 + 0.1 * ribs) * lamps_on * on;
		col = tint * 0.55;
		height += 0.0003 * ribs;
		coat = 1.0;
		rough = 0.03;
	} else if (part == P_LENS) {
		// Clear or coloured glass that is not lit.
		col = tint * 0.5;
		coat = 1.2;
		rough = 0.03;
	} else if (part == P_MIRROR) {
		metal = vec3(0.75, 0.80, 0.85);
		col = vec3(0.01);
		rough = 0.02;
	} else if (part == P_SOLID) {
		if (gloss > 0.85) {
			em += col * 0.22 * on;
		}
		if (abs(n.z) > 0.7 && min(col.r, min(col.g, col.b)) > 0.5) {
			em += col * vec3(1.0, 0.92, 0.78) * 0.22 * on;  // the plate under its own lamps
		}
	}
	vec3 back = rest.z < 0.0 ? arch_f : arch_r;
	if ((part == P_SOLID || part == P_PLASTIC) && length(rest.zy - back.xy) < back.z * 1.1) {
		beads = 0.0;
	}
	if (carbon > 0.01) {
		float w = weave(abs(n.y) > 0.6 ? rest.xz : (abs(n.x) > 0.6 ? rest.zy : rest.xy));
		col = mix(col, mix(vec3(0.012), vec3(0.045, 0.046, 0.050), w), carbon);
		em *= 1.0 - carbon * 0.9;
		painted *= 1.0 - carbon;
	}
	if (inside && part != P_TYRE && part != P_LAMP) {
		col = vec3(0.012);
		em = vec3(0.0);
		coat = 0.0;
		beads = 0.0;
		metal = vec3(0.0);
		painted = 0.0;
	}

	vec3 wn = normalize(to_world * n);
	if (height != 0.0) {
		vec3 dx = dFdx(wpos);
		vec3 dy = dFdy(wpos);
		vec3 r1 = cross(dy, wn);
		vec3 r2 = cross(wn, dx);
		float det = dot(dx, r1);
		vec3 grad = sign(det) * (dFdx(height) * r1 + dFdy(height) * r2) / max(abs(det), 1e-9);
		grad *= min(1.0, 1.1 / max(length(grad), 1e-4)) * (1.0 - smoothstep(0.0025, 0.007, px));
		wn = normalize(wn - grad);
	}

	float film = 0.0;
	if (wet > 0.01 && beads > 0.01) {
		vec3 an = abs(n);
		vec2 p;
		vec3 tu = vec3(1.0, 0.0, 0.0);
		vec3 tv = vec3(0.0, 1.0, 0.0);
		bool level_face = an.y > max(an.x, an.z);
		if (level_face) {
			p = rest.xz;
			tv = vec3(0.0, 0.0, 1.0);
		} else if (an.x > an.z) {
			p = vec2(rest.z, rest.y);
			tu = vec3(0.0, 0.0, 1.0);
		} else {
			p = vec2(rest.x, rest.y);
		}
		float amount = clamp(wet * 1.9, 0.0, 1.0);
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
		wn = normalize(wn + to_world * (tu * dr.x + tv * dr.y) * 0.75);
		film = dr.z;
		em *= 1.0 - 0.35 * film - (level_face ? 0.0 : 0.5 * dr.y);
		vec2 at_drop = dr.xy / max(film, 0.05) - vec2(-0.32, 0.42);
		em += (street * 0.9 + vec3(0.22, 0.24, 0.30)) * film * beads * (1.0 - smoothstep(0.12, 0.46, length(at_drop)));
		coat = mix(coat, max(coat, 1.0), film);
		rough = mix(rough, 0.03, film);
		coat = max(coat, 0.55 * amount * step(0.01, coat));
	}

	vec3 wv = normalize(to_world * v);
	float nv = clamp(dot(wn, wv), 0.0, 1.0);
	float fres = 0.05 + 0.95 * pow(1.0 - nv, 5.0);
	if (painted > 0.01) {
		if (finish == 1) {
			// The wrap turns: one colour face on, the other at a slant.
			float turn = smoothstep(0.80, 0.30, nv);
			float light = dot(col, vec3(0.33));
			// Only the wrap itself turns, not the stickers on it.
			float own = 1.0 - smoothstep(0.03, 0.12, distance(col, base_paint));
			col = mix(col, flip * max(light * 2.6, 0.35), turn * own * painted);
			em = mix(em, col * 0.5 * on, turn * own * painted);
		} else if (finish == 3) {
			metal = max(metal, col * painted);
		}
		if (flake > 0.0 && finish != 2) {
			float f = hash12(floor(rest.zy * 900.0) + floor(rest.x * 900.0) * 7.0);
			col *= 1.0 + flake * (f - 0.45) * 1.2 * (1.0 - smoothstep(0.0008, 0.003, px)) * painted;
		}
	}
	vec3 env = surroundings(wpos, reflect(-wv, wn), rough);
	vec3 refl = metal.r + metal.g + metal.b > 0.02 ? env * metal * mix(1.0, 1.4, fres) * mix(1.0, 1.6, on) : env * fres * coat * mix(1.15, 1.7, on);
	if (painted > 0.01) {
		// Street light on strong paint keeps the paint's colour at night.
		vec3 hue = col / max(max(col.r, max(col.g, col.b)), 0.05);
		refl *= mix(vec3(1.0), mix(vec3(0.5), hue, 0.7), painted * (1.0 - film) * on * 0.7);
	}
	refl *= 1.0 + 1.5 * film;
	refl *= mix(0.30, 1.0, smoothstep(0.08, 0.45, wpos.y - NODE_POSITION_WORLD.y));
	if (part == P_SOLID || part == P_PLASTIC || part == P_CHROME) {
		refl *= length(rest.zy - back.xy) < back.z && ax < 0.9 && rest.y < back.y + back.z ? 0.2 : 1.0;
	}

	ALBEDO = col;
	ROUGHNESS = mix(0.8, 0.22, clamp(coat, 0.0, 1.0));
	SPECULAR = 0.5 * DAY * clamp(coat, 0.0, 1.0) * (1.0 - glass * 0.5);
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	EMISSION = em + refl + col * street * 1.4;
}
