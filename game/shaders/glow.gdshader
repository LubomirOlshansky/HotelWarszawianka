shader_type spatial;
// Additive light that only shows when the city's lights are on: headlight cones on
// the road, the helicopter's searchlight pool, halos round lamps and signal heads.
// Vertex colour = light colour, its alpha = brightness; a MultiMesh instance colour
// (if used) multiplies it, so a dark instance colour switches a halo off.
//
// It draws after the post-process quad (render_priority 1 on the material), like
// every see-through surface in this game; the post pass repaints the screen from a
// copy taken before the transparent pass and would wipe it out otherwise.

render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

global uniform float lights_on;
global uniform float wetness;

#include "res://shaders/tunnel_cut.gdshaderinc"
#include "res://shaders/lorry.gdshaderinc"

uniform float strength = 1.0;
// Metres the surface is pulled towards the camera (depth only): pools lie on the
// road, whose layers are already pulled up to 0.42 m (ground.gdshader).
uniform float lift = 0.9;
// Halos: turn the quad to face the camera (its instance's scale only as `small_px` says).
uniform bool billboard = false;
// Halos fade with the distance from the quad's centre (UV 0..1 across it).
uniform bool radial = false;
// Loop 1: blink in the roadwork lamps' beat (actor.gdshader, part 7).
uniform bool blink = false;
// Night plan C1: the least size in pixels of a halo whose instance is scaled under 1 (0: none).
uniform float small_px = 0.0;
// The player's road-light mesh uses smooth headlights (every night) and wet brake streaks.
instance uniform bool player_beams = false;
instance uniform float braking = 0.0;
// Traffic: the same smooth fan ahead and the same wet tail streaks, always at
// cruising length (traffic has no per-car brake state on this mesh).
instance uniform bool soft_fan = false;
instance uniform vec4 fleet_half = vec4(0.0);
instance uniform float fleet_template_half = 0.0;
varying flat float smooth_beam;

void vertex() {
	// The fan points down local -Z. Behind the lamps, UV.y runs along each 3.6 m
	// streak. Shorten it to 1.4 m while cruising, with the base held at the lamp.
	float player = float(player_beams);
	float tail = max(player, float(soft_fan)) * step(0.0, VERTEX.z);
	if (fleet_template_half > 0.0) {
		if (INSTANCE_CUSTOM.a < 0.0) {
			// The same flag that switches off the lifted car's lenses collapses its road pools.
			VERTEX = vec3(0.0);
		} else {
			int shape = (int(round(INSTANCE_CUSTOM.a)) & 31) % 4;
			float offset = fleet_template_half - fleet_half[shape];
			VERTEX.z += mix(offset, -offset, tail);
			if (tail > 0.5 && INSTANCE_CUSTOM.b >= 2.0 * float(LORRY_LIVERY)) {
				// A lorry's origin is its hitch: the tail streaks lie behind the turned trailer.
				VERTEX.z += LORRY_REAR - fleet_half[shape];
				VERTEX.xz = lorry_fold(INSTANCE_CUSTOM.r) * VERTEX.xz;
			}
		}
	}
	float wet = smoothstep(0.1, 0.6, wetness);
	// Every car's headlight fan is smooth on every night, dry too (F, 2026-12-10: "always, not
	// only in rain"); only the red tail streaks stay wet-only, as a reflection in water.
	smooth_beam = max(player, float(soft_fan));
	VERTEX.z -= tail * UV.y * 0.9 * (1.0 - braking);
	COLOR.a *= mix(1.0, wet * (1.0 + 0.65 * braking), tail);
	// The tunnel cutaway (tunnel_cut.gdshaderinc): a lamp's halo over the opened ground goes with it.
	VERTEX = tunnel_hide(VERTEX, MODEL_MATRIX[3].xyz);
	if (billboard) {
		// Night plan C1: with `small_px` set (the city's lamp halos only), an instance scaled under 1
		// (a tower's aviation lamp) keeps its scale, and at least `small_px` pixels across under the
		// game's orthographic camera, so it still reads from the helicopter. Every other halo
		// ignores its instance's scale, as before.
		float s = 1.0;
		// From behind the car a far lamp's pole is a thread and its halo hung in the sky as a pale ball over 4 m wide:
		// it draws in to a small bright point there. The view from above keeps it whole.
		float far = PROJECTION_MATRIX[3][3] > 0.5 ? 0.0 : smoothstep(15.0, 60.0, -(VIEW_MATRIX * MODEL_MATRIX[3]).z);
		COLOR.a *= 1.0 + 0.6 * far;
		float own = length(MODEL_MATRIX[0].xyz);
		if (small_px > 0.0 && own < 0.99) {
			s = own;
			if (PROJECTION_MATRIX[3][3] > 0.5) {
				float quad = 2.0 * max(abs(VERTEX.x), abs(VERTEX.y));
				float px_per_m = 0.5 * abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y;
				s = max(s, small_px / max(quad * px_per_m, 0.001));
			}
		}
		s *= 1.0 - 0.6 * far;
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]);
	}
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	view.z += lift;
	POSITION = PROJECTION_MATRIX * view;
}

void fragment() {
	float a = COLOR.a;
	if (radial) {
		float r = length(UV - 0.5) * 2.0;
		a *= pow(clamp(1.0 - r, 0.0, 1.0), 2.2);
	}
	if (!billboard && !radial) {
		// Loop 3i (art bible: light on the ground is pixel light, never a smooth gradient):
		// the light on the road (headlight fans, tail glows, the searchlight's pool) in three
		// hard bands like the lamp pools, with a one-pixel checker where two bands meet.
		float d = mod(floor(FRAGCOORD.x) + floor(FRAGCOORD.y), 2.0) * 0.024 - 0.012;
		float b = a + d;
		float bands = b > 0.22 ? 0.46 : (b > 0.11 ? 0.27 : (b > 0.035 ? 0.11 : 0.0));
		a = mix(bands, a, smooth_beam);
	}
	if (blink) {
		a *= step(0.42, fract(TIME * 1.15));
	}
	ALBEDO = COLOR.rgb * a * strength * lights_on;
}
