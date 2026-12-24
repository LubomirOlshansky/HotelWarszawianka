shader_type spatial;
// The filming fireworks (film_fireworks.gd, --film-fireworks; reels only, never on a phone).
// One instance is one star or one rocket, and everything about it comes from its age in seconds, so
// a take looks the same at 30 or 60 frames a second and every time it is filmed.
// mode 0: a spark, a ribbon laid along the last `tail` seconds of its flight;
// mode 1: the flash and the glow in the air round a break;
// mode 2: the smoke a break leaves, lit by whatever is burning now.
// An instance: MODEL_MATRIX[3] where it starts, [0] its velocity (mode 1 and 2: [0].x the size),
// [1] and [2] the first and the last colour; INSTANCE_CUSTOM = (birth, life, air drag, tail);
// COLOR = (width in metres / 4, twinkle, pull of gravity / 4, random).
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;

uniform int mode = 0;
uniform float clock = 0.0;
uniform float gain = 1.0;
uniform float min_px = 1.3;
uniform vec3 wind = vec3(1.6, 0.0, 0.7);
uniform vec3 burning = vec3(0.0);  // mode 2: the light of the breaks alight now

varying vec2 at;
varying flat float tail_s;
varying flat vec3 tint_a;
varying flat vec3 tint_b;
varying flat vec4 life;  // share of the life gone, twinkle, random, age in seconds

vec3 flight(vec3 v, float t, float drag, float pull) {
	float f = (1.0 - exp(-drag * t)) / drag;
	return v * f + vec3(0.0, -9.8 * pull / drag * (t - f), 0.0) + wind * (t - f);
}

void vertex() {
	float age = clock - INSTANCE_CUSTOM.r;
	float span = INSTANCE_CUSTOM.g;
	vec3 from = MODEL_MATRIX[3].xyz;
	tint_a = MODEL_MATRIX[1].xyz;
	tint_b = MODEL_MATRIX[2].xyz;
	life = vec4(clamp(age / span, 0.0, 1.0), COLOR.g, COLOR.a, age);
	at = UV;
	tail_s = INSTANCE_CUSTOM.a;
	POSITION = vec4(2.0, 2.0, 2.0, 1.0);
	if (mode == 0) {
		float tail = INSTANCE_CUSTOM.a;
		if (age > 0.0 && age < span + tail) {
			float pull = COLOR.b * 1.6;
			float drag = INSTANCE_CUSTOM.b;
			// The head stops at the end of the life and the tail runs into it.
			float head = min(age, span);
			float t = clamp(age - UV.x * tail, 0.0, head);
			float t2 = max(t - 0.04, 0.0);
			float t1 = t2 + 0.04;
			vec4 p = PROJECTION_MATRIX * VIEW_MATRIX * vec4(from + flight(MODEL_MATRIX[0].xyz, t, drag, pull), 1.0);
			vec4 a = PROJECTION_MATRIX * VIEW_MATRIX * vec4(from + flight(MODEL_MATRIX[0].xyz, t1, drag, pull), 1.0);
			vec4 b = PROJECTION_MATRIX * VIEW_MATRIX * vec4(from + flight(MODEL_MATRIX[0].xyz, t2, drag, pull), 1.0);
			if (min(p.w, min(a.w, b.w)) > 0.0) {
				vec2 half_px = VIEWPORT_SIZE * 0.5;
				vec2 along = (a.xy / a.w - b.xy / b.w) * half_px;
				float l = length(along);
				along = l > 0.0001 ? along / l : vec2(0.0, 1.0);
				// A tail is thinner towards its end.
				float w = COLOR.r * 4.0 * abs(PROJECTION_MATRIX[1][1]) / p.w * half_px.y;  // [1][1] is negative on Vulkan
				w = max(w * mix(1.0, 0.35, UV.x), min_px * half_px.y / 480.0);  // as thick in the picture at any size
				w = drag > 3.0 ? w : min(w, 2.1 * half_px.y / 480.0);  // a break close by stays drawn in lines; figures may be fat
				vec2 side = vec2(-along.y, along.x) * (UV.y * 2.0 - 1.0) * w;
				if (UV.x <= 0.0) {
					side += along * w;  // a round head
				}
				// A star that hangs still has no trail to draw it along: a dot instead.
				side -= along * w * 2.0 * UV.x * smoothstep(1.0, 0.0, l);
				p.xy += side / half_px * p.w;
				POSITION = p;
			}
		}
	} else if (age > 0.0 && age < span) {
		float size = MODEL_MATRIX[0].x;
		if (mode == 2) {
			size *= 0.45 + 0.55 * (1.0 - exp(-age * 1.6)) + 0.04 * age;
			from += wind * age + vec3(0.0, -0.6 * age, 0.0);
		}
		vec4 v = VIEW_MATRIX * vec4(from, 1.0);
		v.xy += (UV * 2.0 - 1.0) * size;
		POSITION = PROJECTION_MATRIX * v;
	}
}

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 q = at * 2.0 - 1.0;
	vec3 c = vec3(0.0);
	float cover = 0.0;
	if (mode == 0) {
		float across = 1.0 - q.y * q.y;
		float back = 1.0 - at.x;
		float left = 1.0 - life.x;
		vec3 tint = mix(tint_a, tint_b, smoothstep(0.15, 0.75, life.x));
		// White-hot for the first moment and at the head, its own colour behind.
		float hot = smoothstep(0.16, 0.0, life.x) * 0.6 + 0.35 * smoothstep(0.9, 1.0, back);
		float power = across * back * back * smoothstep(0.0, 0.35, left);
		if (life.x >= 1.0) {
			power = across * back * back * 0.12;
		}
		// The twinkle grows as the star dies; stepped, so it reads as crackle and not as a pulse.
		float beat = hash(vec2(floor(life.w * 16.0 + life.z * 31.0), life.z * 97.0));
		power *= mix(1.0, step(0.5, beat) * 2.1, life.y * smoothstep(0.3, 0.6, life.x));
		c = mix(tint, vec3(1.0, 0.95, 0.86), hot) * power * mix(3.0, 1.5, smoothstep(0.3, 0.9, tail_s));
	} else if (mode == 1) {
		float r = length(q);
		float a = life.x;
		float core = exp(-r * r * 420.0) * exp(-life.w * 11.0) * 1.6;
		float soft = max(1.0 - r * r, 0.0);
		float halo = soft * soft * exp(-r * r * 5.0) * (0.24 * exp(-a * 9.0) + 0.07 * (1.0 - a));
		c = mix(vec3(1.0, 0.95, 0.88), tint_a, 0.35) * core + mix(tint_a, tint_b, a) * halo;
	} else {
		float r = length(q);
		float n = noise(q * 2.3 + life.z * 40.0) * 0.6 + noise(q * 5.1 + life.z * 80.0) * 0.4;
		float body = smoothstep(1.0, 0.15, r + (n - 0.5) * 0.9);
		body *= smoothstep(0.0, 0.12, life.x) * (1.0 - life.x);
		cover = body * 0.13;
		c = (vec3(0.020, 0.022, 0.034) + burning * 0.16 + tint_a * 0.25 * exp(-life.w * 1.5)) * cover * (0.6 + 0.8 * n) * 2.0;
	}
	ALBEDO = c * gain;
	ALPHA = cover;
	PREMUL_ALPHA_FACTOR = 1.0;
}
