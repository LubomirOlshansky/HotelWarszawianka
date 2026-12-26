shader_type spatial;
// The party's own sparks (film_party.gd, reels only): a sparkler's star on a card that faces the camera,
// new needles every 30th of a second, or (paper = 1) one bit of confetti turning as it falls.
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled;

uniform float clock = 0.0;
uniform float seed = 0.0;
uniform float paper = 0.0;
uniform float shade = 0.0;  // over 0: a flat patch of shadow, this dark
uniform float height = 6.0;
// 1: snow round the lens. Every flake keeps to its place in the air and comes round again in a box of `room` metres.
uniform float snow = 0.0;
uniform float room = 18.0;
uniform vec3 flakes = vec3(0.66, 0.70, 0.82);
varying vec4 ink;

float hash(float n) {
	return fract(sin(n * 12.9898) * 43758.5453);
}

void vertex() {
	ink = COLOR;
	if (shade > 0.0) {
		// Half a metre nearer along the line of sight: the drawn road lies a little higher and cut the patch off.
		vec3 v = (VIEW_MATRIX * MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		POSITION = PROJECTION_MATRIX * vec4(v * (1.0 - min(0.5 / length(v), 0.3)), 1.0);
	} else if (snow > 0.5) {
		vec4 k = INSTANCE_CUSTOM;
		vec3 drift = vec3(0.5, -1.15 - 0.5 * k.w, 0.25) * clock + vec3(sin(clock * 0.9 + k.w * 30.0), 0.0, cos(clock * 0.8 + k.x * 30.0)) * 0.25;
		vec3 at = CAMERA_POSITION_WORLD + (fract((k.xyz * room + drift - CAMERA_POSITION_WORLD) / room) - 0.5) * room;
		vec4 v = VIEW_MATRIX * vec4(at, 1.0);
		float far = -v.z;
		// Near the lens a flake is out of focus: bigger and fainter.
		float blur = 0.010 * smoothstep(2.6, 0.7, far);
		float size = max(mix(0.011, 0.021, k.w) + blur, far * 0.0016);
		ink = vec4(flakes, mix(0.85, 0.22, smoothstep(2.6, 0.9, far)) * smoothstep(0.45, 0.8, far) * smoothstep(room * 0.5, room * 0.38, far));
		v.xy += VERTEX.xy * 2.0 * size;
		POSITION = PROJECTION_MATRIX * v;
	} else if (paper > 0.5) {
		vec4 k = INSTANCE_CUSTOM;
		float fall = fract(k.x - clock * mix(0.10, 0.17, k.y));
		vec3 at = MODEL_MATRIX[3].xyz + vec3(sin(clock * 1.3 + k.z * 40.0) * 0.35, fall * height, cos(clock * 1.1 + k.w * 40.0) * 0.35);
		float a = clock * mix(4.0, 11.0, k.z) + k.w * 6.28;
		vec3 x = vec3(cos(k.y * 6.28), 0.0, sin(k.y * 6.28));
		vec3 y = vec3(-x.z * cos(a), sin(a), x.x * cos(a));
		vec3 p = at + x * VERTEX.x + y * VERTEX.y;
		POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
		ink.rgb = pow(COLOR.rgb, vec3(2.2)) * (0.45 + 0.75 * abs(sin(a)));
	} else {
		POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0) + vec4(VERTEX.xy, 0.05, 0.0));
	}
}

void fragment() {
	if (shade > 0.0) {
		float r = length(UV * 2.0 - 1.0);
		ALBEDO = vec3(0.0);
		ALPHA = shade * smoothstep(1.0, 0.25, r);
	} else if (snow > 0.5) {
		float r = length(UV * 2.0 - 1.0);
		float a = ink.a * smoothstep(1.0, 0.45, r);
		ALBEDO = ink.rgb * a;
		ALPHA = a;
	} else if (paper > 0.5) {
		ALBEDO = ink.rgb;
		ALPHA = 1.0;
	} else {
		vec2 p = UV * 2.0 - 1.0;
		float r = length(p);
		float a = atan(p.y, p.x) / 6.2831853 + 0.5;
		float now = floor(clock * 30.0 + 0.5) + seed;
		vec3 c = vec3(0.0);
		for (int i = 0; i < 3; i++) {
			float n = 19.0 + float(i) * 8.0;
			float id = floor(a * n + hash(now + float(i)));
			float f = abs(fract(a * n + hash(now + float(i))) - 0.5);
			float reach = 0.25 + 0.7 * hash(id * 3.7 + now * 1.3 + float(i) * 17.0);
			float from = reach * 0.55 * hash(id * 5.1 + now);
			float needle = smoothstep(0.012 / max(r, 0.02) * n / 6.28 * 0.55, 0.0, f) * smoothstep(reach, reach - 0.12, r) * smoothstep(from - 0.05, from + 0.05, r);
			c += mix(vec3(1.0, 0.92, 0.70), vec3(1.0, 0.55, 0.18), r / reach) * needle * 1.1;
		}
		c += vec3(1.0, 0.93, 0.78) * exp(-r * r * 260.0) * 3.0;
		c += vec3(1.0, 0.66, 0.30) * exp(-r * r * 9.0) * 0.30 * smoothstep(1.0, 0.7, r);
		ALBEDO = c;
		ALPHA = 0.0;
	}
}
