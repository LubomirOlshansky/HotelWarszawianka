shader_type spatial;
// Pane UVs are metres. The rubber and water use the same contact band on the
// same surface, while ordinary depth still lets the opaque cabin occlude it.
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;

#ifndef SIMPLE_GLASS
uniform sampler2D scene_colour : hint_screen_texture, filter_nearest, repeat_disable;
#else
uniform bool blocks = false;
#endif

// Drops and rubber take the scene's light: pale drops glowed on a dark street.
global uniform float daylight;

uniform bool warming = false;
uniform bool debug_pane = false;
uniform bool draw_blades = true;
uniform vec4 blade_one;
uniform vec4 blade_two;
uniform vec3 angles_one;
uniform vec3 angles_two;
uniform float rubber_width;
uniform float depth_setback;
// Current time, latest wet time, rain strength, residual film.
uniform vec4 rain;
// Start and duration of this half-stroke, end and duration of the preceding one.
uniform vec4 stroke;
uniform float rewet;
uniform vec4 motion; // Integrated offset (m), flow velocity (m/s).
uniform float stretch;

float inverse_stroke(float x) {
	return acos(1.0 - 2.0 * clamp(x, 0.0, 1.0)) / PI;
}

// Return the latest contact time and rubber coverage. Clamping entry/exit
// preserves contact through reversal, and the same width drives both results.
vec2 wipe(vec2 p, vec4 blade, vec3 angles, float width, float pixel) {
	vec2 d = p - blade.xy;
	float r = length(d);
	float radial = min(r - blade.z, blade.w - r);
	// Outside the swept ring there is only the arm, inside its own reach: skip the angles there.
	if (radial < -pixel && r > blade.w * 0.66) {
		return vec2(-1000000.0, 0.0);
	}
	float middle = (angles.x + angles.y) * 0.5;
	float phi = mod(atan(d.y, d.x + 0.000001) - middle + PI, TAU) - PI + middle;
	float span = angles.y - angles.x;
	float band = asin(min(1.0, width / max(r, 0.000001)));
	float x = (phi - angles.x) / span;
	float h = band / abs(span);
	if (abs(x - 0.5) > 0.5 + h + 0.03 / max(r * abs(span), 0.0001)) {
		return vec2(-1000000.0, 0.0);
	}
	float a = inverse_stroke(x - h);
	float b = inverse_stroke(x + h);
	float enter = stroke.x + stroke.y * a;
	float previous = mix(-1000000.0, stroke.z - stroke.w * a, step(0.001, stroke.w));
	float last = mix(previous, min(rain.x, stroke.x + stroke.y * b), step(enter, rain.x));
	float contact = step(0.0, radial) * step(x - h, 1.0) * step(0.0, x + h);
	float across = (band - abs(phi - angles.z)) * r;
	float rubber = smoothstep(-pixel, pixel, min(radial, across));
	// The arm: thick at the pivot, beside the rubber, meeting it past the middle. Looks only, it wipes nothing.
	float reach = r / (blade.w * 0.66);
	float side = (phi - angles.z) * r - 0.024 * (1.0 - reach);
	float arm = min(mix(0.013, 0.007, reach) - abs(side), blade.w * 0.66 - r);
	rubber = max(rubber, smoothstep(-pixel, pixel, arm) * step(abs(phi - angles.z), 1.5));
	return vec2(mix(-1000000.0, last, contact), rubber);
}

vec3 seed(vec2 cell) {
	vec3 h = fract(vec3(cell.xyx) * vec3(0.1031, 0.1030, 0.0973));
	h += dot(h, h.yzx + 33.33);
	return fract((h.xxy + h.yzz) * h.zyx);
}

// One candidate per cell. Jitter stays away from the edges so even the
// internal-resolution minimum has room to grow without exposing the grid.
vec4 drop(vec2 p, vec2 cell, vec2 radii, vec2 flow, float tail, float density, float pixel) {
	vec2 grid = p / cell;
	grid.y += fract(floor(grid.x) * 0.618);  // Staggered columns: level rows read as a printed pattern.
	vec3 h = seed(floor(grid));
	if (h.x > density) {
		return vec4(10.0, 10.0, 0.0, 0.0);
	}
	float growth = smoothstep(0.0, 0.63, fract(h.z + rain.y * 0.34));
	float radius = max(1.25 * pixel, mix(radii.x, radii.y, growth) * mix(0.65, 1.2, h.y));
	vec2 d = (fract(grid) - 0.5 - (h.yz - 0.5) * 0.5) * cell / radius;
	float along = dot(d, flow);
	vec2 form = d - flow * along * (tail / (1.0 + tail)) * step(along, 0.0);
	float edge = min(0.65 * pixel / radius, 0.5);
	float cover = (1.0 - smoothstep(1.0 - edge, 1.0 + edge, length(form)));
	return vec4(form, cover * mix(0.46, 1.0, growth), growth);
}

void vertex() {
	// Perspective reverse Z: test slightly farther along the same eye ray.
	// The boar can nod a little through the plane, so preserve its opaque
	// silhouette while the drops and rubber keep their true glass coordinates.
	POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION.z -= PROJECTION_MATRIX[3].z * depth_setback;
}

