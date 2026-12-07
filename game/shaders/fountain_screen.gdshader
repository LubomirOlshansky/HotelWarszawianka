shader_type spatial;
// Park Fontann's mist screen (park_fontann.gd; F 2026-12-04): during the evening show a curtain of
// mist rises over the pool's head and the show's pictures play on it. Our own motifs, no real show
// content: rings of light spreading from the middle, fireworks bursting on the beat, waves rolling
// across, and a little car drifting across the screen. Additive (it only adds light, so by day it
// barely shows), unshaded, no depth write; turned to face the camera about its upright axis (the
// camera turns with the car), drawn as one quad, hidden when there is no show.
//
// UV: x across 0..1, y up 0..1. Uniforms written by park_fontann.gd while a show runs: `show` (on
// 0..1, beat phase 0..1, seconds in, 0), `motif` (the four weights), `col_a` / `col_b`. The picture
// is cut to 64 x 32 cells so it reads as the game's pixel light. Branch-free
// (tools/check_shader_budget.gd).

render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

global uniform float lights_on;

uniform vec4 show = vec4(0.0);
uniform vec4 motif = vec4(0.0);
uniform vec3 col_a = vec3(0.2, 0.4, 1.0);
uniform vec3 col_b = vec3(1.0, 0.25, 0.65);
// How bright the screen may get (capped: a big additive quad costs fill rate and glare).
uniform float gain = 1.1;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	// Face the camera about the screen's upright axis (Godot's own Y-billboard).
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], MODEL_MATRIX[1],
			vec4(normalize(cross(INV_VIEW_MATRIX[0].xyz, MODEL_MATRIX[1].xyz)), 0.0), MODEL_MATRIX[3]);
}

void fragment() {
	vec2 uv = (floor(UV * vec2(64.0, 32.0)) + 0.5) / vec2(64.0, 32.0);
	vec2 p = (uv - vec2(0.5, 0.45)) * vec2(2.0, 1.0);
	float t = show.z;
	float beat = show.y;
	// Ripples: rings running out from the middle.
	float rip = smoothstep(0.55, 1.0, 0.5 + 0.5 * cos(length(p) * 22.0 - t * 5.0)) * (1.0 - smoothstep(0.5, 1.0, length(p)));
	// Fireworks: spokes from a point that changes every bar, flaring on the beat.
	float bar = floor(t * 0.47);
	vec2 c = vec2(hash(vec2(bar, 1.0)) - 0.5, hash(vec2(bar, 2.0)) * 0.4 - 0.05) * vec2(1.2, 1.0);
	vec2 q = p - c;
	float r = length(q);
	float spokes = pow(abs(cos(atan(q.y, q.x) * 7.0)), 12.0);
	float shell = (1.0 - smoothstep(0.0, 0.08, abs(r - (1.0 - beat) * 0.45)));
	float fire = spokes * shell + (1.0 - smoothstep(0.0, 0.06, r)) * (1.0 - beat);
	// Waves: bands rolling across.
	float wav = smoothstep(0.6, 0.95, 0.5 + 0.5 * sin(p.x * 9.0 + sin(p.y * 4.0 + t) * 1.5 - t * 3.0));
	// The little car: a body and a cabin with two wheels, drifting across and back, tail swinging.
	float cx = fract(t * 0.09) * 2.4 - 1.2;
	vec2 k = p - vec2(cx, -0.15 + 0.03 * sin(t * 3.0));
	float swing = 0.25 * sin(t * 1.7);
	k = mat2(vec2(cos(swing), sin(swing)), vec2(-sin(swing), cos(swing))) * k;
	float body = step(abs(k.x), 0.16) * step(abs(k.y + 0.02), 0.035);
	float cabin = step(abs(k.x + 0.02), 0.08) * step(abs(k.y - 0.04), 0.035);
	float wheels = (1.0 - step(0.03, length(k - vec2(-0.09, -0.06)))) + (1.0 - step(0.03, length(k - vec2(0.09, -0.06))));
	float car = clamp(body + cabin + wheels, 0.0, 1.0);
	float glow_car = (1.0 - smoothstep(0.0, 0.25, length(k))) * 0.25;
	// The mist: thick low, thinning upwards, frayed at the sides, flickering.
	float mist = smoothstep(0.0, 0.28, UV.x) * smoothstep(1.0, 0.72, UV.x) * smoothstep(1.0, 0.55, UV.y)
			* (0.75 + 0.25 * hash(floor(UV * vec2(64.0, 32.0)) + floor(TIME * 8.0)));
	vec3 picture = col_a * rip * motif.x + mix(col_b, vec3(1.0, 0.95, 0.85), 0.4) * fire * motif.y
			+ mix(col_a, col_b, uv.x) * wav * motif.z + (vec3(1.0, 0.35, 0.2) * car + col_b * glow_car) * motif.w;
	vec3 haze = mix(col_a, col_b, 0.5) * 0.04;
	ALBEDO = (picture + haze) * mist * show.x * gain * (0.25 + 0.75 * lights_on);
}
