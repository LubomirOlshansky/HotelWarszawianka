// What the filmed cars share (film_tt.gdshader, film_maluch.gdshader): outlines drawn as distances, and the
// street, the snow and the fireworks alight now as car paint mirrors them. Videos only. Needs common.gdshaderinc
// and night.gdshaderinc before it.

const int BURSTS = 6;
// xyz the place a shell broke, w its radius; rgb its colour, a its age in seconds.
uniform vec4 burst_at[6];
uniform vec4 burst_col[6];
// 1 in the turntable, which has no city.
uniform float studio = 0.0;

float seg(vec2 p, vec2 a, vec2 b) {
	vec2 e = b - a;
	vec2 w = p - a;
	return length(w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0));
}

float rrect(vec2 p, vec2 c, vec2 h, float r) {
	vec2 q = abs(p - c) - h + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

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
