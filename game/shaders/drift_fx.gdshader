// Bokiem na Narodowym, the glow-up (2026-12-04, drift_paddock.gd `fx`): one MultiMesh of camera-facing quads
// for two things, so they cost one draw call:
//   INSTANCE_CUSTOM.r 0: a puff of a fans' flare on the far stands, looping forever (g its phase, b the
//     flare: 0 red, 1 white, a a seed): it rises, swells and fades, lit pink by the flare at its foot;
//   INSTANCE_CUSTOM.r 1: a piece of confetti (g, a seeds, b the colour 0..4), only for BURST_LIFE s after a
//     burst (`burst_age`, `burst_at`, set by drift_stadium.gd on a zone and at a run's end): shot up, then
//     fluttering down; folded away the rest of the time.
// Unshaded, mixed (not added), after the post-process quad (render_priority 1, as the car's smoke).
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, skip_vertex_transform, shadows_disabled;

global uniform float daylight;

uniform float burst_age = 99.0;
uniform vec3 burst_at = vec3(0.0);

const float PUFF_LIFE = 6.0;
const float BURST_LIFE = 4.5;

varying vec4 tint;
varying vec2 quad;
varying flat float kind;

void vertex() {
	vec4 cd = INSTANCE_CUSTOM;
	kind = cd.r;
	vec3 o = vec3(0.0);
	float size = 1.0;
	tint = vec4(0.0);
	quad = VERTEX.xy * 2.0;
	vec2 corner = VERTEX.xy;
	if (cd.r < 0.5) {
		float t = fract(TIME / PUFF_LIFE + cd.g);
		float s = cd.a * 6.2831853;
		// Up and drifting away from the field (the stands' top), swelling as it goes.
		o = vec3(cos(s) * 1.2 + t * 3.0 * cos(s * 0.7), t * 14.0, sin(s) * 1.2 + t * 3.0 * sin(s * 0.7));
		size = 1.6 + t * 6.0;
		vec3 c = cd.b < 0.5 ? vec3(0.86, 0.22, 0.2) : vec3(0.93, 0.92, 0.9);
		// The flare's own light at the foot of the plume.
		vec3 hot = vec3(1.0, 0.45, 0.3) * (1.0 + 1.5 * (1.0 - daylight));
		c = mix(hot, c, smoothstep(0.0, 0.25, t));
		c *= mix(0.55, 1.0, daylight) + (1.0 - smoothstep(0.0, 0.3, t)) * 0.6;
		tint = vec4(c, 0.42 * sin(3.14159265 * t) * (1.0 - t * 0.4));
	} else {
		float t = burst_age;
		if (t < BURST_LIFE) {
			float a = cd.g * 6.2831853;
			float r = 2.0 + cd.a * 9.0;
			// Shot up and out (eased), then a slow flutter down.
			float up = 1.0 - exp(-5.0 * t);
			vec3 out_xz = vec3(cos(a) * r * up, 0.0, sin(a) * r * up);
			float y = 2.0 + (10.0 + cd.a * 6.0) * up - 1.6 * t;
			o = burst_at + out_xz + vec3(sin(TIME * 3.0 + cd.a * 20.0) * 0.5, max(y, 0.05), cos(TIME * 2.6 + cd.g * 20.0) * 0.5);
			size = 0.42;
			// The flutter: the piece turns, so its width flickers.
			corner.x *= 0.35 + 0.65 * abs(cos(TIME * 9.0 + cd.a * 30.0));
			int k = int(cd.b + 0.5);
			vec3 c = k == 0 ? vec3(0.86, 0.16, 0.18) : (k == 1 ? vec3(0.96, 0.95, 0.92) : (k == 2 ? vec3(1.0, 0.8, 0.18)
					: (k == 3 ? vec3(0.82, 0.12, 0.5) : vec3(0.1, 0.75, 0.8))));
			tint = vec4(c, 1.0 - smoothstep(BURST_LIFE - 0.8, BURST_LIFE, t));
		} else {
			size = 0.0;
		}
	}
	vec3 centre = (MODELVIEW_MATRIX * vec4(o, 1.0)).xyz;
	VERTEX = centre + vec3(corner * size, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float a = tint.a;
	if (kind < 0.5) {
		// A soft round puff.
		a *= 1.0 - smoothstep(0.35, 1.0, length(quad));
	}
	ALBEDO = tint.rgb;
	ALPHA = a;
}
