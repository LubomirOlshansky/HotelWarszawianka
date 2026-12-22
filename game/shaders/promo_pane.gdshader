shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
// One pane of a window at night, seen from outside, for the light reel (promo_reel_mlotek.gd): not a
// flat glowing rectangle but a room. The lamp hangs somewhere behind the glass, the ceiling over it is
// the brightest part, the room falls off to the floor and the far corners, furniture stands dark
// against the sill, and part of the flats have their curtains drawn, half drawn or thin. Every value
// comes from the flat's own seed, so the panes of one flat share one lamp and one kind of curtain.
// INSTANCE_CUSTOM: x how far the light is up (0 dark, 1 full, over 1 a flash), y the flat's seed,
// z where this pane starts in its flat's window (0..1), w its share of that window.
// COLOR: the lamp's colour (linear); its alpha is the kind: 1 a home, 0.5 a television, 0 a plain
// glazed hall (the head's strip, the tram).

varying flat vec4 pane;
varying flat vec4 lamp;

float hash(float n) {
	return fract(sin(n * 91.345 + 4.17) * 43758.5453);
}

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
	if (lamp.a < 0.25) {
		// A hall: an even glow, the ceiling's lines and a few people-high shapes at the sill.
		float ceiling = mix(0.55, 1.0, smoothstep(0.35, 1.0, q.y));
		float crowd = step(q.y, 0.18 + 0.24 * hash(floor((u + s) * 26.0)) * step(0.55, hash(floor((u + s) * 26.0) + 7.0)));
		c = lamp.rgb * ceiling * mix(1.0, 0.3, crowd);
	} else {
		float lx = mix(0.2, 0.8, hash(s + 0.31));
		float d = length(vec2((u - lx) * 1.7, (q.y - 0.86) * 1.1));
		float room = 0.34 + 0.9 * exp(-d * d * 3.2);       // the lamp's pool on the back wall
		room *= mix(0.62, 1.12, smoothstep(0.0, 0.95, q.y)); // the ceiling catches the most
		// Furniture: a dark, uneven line over the sill.
		float shelf = 0.10 + 0.28 * hash(floor(u * 5.0) + s * 17.0) * step(0.45, hash(floor(u * 5.0) + s * 29.0));
		room *= mix(1.0, 0.34, step(q.y, shelf));
		// Curtains: 0 none, then drawn from the sides, a thin net over all, or drawn right across.
		float kind = hash(s + 2.7);
		float edge = mix(0.12, 0.42, hash(s + 5.1));
		float side = 1.0 - smoothstep(edge - 0.02, edge + 0.02, min(u, 1.0 - u));
		float cloth = kind < 0.3 ? 0.0 : (kind < 0.68 ? side : (kind < 0.86 ? 0.55 : 1.0));
		float folds = 0.86 + 0.14 * sin(u * 95.0 + s * 40.0);
		float through = (0.40 + 0.34 * exp(-d * d * 1.6)) * folds; // the lamp, softened by the cloth
		vec3 dye = mix(vec3(1.0, 0.86, 0.66), vec3(1.0, 0.72, 0.52), hash(s + 9.3));
		c = lamp.rgb * mix(vec3(room), dye * through, cloth);
		if (lamp.a < 0.75) {
			// A television in a dark room: no ceiling lamp, a cold flicker from low on one side.
			float beat = 0.72 + 0.28 * sin(TIME * 7.0 + s * 50.0) * sin(TIME * 3.1 + s * 20.0);
			c = lamp.rgb * beat * (0.22 + 0.85 * exp(-4.0 * length(vec2(u - lx, q.y - 0.3)))) * mix(1.0, 0.6, cloth);
		}
	}
	ALBEDO = c * pane.x;
}
