shader_type spatial;
// The filming splash (film_splash.gd, --film-splash; videos at Max only, never on a phone): the water
// a wheel throws up on a wet street. Every card is worked out from its age in seconds alone, so a take
// looks the same at 30 or 240 frames a second.
// mode 0: droplets, streaks from where a drop was when the shutter opened to where it is now;
// mode 1: the mist hanging behind a wheel, soft cards that grow, slow down and fade;
// mode 2: the wet track on the road, a strip a wheel has pressed, with small waves in standing water.
// Water has no colour of its own: it shines with the blurred street round it, plus the car's own red
// tail lamps close behind the car and the headlights close before it.
// An instance: MODEL_MATRIX[3] the contact point, [0] sideways and out (mode 2: across), [1] the car's
// velocity (mode 2: along), [2] = (standing water 0..1, front wheel 1 / rear 0, half the car's length left behind
// the wheel); INSTANCE_CUSTOM = (birth, strength, random, the car's lamps on 0..1).
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;

#include "res://shaders/common.gdshaderinc"

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
global uniform float daylight;

uniform int mode = 0;
uniform float clock = 0.0;
uniform float tick = 0.0083;  // s between two births at one wheel: a card's drops fill the gap
uniform float shutter = 0.01;
uniform float strength = 1.0;

varying vec3 lit;
varying float power;
varying vec3 wide;  // mode 2: metres across, metres along, age in seconds
varying float depth_v;

// Where a drop thrown at `v` is after t seconds, slowed by the air and pulled down.
vec3 flight(vec3 v, float t, float drag) {
	float f = (1.0 - exp(-drag * t)) / drag;
	return v * f + vec3(0.0, -9.8 / drag * (t - f), 0.0);
}

// The depth of a point pulled `m` metres to the lens. ground.gdshader pulls the road's layers up to
// 0.46 m, so water on the road or low over it has to come as far or the asphalt hides it.
float nearer(vec4 v, mat4 projection, float m) {
	vec4 n = projection * vec4(v.xy, min(v.z + m, -0.1), 1.0);
	return n.z / n.w;
}

