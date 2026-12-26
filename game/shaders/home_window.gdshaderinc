// A home's window at night, one look for every house (F 2026-12-22: "like homes, not an office"): the
// light reel's panes (promo_pane.gdshader) and any building material that wants the same rooms.
// home_room() paints the room behind one flat's window: a lamp hung somewhere behind the glass, the
// ceiling over it the brightest, the light falling off to the floor and the corners, furniture dark
// against the sill, and curtains drawn from the sides, a thin net, or closed. Everything comes from the
// flat's seed. No textures. Multiply the result by how far the light is up.
//   u 0..1 across the WHOLE window of the flat (not one leaf), v 0..1 from the sill up,
//   s the flat's seed 0..1, lamp the lamp's linear colour, television a dark room with a TV on.
// Lamps in use (linear): amber (1.0, 0.52, 0.20), warm (1.0, 0.62, 0.30), warm white (1.0, 0.72, 0.44),
// kitchen (1.0, 0.84, 0.66), television (0.42, 0.62, 1.0) in about one flat in twenty. Each flat's level
// is 0.5 to 1.45 by seed, about one in six is dark and a third of the second rooms are off.

float home_hash(float n) {
	return fract(sin(n * 91.345 + 4.17) * 43758.5453);
}

vec3 home_room(float u, float v, float s, vec3 lamp, bool television) {
	float lx = mix(0.2, 0.8, home_hash(s + 0.31));
	float d = length(vec2((u - lx) * 1.7, (v - 0.86) * 1.1));
	float room = 0.34 + 0.9 * exp(-d * d * 3.2);	   // the lamp's pool on the back wall
	room *= mix(0.62, 1.12, smoothstep(0.0, 0.95, v)); // the ceiling catches the most
	// Furniture: a dark, uneven line over the sill.
	float shelf = 0.10 + 0.28 * home_hash(floor(u * 5.0) + s * 17.0) * step(0.45, home_hash(floor(u * 5.0) + s * 29.0));
	room *= mix(1.0, 0.34, step(v, shelf));
	// Curtains: 0 none, then drawn from the sides, a thin net over all, or drawn right across.
	float kind = home_hash(s + 2.7);
	float edge = mix(0.12, 0.42, home_hash(s + 5.1));
	float side = 1.0 - smoothstep(edge - 0.02, edge + 0.02, min(u, 1.0 - u));
	float cloth = kind < 0.3 ? 0.0 : (kind < 0.68 ? side : (kind < 0.86 ? 0.55 : 1.0));
	float folds = 0.86 + 0.14 * sin(u * 95.0 + s * 40.0);
	float through = (0.40 + 0.34 * exp(-d * d * 1.6)) * folds; // the lamp, softened by the cloth
	vec3 dye = mix(vec3(1.0, 0.86, 0.66), vec3(1.0, 0.72, 0.52), home_hash(s + 9.3));
	vec3 c = lamp * mix(vec3(room), dye * through, cloth);
	if (television) {
		// A television in a dark room: no ceiling lamp, a cold flicker from low on one side.
		float beat = 0.72 + 0.28 * sin(TIME * 7.0 + s * 50.0) * sin(TIME * 3.1 + s * 20.0);
		c = lamp * beat * (0.22 + 0.85 * exp(-4.0 * length(vec2(u - lx, v - 0.3)))) * mix(1.0, 0.6, cloth);
	}
	return c;
}
