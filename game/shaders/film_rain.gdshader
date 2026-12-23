shader_type spatial;
// The filming rain (film_rain.gd, --film-rain; videos at Max only, never on a phone): real drops in
// the city's space instead of post.gdshader's flat streaks on the picture. A drop is a card from
// where it was when the shutter opened to where it is now, so its length, slant and speed follow
// from the camera: long and fast close to the lens, fine in the distance, dots from straight above,
// leaning into a moving shot. Walls and cars in front hide it (depth test).
// The game's orthographic view has no "close to the lens": there the drops go through a virtual
// lens at `eye_back` metres before the focus, which draws the focus plane exactly as the game does.
// A drop shines with what is behind and round it (a blurred screen, as real drops bend the light of
// a wide angle) plus the lamp or headlight it falls through.
// mode 0: one shell of air round the lens's axis; 1: a street lamp's cone (one instance a lamp);
// 2: the car's headlights (one instance a car); 3: splashes (one instance each).
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;

#include "res://shaders/common.gdshaderinc"

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap, repeat_disable;
global uniform float daylight;
global uniform float lights_on;

uniform int mode = 0;
uniform vec3 fall = vec3(1.2, -9.0, 0.6);  // m/s, wind included
uniform vec3 eye_vel = vec3(0.0);
uniform float shutter = 0.021;
uniform float eye_back = 0.0;  // orthographic view: the virtual lens this far before the focus, 0 = a real lens
uniform float focus_z = 0.0;  // the focus's depth in view space (negative)
uniform vec3 centre;
uniform float box = 20.0;
uniform vec3 offset;
uniform float turns = 0.0;  // seconds / box, summed: each drop's own drift
uniform float share = 1.0;
uniform float strength = 1.0;
uniform vec2 span = vec2(0.0, 1000.0);  // the shell's nearest and farthest distance from the lens
uniform float clock = 0.0;
uniform float drop = 0.006;  // m, a drop's drawn width
uniform float line_px = 1.0;  // the thinnest line, pixels
uniform float air_light = 0.085;  // the night sky's light in a drop
uniform float near_soft = 0.0;  // the nearest shell is out of focus

varying vec3 lit;
varying float power;
varying float soft;

// View space -> what the lens sees: xy on the game's view plane, the scale there in w.
vec4 lens(vec3 v) {
	if (eye_back <= 0.0) {
		return vec4(v, 1.0);
	}
	float d = eye_back + focus_z - v.z;
	float s = eye_back / max(d, 0.05);
	return vec4(v.xy * s, min(v.z, -0.2), s);
}

