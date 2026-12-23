// What the filmed cars' two shaders share (film_car.gdshader the Bolonez, film_fleet.gdshader the
// others): the lamps' light, water on the body, the cabin a ray meets, the brake behind a wheel.
// Videos only, left out of every export. The including shader declares `studio`, 1 in a turntable.

vec3 lamps_at(vec2 xz) {
	if (studio > 0.5) {
		vec2 q = vec2(abs(xz.x) - 5.5, mod(xz.y + 3.0, 16.0) - 8.0);
		return STREET_WARM * exp(-dot(q, q) / 14.0);
	}
	return lamp_light(xz);
}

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
