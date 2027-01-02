// The window preview (--house-windows) on the house types with a profile of their own. Works in the wall's existing
// UV metres so the sill, bay centre and the ground-floor drawing keep their coordinates.
void house_window_profile(bool preview, float storey, float fh, float room, float sill, float profile,
		float bay, float run, float pitch, float dx, float wy, float reveal_depth, float seed,
		inout float half_width, inout float height, inout float surround, inout float depth,
		out float triple, out float pair_field, out float trim, out float course) {
	triple = 0.0;
	pair_field = 0.0;
	trim = 0.0;
	course = 0.0;
	if (preview) {
		float block = step(profile, 0.0);
		float square = 2.0 * half_width;
		float last = max(1.0, floor((room - sill - square) / fh));
		float tapered_height = max(square, height - max(storey * min(profile, (height - square) / last),
				step(last, storey) * (height - square)));
		height = mix(tapered_height, height, block);
		// The first surround still meets any stone hood. The row above it has
		// slimmer trim, with plaster piers on the remaining tenement floors.
		// Each masonry house has its own dress, all of it on the first row the driver looks at: light plaster
		// trim on rather more than half, then an arched head, or a course that joins the sills.
		float old = 1.0 - block;
		float dress = fract(seed * 41.7);
		trim = old * step(0.42, fract(seed * 27.3));
		surround *= mix(1.0 - mix(0.4, 0.3, trim) * step(1.0, storey) - mix(0.6, 0.3, trim) * step(2.0, storey), 1.0, block);
		float foot = sill - surround;
		course = old * step(dress, 0.55) * (1.0 - step(1.0, storey)) * step(foot - 0.17, wy) * step(wy, foot);
		float across = min(abs(dx) / max(half_width, 0.1), 1.0);
		height -= old * step(0.62, dress) * (1.0 - step(1.0, storey)) * 0.36 * across * across;
		depth = reveal_depth;

		// Two groups to a six-axis staircase run, from the first upper row, which is the
		// one seen from the car. A balcony's own glazed leaf stands before its opening.
		float phase = mod(bay - run, 3.0);
		float paired = step(1.0, phase);
		float narrow = paired * (1.0 - step(2.0, phase));
		float group_half = half_width + abs(profile) * (0.42 - 0.77 * paired - 0.65 * narrow);
		half_width = mix(half_width, group_half, block);
		triple = block * (1.0 - paired);
		float field_u = phase + 0.5 + dx / pitch;
		pair_field = block * step(1.10, field_u) * step(field_u, 2.90)
				* step(sill - 0.13, wy) * step(wy, sill + height + 0.13);
	}
}
