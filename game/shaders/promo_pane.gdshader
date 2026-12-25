shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/home_window.gdshaderinc"
// One pane of a window at night, seen from outside, for the light reel (promo_reel_mlotek.gd): not a
// flat glowing rectangle but a room. The lamp hangs somewhere behind the glass, the ceiling over it is
// the brightest part, the room falls off to the floor and the far corners, furniture stands dark
// against the sill, and part of the flats have their curtains drawn, half drawn or thin. Every value
// comes from the flat's own seed, so the panes of one flat share one lamp and one kind of curtain.
// INSTANCE_CUSTOM: x how far the light is up (0 dark, 1 full, over 1 a flash), y the flat's seed,
// z where this pane starts in its flat's window (0..1), w its share of that window.
// COLOR: the lamp's colour (linear); its alpha is the kind: 1 a home, 0.5 a television, 0 a plain
// glazed hall (the head's strip, the tram, a shop), 0.1 a ring (the sign's 0: z and w are its stroke
// as a share of the width and the height), 0.2 a tower's plain light (z: its round head's share of the
// height, 0 a square one).

varying flat vec4 pane;
varying flat vec4 lamp;

void vertex() {
	pane = INSTANCE_CUSTOM;
	lamp = COLOR;
}

void fragment() {
	if (pane.x < 0.004) {
		discard;
	}
	float s = pane.y;
	vec2 q = vec2(UV.x, 1.0 - UV.y);          // q.y up
	float u = pane.z + q.x * pane.w;          // across the whole flat's window
	vec3 c;
	if (lamp.a > 0.05 && lamp.a < 0.15) {
		vec2 e = UV * 2.0 - 1.0;
		vec2 hole = e / (1.0 - 2.0 * pane.zw);
		if (dot(e, e) > 1.0 || dot(hole, hole) < 1.0) {
			discard;
		}
		c = lamp.rgb;
	} else if (lamp.a > 0.15 && lamp.a < 0.25) {
		vec2 e = vec2(q.x * 2.0 - 1.0, (q.y - 1.0 + pane.z) / max(pane.z, 0.001));
		if (pane.z > 0.0 && e.y > 0.0 && dot(e, e) > 1.0) {
			discard;
		}
		c = lamp.rgb * mix(1.0, 0.6, q.y);     // the lamp stands at the foot of the opening
	} else if (lamp.a < 0.25) {
		// A hall: an even glow, the ceiling's lines and a few people-high shapes at the sill.
		float ceiling = mix(0.55, 1.0, smoothstep(0.35, 1.0, q.y));
		float crowd = step(q.y, 0.18 + 0.24 * home_hash(floor((u + s) * 26.0)) * step(0.55, home_hash(floor((u + s) * 26.0) + 7.0)));
		c = lamp.rgb * ceiling * mix(1.0, 0.3, crowd);
	} else {
		c = home_room(u, q.y, s, lamp.rgb, lamp.a < 0.75);
	}
	ALBEDO = c * pane.x;
}
