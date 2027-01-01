// Preview on the fitted street walls tagged by FacadeSections. Work in their existing
// UV metres so the sill, bay centre and the ground-floor drawing keep their coordinates.
void house_window_profile(bool preview, float storey, float fh, float room, float sill, float profile,
		float bay, float run, float pitch, float dx, float wy, float reveal_depth,
		inout float half_width, inout float height, inout float surround, inout float depth,
		out float triple, out float pair_field) {
	triple = 0.0;
	pair_field = 0.0;
	if (preview) {
		float block = step(profile, 0.0);
		float square = 2.0 * half_width;
		float last = max(1.0, floor((room - sill - square) / fh));
		float tapered_height = max(square, height - max(storey * min(profile, (height - square) / last),
				step(last, storey) * (height - square)));
		height = mix(tapered_height, height, block);
		// The first surround still meets any stone hood. The row above it has
		// slimmer trim, with plaster piers on the remaining tenement floors.
		surround *= mix(1.0 - 0.4 * step(1.0, storey) - 0.6 * step(2.0, storey), 1.0, block);
		depth = reveal_depth;

		// Two groups to a six-axis staircase run. Keep the first upper openings at
		// their original width so the existing balcony leaves meet their sills.
		float phase = mod(bay - run, 3.0);
		float paired = step(1.0, phase);
		float narrow = paired * (1.0 - step(2.0, phase));
		float group_half = half_width + abs(profile) * (0.42 - 0.77 * paired - 0.65 * narrow) * step(1.0, storey);
		half_width = mix(half_width, group_half, block);
		triple = block * (1.0 - paired);
		float field_u = phase + 0.5 + dx / pitch;
		pair_field = block * step(1.10, field_u) * step(field_u, 2.90)
				* step(sill - 0.13, wy) * step(wy, sill + height + 0.13);
	}
}