void vertex() {
	vec3 seed = VERTEX;
	vec2 more = UV2;
	vec3 vel = fall * mix(0.8, 1.15, more.x) + vec3(seed.z - 0.5, 0.0, seed.x - 0.5) * 1.1;
	vec3 p = vec3(0.0);
	float a = 1.0;
	lit = vec3(0.0);
	if (mode == 0) {
		vec3 r = fract(seed + offset + (vel - fall) * turns) - 0.5;
		p = centre + r * box;
		vec3 e = smoothstep(vec3(0.5), vec3(0.42), abs(r));
		a = e.x * e.y * e.z * step(more.y, share);
		// Rain comes in slow curtains, never an even grid.
		a *= 0.55 + 0.6 * value_noise(p.xz * 0.045 + vec2(clock * 0.35, clock * 0.12));
	} else if (mode == 1) {
		vec3 head = MODEL_MATRIX[3].xyz;
		float h = INSTANCE_CUSTOM.a;
		float ang = seed.x * TAU;
		float rad = sqrt(seed.z) * (1.2 + 0.42 * h);
		float len = h + 0.8;
		float t = fract(seed.y + clock * -vel.y / len);
		p = head + vec3(cos(ang) * rad, 0.5 - t * len, sin(ang) * rad);
		p.xz += fall.xz * (t - 0.5) * len / 9.0;
		vec3 to = p - head;
		float d2 = dot(to, to);
		float cone = smoothstep(0.25, 0.7, -to.y / sqrt(max(d2, 0.01)));
		lit = INSTANCE_CUSTOM.rgb * cone * 9.0 / (4.0 + d2) * lights_on;
		a = smoothstep(0.0, 0.08, t) * smoothstep(1.0, 0.95, t) * step(more.y, share) * smoothstep(0.01, 0.12, dot(lit, vec3(0.33)));
	} else if (mode == 2) {
		float dist = 2.2 + 17.0 * seed.z * seed.z;
		float t = fract(seed.y - clock * vel.y / 3.0);
		vec3 q = vec3((seed.x - 0.5) * (1.6 + 0.55 * dist), 2.6 - 3.0 * t, -dist);
		float beam = exp(-pow((q.y - 0.6) / (0.35 + 0.09 * dist), 2.0));
		p = (MODEL_MATRIX * vec4(q, 1.0)).xyz;
		lit = vec3(1.0, 0.9, 0.7) * beam * 7.0 / (3.0 + dist) * lights_on;
		a = beam * smoothstep(0.0, 0.1, t) * step(more.y, share) * lights_on;
	} else {
		// A splash: a few droplets thrown up and out from the hit, gone in a sixth of a second.
		float age = (clock - INSTANCE_CUSTOM.x) / 0.17;
		vec3 dir = vec3(cos(seed.x * TAU) * 0.55, 1.0 + seed.y, sin(seed.x * TAU) * 0.55) * INSTANCE_CUSTOM.y;
		float t = age * 0.17;
		p = MODEL_MATRIX[3].xyz + dir * t + vec3(0.0, -4.9 * t * t + 0.02, 0.0);
		vel = dir + vec3(0.0, -9.8 * t, 0.0);
		a = step(0.0, age) * step(age, 1.0) * (1.0 - age);
	}

	vec3 v1 = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
	vec4 s1 = lens(v1);
	float away = eye_back > 0.0 ? eye_back + focus_z - v1.z : -v1.z;
	float half_h = 0.5 * VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1][1]);
	float ppm = half_h * (eye_back > 0.0 ? s1.w : 1.0 / max(-v1.z, 0.05));  // pixels a metre at the drop
	float unit = VIEWPORT_SIZE.y / 1920.0;
	if (mode == 0) {
		a *= smoothstep(span.x * 0.8, span.x * 1.15, away) * smoothstep(span.y * 1.1, span.y * 0.85, away);
	}

	// The streak: how far the drop moved past the lens while the shutter was open. Far off, where
	// that is under a few pixels, it is drawn longer (the eye joins the frames), foreshortening kept.
	vec3 rel = (vel - (mode == 3 ? vec3(0.0) : eye_vel)) * shutter;
	float full = max(length(rel) * ppm, 0.001);
	float want = mode == 3 ? clamp(full, 2.5 * unit, 14.0 * unit) : clamp(full, 21.0 * unit, 230.0 * unit);
	rel *= want / full;
	vec3 v0 = (VIEW_MATRIX * vec4(p - rel, 1.0)).xyz;
	vec4 s0 = lens(v0);
	vec4 c1 = PROJECTION_MATRIX * vec4(s1.xyz, 1.0);
	vec4 c0 = PROJECTION_MATRIX * vec4(s0.xyz, 1.0);
	bool gone = a < 0.004 || away < 0.4 || c1.w <= 0.02 || c0.w <= 0.02;
	vec2 px1 = c1.xy / c1.w * VIEWPORT_SIZE * 0.5;
	vec2 px0 = c0.xy / c0.w * VIEWPORT_SIZE * 0.5;
	vec2 along = px1 - px0;
	float l = length(along);
	vec2 dir2 = l > 0.01 ? along / l : vec2(0.0, 1.0);
	float real_w = drop * mix(0.7, 1.5, more.x * more.x) * ppm;
	// Seen along its fall (a camera looking straight down) a drop keeps all its light on a few pixels.
	float end_on = mode == 0 ? clamp(want / max(l, 1.0), 1.0, 3.0) - 1.0 : 0.0;
	float w = clamp(real_w, (line_px + 0.2 * end_on) * unit, 7.0 * unit);
	w += near_soft * unit;
	// Half a pixel round the card for the soft edge; a drop seen end-on stays a round dot.
	vec2 side = vec2(-dir2.y, dir2.x) * (UV.x - 0.5) * (w + 1.0) * 1.6;
	vec2 at = mix(px0 - dir2 * w * 0.5, px1 + dir2 * w * 0.5, UV.y) + side;
	vec4 c = mix(c0, c1, UV.y);
	POSITION = gone ? vec4(2.0, 2.0, 2.0, 1.0) : vec4(at / (VIEWPORT_SIZE * 0.5) * c.w, c.z, c.w);
	power = a * strength * mix(0.55, 1.0, more.x) * clamp(real_w / (line_px * unit), 0.5, 1.0) * (1.0 + 0.6 * end_on);
	soft = near_soft;
}

void fragment() {
	float x = (UV.x - 0.5) * 2.0;
	float profile = exp(-x * x * 3.2);
	// The front of a drop's trail is its brightest part, and the trail glints unevenly.
	float body = smoothstep(0.0, 0.55, UV.y) * smoothstep(1.0, 0.9, UV.y);
	vec3 round_it = textureLod(screen_tex, SCREEN_UV, 5.0).rgb;
	vec3 wide = textureLod(screen_tex, SCREEN_UV, 7.0).rgb;
	vec3 behind = textureLod(screen_tex, SCREEN_UV, 1.0).rgb;
	vec3 sky = mix(vec3(0.6, 0.7, 1.0) * air_light, vec3(0.62, 0.66, 0.72), daylight);
	vec3 glow = round_it * 1.1 + wide * 0.9;
	ALBEDO = behind * 0.35 + sky + min(glow, vec3(1.6)) + lit * 0.9;
	ALPHA = clamp(profile * body * power * (1.0 + 0.8 * dot(lit, vec3(0.33))), 0.0, 0.95);
}
