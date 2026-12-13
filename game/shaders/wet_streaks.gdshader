shader_type spatial;
// ADR-0036: a street lamp's reflection on the wet street, one flat card per lamp (wet_streaks.gd's
// MultiMesh: one draw call). On level water a lamp head `h` m over the ground shows where the view
// ray, mirrored, meets it: h * f.xz / -f.y from the lamp's foot, f the camera's forward (towards the
// camera on screen; none straight down), as the lamp itself drawn again upside down. Rain and the
// asphalt's grain stretch that image along the view into a narrow broken streak. The card lies on
// the ground at the mirror point, reaches towards the camera, and draws only on wet road and paving
// (the surface map), strongest over standing water; never on water, decks or grass.
// Drawn after the post-process quad (render_priority 1, as the car beams: the post pass repaints
// the screen from the opaque image), depth-tested, so walls and cars in front hide it.
// Instance custom: rgb the lamp's colour, a the head's height over the ground under it.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/city_maps.gdshaderinc"
#include "res://shaders/tunnel_cut.gdshaderinc"

global uniform float wetness;
global uniform float wet_streak_phase;
global uniform float lights_on;
// The draw gate in wet_streaks.gd supplies the start of the fade.
uniform float wet_onset;
// The view-space nudge towards the camera that clears the ground layers' own depth bias
// (ground.gdshader pulls each layer forward by up to a metre).
uniform float lift = 0.9;
// Overall brightness: the streak's core stays under a lamp head's halo on the value ladder.
uniform float gain = 4.5;

varying vec3 wpos;
varying vec4 info;
// The streak's own coordinates: metres along it from the mirror point, and a seed per lamp.
varying vec2 streak;

void vertex() {
	info = INSTANCE_CUSTOM;
	vec3 lamp = MODEL_MATRIX[3].xyz;
	vec3 base = lamp - vec3(0.0, info.a - 0.06, 0.0);
	info.a = max(info.a, 0.5);
	vec3 f = -INV_VIEW_MATRIX[2].xyz;
	float horiz = length(f.xz);
	vec2 dir = f.xz / max(horiz, 0.001);
	vec2 side = vec2(-dir.y, dir.x);
	// The mirror point, and the streak's reach towards the camera (none looking straight down).
	vec2 mirror = base.xz - f.xz * info.a / max(-f.y, 0.08);
	float stretch = smoothstep(0.05, 0.35, horiz);
	float along = mix(-0.8, (3.0 + 1.5 * info.a) * stretch + 0.8, UV.y);
	float w = 0.55 + 0.06 * info.a;
	vec2 p = mirror - dir * along + side * (UV.x - 0.5) * w * 2.0;
	streak = vec2(along, fract(dot(base.xz, vec2(0.1731, 0.3113))) * 61.0);
	vec3 world = vec3(p.x, base.y, p.y);
	// The halo's lamp head governs the whole reflection, wherever the mirror point lands.
	if (tunnel_cut.z > 0.0) {
		world = base + tunnel_hide(world - base, lamp);
	}
	wpos = world;
	vec4 view = VIEW_MATRIX * vec4(world, 1.0);
	view.z += lift;
	POSITION = PROJECTION_MATRIX * view;
}

void fragment() {
	vec4 surf = city_surface_at(wpos.xz);
	// Wet road and paving only (B), no deck over it (A), not water (R): 0 too where the sector's
	// maps are not loaded (city_surface_at gives 0).
	float land = step(0.2, surf.b) * step(surf.b, 0.6) * step(surf.a, 0.0) * step(surf.r, 0.0);
	float pool = city_standing_water(surf, wetness);
	float x = abs(UV.x - 0.5) * 2.0;
	float core = exp(-x * x * 10.0);
	// Brightest just past the mirror point, fading towards the camera.
	float head = 1.0 - smoothstep(0.0, 0.3, UV.y);
	float tail = pow(1.0 - UV.y, 1.5) * smoothstep(0.0, 0.06, UV.y);
	float along = max(tail, head * 0.7);
	// Drops and grain break the streak into dashes, a slow shimmer in rain. The dashes ride on the
	// streak itself (metres along it, a seed per lamp), never on the asphalt: the mirror point moves
	// with every turn and sway of the camera, and a streak sliding over a pattern fixed on the ground
	// made its dashes pop in and out from frame to frame (F's phone video, 2026-12-10).
	float dash = smoothstep(0.2, 0.8, value_noise(vec2(streak.x * 1.6 + streak.y, wet_streak_phase)));
	float a = core * along * (0.45 + 0.75 * dash) * land * (0.4 + 0.6 * pool)
			* smoothstep(wet_onset, 0.7, wetness) * lights_on;
	ALBEDO = info.rgb * a * gain;
}