void vertex() {
	vec3 seed = fract(VERTEX + INSTANCE_CUSTOM.b * vec3(1.0, 1.618, 2.414));
	vec2 more = fract(UV2 + INSTANCE_CUSTOM.b * vec2(3.303, 4.236));
	vec3 out_dir = MODEL_MATRIX[0].xyz;
	vec3 car = MODEL_MATRIX[1].xyz;
	float pool = MODEL_MATRIX[2].x;
	float front = MODEL_MATRIX[2].y;
	float tail = MODEL_MATRIX[2].z;
	vec3 at = MODEL_MATRIX[3].xyz;
	float age = clock - INSTANCE_CUSTOM.r;
	float v = length(car);
	vec3 ahead = car / max(v, 0.01);
	float a = INSTANCE_CUSTOM.g * step(0.0, age);
	lit = vec3(0.0);
	wide = vec3(0.0);
	vec4 c = vec4(2.0, 2.0, 2.0, 1.0);
	depth_v = 0.0;
	float unit = VIEWPORT_SIZE.y / 1920.0;
	// Only a view from above looks through the pull; from low down it would show drops through the car.
	float pull = 0.48 * smoothstep(0.12, 0.6, INV_VIEW_MATRIX[2].y);
	// How far the car has gone on: its tail lamps redden only the water just behind it.
	float behind = v * age - tail;
	vec3 red = vec3(1.0, 0.09, 0.05) * INSTANCE_CUSTOM.a * exp(-max(behind, 0.0) / 2.2) * smoothstep(-0.7, 0.1, behind);
	if (mode == 0) {
		float t = age - seed.y * tick;
		// Two throws: the fan pressed out sideways, low, and the drops the tread carries up behind.
		bool fan = more.x < mix(0.45, 0.72, max(front, pool));
		float s = clamp(v / 14.0, 0.0, 1.5);
		vec3 dir;
		if (fan) {
			float up = seed.x * seed.x;
			dir = out_dir * mix(0.8, mix(2.4, 7.0, pool), more.y) * s
					+ vec3(0.0, mix(0.4, mix(1.4, 4.6, pool), up) * s, 0.0)
					+ car * mix(0.12, 0.42, seed.z);
		} else {
			// The tread lets go at up to 26 degrees round the tyre; the arch stops what is higher.
			float th = 0.46 * sqrt(seed.x);
			dir = car * (1.0 - cos(th)) + vec3(0.0, v * sin(th) * mix(0.45, 0.8, seed.z), 0.0)
					+ out_dir * (more.y - 0.4) * 1.3 * s;
		}
		float life = mix(0.26, 0.62, seed.z) * mix(1.0, 1.3, pool * float(fan));
		vec3 start = at + out_dir * (seed.x - 0.5) * 0.16 - ahead * (seed.y * tick * v + 0.1) + vec3(0.0, 0.03, 0.0);
		vec3 p = start + flight(dir, max(t, 0.0), 1.6);
		vec3 q = start + flight(dir, max(t - shutter, 0.0), 1.6);
		a *= step(0.0, t) * smoothstep(1.0, 0.55, t / life) * step(at.y, p.y);
		vec4 v1 = VIEW_MATRIX * vec4(p, 1.0);
		vec4 v0 = VIEW_MATRIX * vec4(q, 1.0);
		vec4 c1 = PROJECTION_MATRIX * v1;
		vec4 c0 = PROJECTION_MATRIX * v0;
		if (a > 0.004 && c1.w > 0.05 && c0.w > 0.05) {
			float ppm = 0.5 * VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1][1]) / c1.w;
			vec2 p1 = c1.xy / c1.w * VIEWPORT_SIZE * 0.5;
			vec2 p0 = c0.xy / c0.w * VIEWPORT_SIZE * 0.5;
			vec2 along = p1 - p0;
			float l = length(along);
			vec2 d = l > 0.01 ? along / l : vec2(0.0, 1.0);
			float real_w = mix(0.002, 0.01, pow(fract(more.y * 7.31 + seed.x), 5.0)) * ppm;
			float w = clamp(real_w, 1.25 * unit, 9.0 * unit);
			vec2 pos = mix(p0 - d * w * 0.6, p1 + d * w * 0.6, UV.y) + vec2(-d.y, d.x) * (UV.x - 0.5) * (w + 1.0) * 1.6;
			c = vec4(pos / (VIEWPORT_SIZE * 0.5) * c1.w, nearer(v1, PROJECTION_MATRIX, pull) * c1.w, c1.w);
			// A drop thinner than the line drawn for it gives only its own share of light.
			power = a * strength * clamp(real_w / w, 0.3, 1.0) * mix(0.5, 1.0, seed.x);
		}
		lit = red * 0.22;
	} else if (mode == 1) {
		float life = mix(0.55, 1.05, seed.z) * mix(1.0, 1.25, pool) * mix(1.0, 0.55, front);
		float t = age - seed.y * tick;
		float k = t / life;
		// Before a front wheel in deep water it is the pressed sheet itself: low, fast, outwards.
		vec3 dir = car * mix(0.22, 0.5, seed.x) + out_dir * mix((more.x - 0.25) * 1.5, mix(1.5, 4.5, more.x), front)
				+ vec3(0.0, mix(0.35, 1.25, more.y) * mix(1.0, 1.3, front), 0.0);
		float f = (1.0 - exp(-2.6 * max(t, 0.0))) / 2.6;
		float size = mix(0.16, mix(0.8, 1.15, seed.x) * mix(1.0, 0.6, front), sqrt(clamp(k, 0.0, 1.0)));
		vec3 p = at - ahead * (seed.y * tick * v + 0.15) + dir * f + vec3(0.0, 0.1 + size * 0.3, 0.0);
		a *= step(0.0, t) * smoothstep(0.0, 0.12, k) * pow(clamp(1.0 - k, 0.0, 1.0), 1.6);
		vec4 vp = VIEW_MATRIX * vec4(p, 1.0);
		float turn = seed.x * TAU + t * (more.x - 0.5) * 1.4;
		vec2 o = (UV - 0.5) * 2.0 * size;
		vp.xy += mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * o * vec2(1.25, 0.85);
		if (a > 0.003) {
			c = PROJECTION_MATRIX * vp;
			c.z = nearer(vp, PROJECTION_MATRIX, pull) * c.w;
			depth_v = vp.z + pull;
			// A card the lens is inside of would flash over the whole picture.
			a *= smoothstep(0.5, 1.8, -vp.z) + step(0.5, abs(PROJECTION_MATRIX[3][3]));
			power = clamp(a, 0.0, 1.0) * strength;
		}
		lit = red;
		wide.x = seed.x * 17.0 + more.y * 5.0;
	} else {
		// across: MODEL_MATRIX[0] is half the strip's width, along: [1] its length.
		float hold = mix(2.4, 1.5, pool);
		a *= smoothstep(hold, hold * 0.25, age);
		vec3 p = at + out_dir * (UV.x - 0.5) * 2.0 + car * UV.y + vec3(0.0, 0.03, 0.0);
		vec4 vp = VIEW_MATRIX * vec4(p, 1.0);
		if (a > 0.003) {
			c = PROJECTION_MATRIX * vp;
			c.z = nearer(vp, PROJECTION_MATRIX, 0.5) * c.w;
			power = a * strength;
		}
		wide = vec3((UV.x - 0.5) * 2.0 * length(out_dir), MODEL_MATRIX[2].y + UV.y * v, age);
		lit = vec3(pool, 0.0, 0.0);
	}
	POSITION = c;
}