void fragment() {
	// A real transparent draw under the cover warms the variant without
	// displaying either live water or the fit diagnostic.
	if (warming) {
		ALBEDO = vec3(0.0);
		ALPHA = 0.0;
	} else if (debug_pane) {
		ALBEDO = vec3(1.0, 0.0, 1.0);
		ALPHA = 1.0;
	} else {
		vec2 dx = dFdx(UV);
		vec2 dy = dFdy(UV);
		float pixel = max(max(length(dx), length(dy)), 0.0001);
		float width = max(rubber_width, pixel);
		vec2 first = wipe(UV, blade_one, angles_one, width, pixel * 0.55);
		vec2 second = wipe(UV, blade_two, angles_two, width, pixel * 0.55);
		float last = max(first.x, second.x);
		float fresh = 1.0 - smoothstep(0.0, 0.20, rain.x - last);
		float water = smoothstep(0.04, rewet, max(0.0, rain.y - last));
		vec2 shift = motion.xy * vec2(sign(UV.x), 1.0);
		float density = mix(0.32, 0.74, rain.z);
#ifdef SIMPLE_GLASS
		float sparse = float(blocks);
		// Count pixels in both pane axes: a raked screen foreshortens its
		// vertical axis. Leave enough cell margin for jitter and soft edges.
		vec2 cell = mix(vec2(0.050, 0.070), vec2(0.066, 0.092), sparse);
		vec2 grid = (UV - shift * 0.18 * (1.0 - sparse)) / cell;
		grid.y += fract(floor(grid.x) * 0.618);
		vec3 h = seed(floor(grid));
		float growth = smoothstep(0.0, 0.63, fract(h.z + rain.y * 0.34));
		vec2 pixel_uv = max(vec2(length(vec2(dx.x, dy.x)), length(vec2(dx.y, dy.y))), vec2(0.0001));
		float radius_px = mix(1.3, 3.5, growth) * mix(0.72, 1.0, h.y);
		vec2 radii = min(radius_px * pixel_uv, cell * 0.24);
		vec2 form = (fract(grid) - 0.5 - (h.yz - 0.5) * 0.42) * cell / radii;
		// Taller than wide and heavier at the foot: round ones read as bubbles on the phone.
		form = vec2(form.x * (1.22 + 0.42 * form.y), form.y * 0.84);
		float edge = min(0.55 / radius_px, 0.46);
		float cover = 1.0 - smoothstep(1.0 - edge, 1.0 + edge, length(form));
		float glint = 1.0 - smoothstep(0.10, 0.62, length((form - vec2(-0.16, 0.40)) * vec2(1.0, 0.95)));
		float rim = smoothstep(0.03, 0.70, -form.y);
		vec3 water_colour = mix(vec3(0.35, 0.43, 0.51), vec3(0.012, 0.019, 0.028), rim);
		water_colour = (water_colour + glint * vec3(0.63, 0.64, 0.65)) * mix(0.43, 1.0, daylight);
		float water_alpha = cover * step(h.x, density * mix(0.90, 0.72, sparse)) * water
				* mix(0.6, 1.0, growth) * mix(0.26, 0.82, max(glint, rim));
#else
		// Freshly wiped glass has no drops yet, so it does none of their work.
		vec3 water_colour = vec3(0.0);
		float water_alpha = 0.0;
		if (water > 0.0) {
			vec2 flow = normalize(motion.zw * vec2(sign(UV.x), 1.0) + vec2(0.0001, 0.0));
			vec4 bead = drop(UV, vec2(0.032), vec2(0.0026, 0.0057), flow, stretch * 0.65, density, pixel);
			vec4 runner = drop(UV - shift, vec2(0.075, 0.140), vec2(0.0048, 0.0092), flow, mix(0.90, 2.7, stretch), density, pixel);
			// Fade beads beside a growing runner to suggest it is gathering them.
			float gather = (1.0 - smoothstep(0.65, 2.2, length(runner.xy))) * runner.w;
			bead.z *= 1.0 - 0.68 * gather;
			runner.z *= smoothstep(0.0, 0.015, abs(UV.x));
			bead = mix(bead, runner, step(bead.z, runner.z));
			float glint = 1.0 - smoothstep(0.08, 0.62, length(bead.xy - vec2(-0.32, 0.47)));
			float rim = smoothstep(0.30, 0.76, -bead.y);
			water_colour = mix(vec3(0.42, 0.50, 0.58), vec3(0.05, 0.07, 0.09), rim);
			// At night a drop shows the street behind it and little of its own: grey ones looked like pebbles.
			water_colour = water_colour * mix(0.07, 1.0, daylight) + glint * vec3(0.40, 0.42, 0.44) * mix(0.20, 1.0, daylight);
			water_alpha = bead.z * water * mix(0.16, 0.46, max(glint, rim));
			if (water_alpha > 0.0) {
				// The street behind the drop, shifted by up to two pixels: one read, and only inside a drop.
				// Reading so close to the drop keeps the near cabin out without a depth test.
				vec2 bend = vec2(dot(bead.xy, dx), dot(bead.xy, dy)) / pixel;
				bend *= 1.6 / max(1.0, length(bend));
				vec3 behind = min(textureLod(scene_colour, SCREEN_UV + bend / VIEWPORT_SIZE, 0.0).rgb, vec3(0.6));
				water_colour += behind * (mix(0.62, 0.22, daylight) + glint * 0.6);
			}
		}
#endif
		// Only the droplet tint and a faint damp band cover the graded scene.
		// The screen copy supplies the lens difference, never the background.
		water_alpha = max(water_alpha, fresh * 0.045) * rain.w;
		float rubber = max(first.y, second.y) * rain.w * float(draw_blades);
		vec3 rubber_colour = mix(vec3(0.082, 0.090, 0.105), vec3(0.023, 0.027, 0.035), smoothstep(0.3, 1.0, rubber)) * mix(0.12, 1.0, daylight);
		float coverage = rubber + water_alpha * (1.0 - rubber);
		ALPHA = coverage;
		ALBEDO = (water_colour * water_alpha * (1.0 - rubber) + rubber_colour * rubber) / max(coverage, 0.0001);
	}
}