void fragment() {
	vec3 round_it = textureLod(screen_tex, SCREEN_UV, 5.0).rgb;
	vec3 street = textureLod(screen_tex, SCREEN_UV, 7.0).rgb;
	vec3 sky = mix(vec3(0.05, 0.058, 0.08), vec3(0.6, 0.64, 0.7), daylight);
	vec3 glow = min(round_it * 0.9 + street * 1.0, vec3(1.4));
	// White water: most of the colour round it is lost in many small drops (a red car made it pink).
	glow = mix(vec3(dot(glow, vec3(0.3, 0.55, 0.15))) * vec3(0.94, 0.99, 1.08), glow, 0.35) + sky;
	if (mode == 0) {
		float x = (UV.x - 0.5) * 2.0;
		float al = exp(-x * x * 3.0) * smoothstep(0.0, 0.4, UV.y) * smoothstep(1.0, 0.85, UV.y) * power;
		al = clamp(al, 0.0, 0.95);
		ALBEDO = (glow * 1.05 + lit) * al;
		ALPHA = al * 0.7;
	} else if (mode == 1) {
		vec2 o = (UV - 0.5) * 2.0;
		float r = dot(o, o);
		float puff = smoothstep(1.0, 0.0, r);
		puff *= 0.35 + 0.95 * value_noise(o * 2.6 + wide.x) * (0.6 + 0.6 * value_noise(o * 6.5 + wide.x * 2.0));
		// Fades into the road and the car instead of cutting them with a line.
		vec4 b = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, textureLod(depth_tex, SCREEN_UV, 0.0).r, 1.0);
		puff *= smoothstep(0.0, 0.35, depth_v - b.z / b.w);
		float al = clamp(puff * power, 0.0, 0.8);
		ALBEDO = (glow * 0.85 + lit * 0.4) * al;
		ALPHA = al * 0.75;
	} else {
		float pool = lit.x;
		float s = abs(wide.x);
		float age = wide.z;
		float px = fwidth(wide.x) + 0.004;
		// The pressed band: the tyre pushed the water film aside, so the road under it shines less.
		float ragged = value_noise(vec2(wide.x * 9.0, wide.y * 1.7));
		float band = smoothstep(0.115 + px, 0.085 - px * 0.5, s + (ragged - 0.5) * 0.03);
		float dark = band * mix(0.5, 0.3, pool) * (0.7 + 0.5 * ragged);
		// The water it pushed: a bright broken lip on both sides that settles back.
		float lip = exp(-pow(abs(s - 0.13 - 0.04 * age) / (0.018 + 0.03 * age + px), 2.0)) * exp(-age * 2.6) * smoothstep(0.05, 0.95, value_noise(vec2(wide.y * 3.7, sign(wide.x) * 4.0 + 20.0)) + 0.05);
		// In standing water waves run out from the wheel's path.
		float front_w = 0.12 + 0.75 * age;
		float wave = sin((s - front_w) * 34.0 + (value_noise(vec2(wide.y * 1.3, 2.0)) - 0.5) * 3.0);
		float ripple = pool * smoothstep(0.3, 1.0, wave) * smoothstep(front_w + 0.03, front_w - 0.05, s) * smoothstep(front_w - 0.55, front_w - 0.05, s)
				* exp(-age * 1.9) * smoothstep(0.62, 0.45, s) * smoothstep(0.05, 0.012, px);
		vec3 shine = min(textureLod(screen_tex, SCREEN_UV, 4.0).rgb * 1.6 + street * 0.6, vec3(1.2)) + sky * 0.35;
		ALBEDO = shine * (lip * 0.42 + ripple * 0.42) * power;
		ALPHA = clamp(dark * power, 0.0, 0.8);
	}
}
