shader_type spatial;
render_mode unshaded, fog_disabled, depth_test_disabled, depth_draw_never, cull_disabled;
// Full-screen pass on the low-resolution image: dark outlines where depth
// jumps, optional colour posterize, and a saturation tweak. At dusk and at night
// (main.gd sets the uniforms per time of day) it also paints a dithered sky
// gradient, with stars at night, behind the diorama, and split-tones the image:
// shadows towards one colour, highlights towards another (the vaporwave grade).
//
// v0.9: reflections and rain. Where the pixel is a level surface (its normal, from the
// neighbours' depths, points up) that the surface map (tools/bake_water.py) calls water
// or (when wet) standing water on road or paving (ADR-0036), it marches the mirrored view ray up the screen through
// the depth buffer (an orthographic camera: a straight line) and mixes in what it hits:
// the bridges' dark undersides by day, every lamp, neon sign, signal and car light at
// night, smeared a little along the ray (rough water, wet asphalt). Steps per pixel
// are the quality setting's (0 switches it off). Then the rain: three layers of
// one-pixel streaks falling at a slant, drifting with the view a little.
//
// Winter snowfall (weather.gd set_season, Settings → Pora roku, --season=winter): two layers
// on Low and Medium, three above. The dots drift down and sideways and catch the light. Off (one
// branch) unless it is winter; never together with the rain streaks.

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/ghost.gdshaderinc"

// Through the low street lens only. Keep the veil and one moving layer.
uniform bool lens_weather = false;
uniform float flight_depth = 0.0;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform float outline_strength = 0.55;
uniform float depth_threshold = 1.5;
uniform float levels = 0.0;
uniform float saturation = 1.05;
// How much of the style's saturation boost applies (time_of_day.gd): the look loop
// (2026-10-28) keeps 1.0 by day (the boost made the lime grass, the coral cycle lanes and
// the azure river louder than the car) and the style's own at dusk and night.
uniform float saturation_share = 1.0;
uniform float vignette = 0.14;
uniform vec3 grade = vec3(1.025, 1.0, 0.97); // a touch warm
// Split tone (linear multipliers): 0 leaves the image alone (daytime).
uniform float tone_amount = 0.0;
uniform vec3 tone_shadow = vec3(1.0);
uniform vec3 tone_light = vec3(1.0);
// The grading look (grades.gd, research prototype): white balance and exposure, contrast
// round a pivot, lifted blacks, vibrance, a highlight shoulder. The defaults change nothing.
uniform vec3 g_gain = vec3(1.0);
uniform float g_contrast = 1.0;
uniform float g_pivot = 0.18;
uniform vec3 g_lift = vec3(0.0);
uniform float g_vibrance = 0.0;
uniform float g_shoulder = 0.0;
// The DEV page's night looks (grades.gd NIGHT_LOOKS, 2026-12-11): dark, ambient-lit pixels lose
// their colour towards a blue-grey (the eye's rod vision at night) and are lifted (g_rod_lift);
// lamps, windows, signs and lights keep theirs. 0 changes nothing.
uniform float g_rod = 0.0;
uniform float g_rod_lift = 0.0;
// The night reel's film looks (grades.gd NIGHT_LOOKS film_*): colour kept (1 = all; warm, bright
// lights keep theirs), mist (a soft blur lightened in), halation (bright parts glow orange-red),
// moving grain and an extra vignette. 1, 0, 0, 0, 0 change nothing and cost one branch each.
uniform float g_sat = 1.0;
uniform float g_mist = 0.0;
uniform float g_halation = 0.0;
uniform float g_grain = 0.0;
uniform float g_vignette = 0.0;
// Sky behind the slab: top and bottom of the screen (linear), how much of it
// replaces the plain background (0 = the day's flat colour), and stars.
uniform float sky_amount = 0.0;
uniform vec3 sky_top = vec3(0.0);
uniform vec3 sky_bottom = vec3(0.0);
uniform float stars = 0.0;
// Reflections (main.gd sets the map; quality sets the steps) and the rain (weather.gd).
#include "res://shaders/city_maps.gdshaderinc"
uniform int reflect_steps = 10;
uniform int reflect_refine = 3;
uniform bool cabin_active = false;
uniform mat4 view_to_cabin;
uniform vec3 cabin_half_size;
uniform float rain = 0.0;
// The quality tier's share of falling streaks (tiers.gd "rain"): thins the streaks only, never
// the daylight veil (it scaled the veil too, so Low's rain looked a third as grey as High's).
uniform float rain_density = 1.0;
uniform vec2 rain_shift = vec2(0.0);
uniform bool rain_lens = false;
uniform vec2 rain_lens_shift = vec2(0.0);
uniform vec3 rain_lens_flow = vec3(0.0);
global uniform float wetness;
uniform float snowfall = 0.0;
global uniform float simple_snow;
global uniform float daylight;
global uniform vec3 edge_haze;
global uniform float lights_on;

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

varying float rain_lens_lean;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
	rain_lens_lean = rain_lens_flow.x + VERTEX.x * rain_lens_flow.z;
}

float linear_depth(vec2 uv, mat4 inv_projection) {
	float d = texture(depth_tex, uv).r;
	vec4 v = inv_projection * vec4(uv * 2.0 - 1.0, d, 1.0);
	return -v.z / v.w;
}

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// The sky: a gradient in a few dithered bands (it reads as pixel art), and
// sparse twinkling stars in the upper part.
vec3 sky(vec2 uv, vec2 frag) {
	float t = clamp(uv.y, 0.0, 1.0);
	ivec2 p = ivec2(frag) % 4;
	float dither = (BAYER[p.y * 4 + p.x] + 0.5) / 16.0 - 0.5;
	float bands = 10.0;
	t = clamp(floor(t * bands + dither + 0.5) / bands, 0.0, 1.0);
	vec3 col = mix(sky_top, sky_bottom, t);
	if (stars > 0.0) {
		vec2 cell = floor(frag);
		float h = hash(cell);
		if (h > 0.9992 - 0.0008 * (1.0 - uv.y)) {
			float tw = 0.55 + 0.45 * sin(TIME * (1.5 + hash(cell + 3.0) * 3.0) + h * 40.0);
			col += vec3(0.9, 0.85, 1.0) * tw * stars * (1.0 - uv.y);
		}
	}
	return col;
}

vec3 view_pos(vec2 uv, mat4 inv_projection) {
	vec4 v = inv_projection * vec4(uv * 2.0 - 1.0, texture(depth_tex, uv).r, 1.0);
	return v.xyz / v.w;
}

// Rain streaks of one layer: a streak `len` pixels long in some of the cells, falling.
float rain_layer(vec2 frag, vec2 cell_size, float speed, float len, float slant, float density, float seed) {
	vec2 p = frag;
	p.x += p.y * slant;
	p.y -= TIME * speed;
	vec2 cell = floor(p / cell_size);
	if (hash(cell + seed) > density) {
		return 0.0;
	}
	float x0 = (cell.x + 0.15 + 0.7 * hash(cell + seed + 1.7)) * cell_size.x;
	float y0 = (cell.y + hash(cell + seed + 3.1) * (1.0 - len / cell_size.y)) * cell_size.y;
	float on = step(abs(p.x - x0), 0.5) * step(y0, p.y) * step(p.y, y0 + len);
	return on * (0.45 + 0.55 * (p.y - y0) / len);
}

// The phase is integrated on the CPU. Shear around each row so lens flow can bend the
// streaks without dragging the lattice across the screen when the car changes speed.
float street_rain(vec2 frag, vec2 size, float len, vec2 uv, float parallax, float density, float seed) {
	vec2 p = frag / size - rain_lens_shift;
	float row = floor(p.y);
	float y = (p.y - row) * size.y;
	float lean = clamp(rain_lens_lean * parallax + 0.04, -0.9, 0.9);
	// Stagger the rows and reject the space between columns before hashing. The stagger
	// has the same period as the phase, including when it wraps across zero.
	p.x += fract(row * 0.3828125) - (y - size.y * 0.5) * lean / size.x;
	if (abs(fract(p.x) - 0.5) * size.x > 0.5) {
		return 0.0;
	}
	float h = hash(mod(vec2(floor(p.x), row), 256.0) + seed);
	if (h > density) {
		return 0.0;
	}
	vec2 edge_uv = uv * 2.0 - 1.0;
	float down = rain_lens_flow.y + edge_uv.y * rain_lens_flow.z;
	float edge = max(abs(edge_uv.x), abs(edge_uv.y)) * abs(rain_lens_flow.z);
	len *= clamp(1.0 + parallax * (down * 0.27 + abs(rain_lens_lean) * 0.18 + edge * 0.58), 0.68, 1.72);
	float along = (y - fract(h * 97.17) * (size.y - len)) / len;
	float on = step(0.0, along) * step(along, 1.0);
	return on * (0.45 + 0.55 * along);
}

// Snowflakes of one layer: in some cells a `size`-pixel dot, falling at `speed` px/s and
// swaying sideways by up to `sway` px, each row on its own phase.
// Compute the dot and its wider rim from the same drifting cell, including at full quality.
vec2 snow_layer(vec2 frag, float cell, float speed, float sway, float density, vec2 sizes, float seed) {
	vec2 p = frag;
	p.y -= TIME * speed;
	float row = floor(p.y / cell);
	p.x += sin(TIME * (0.6 + 0.5 * hash(vec2(row, seed))) + hash(vec2(seed, row)) * 6.283) * sway + TIME * speed * 0.12;
	vec2 c = floor(p / cell);
	if (hash(c + seed) > density) {
		return vec2(0.0);
	}
	vec2 o = (c + 0.2 + 0.6 * vec2(hash(c + seed + 1.7), hash(c + seed + 3.1))) * cell;
	vec2 d = abs(p - o);
	return step(vec2(max(d.x, d.y)), sizes * 0.5) * (0.55 + 0.45 * hash(c + seed + 5.3));
}

// Skip reflections this close to a street lens and only test these depths for the cabin's weather shelter.
const float CABIN_REACH = 1.7;

void fragment() {
	vec2 px = 1.0 / VIEWPORT_SIZE;
	vec3 col = texture(screen_tex, SCREEN_UV).rgb;

	float depth_here = texture(depth_tex, SCREEN_UV).r;
	vec4 center = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth_here, 1.0);
	vec3 vc = center.xyz / center.w;
	vec3 vr = view_pos(SCREEN_UV + vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	vec3 vl = view_pos(SCREEN_UV - vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	vec3 vd = view_pos(SCREEN_UV + vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	vec3 vu = view_pos(SCREEN_UV - vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	float c = -vc.z;
	float jump = 0.0;
	jump = max(jump, -vr.z - c);
	jump = max(jump, -vl.z - c);
	jump = max(jump, -vd.z - c);
	jump = max(jump, -vu.z - c);
	float edge = step(depth_threshold, jump);
	// The street-level views (eye_view.gd) look through a perspective lens: the ground running away
	// from the eye jumps more than any threshold between two pixels, so an edge is where 1 / depth
	// leaves the straight line a flat surface gives it.
	bool lens = PROJECTION_MATRIX[3].w < 0.5;
	if (lens) {
		float bend = max(2.0 + c * (1.0 / vr.z + 1.0 / vl.z), 2.0 + c * (1.0 / vd.z + 1.0 / vu.z));
		edge = step(depth_threshold / (c + depth_threshold), bend);
	}
	if (edge > 0.0 && occlusion_radius > 0.0) {
		// No outlines on the occlusion ghost's pixels (loop 1): every pixel it keeps stands
		// in front of the street showing through beside it, and outlining each one turned
		// the ghost into a dark stipple.
		vec3 wc = (INV_VIEW_MATRIX * vec4(vc, 1.0)).xyz;
		edge *= 1.0 - step(0.02, ghost_fade(vc.xy, wc.xz));
	}

	if (reflect_steps > 0 && depth_here > 0.0 && (lens ? edge < 0.5 && c > CABIN_REACH : jump < 0.6)) {
		// A level surface? Its normal from the neighbours (view space, then world).
		vec3 n_view = normalize(cross(vr - vl, vu - vd));
		vec3 n = (INV_VIEW_MATRIX * vec4(n_view, 0.0)).xyz;
		vec3 world = (INV_VIEW_MATRIX * vec4(vc, 1.0)).xyz;
		vec4 surf = city_surface_at(world.xz);  // loop 3d-2b: per sector
		// Water mirrors always; standing water on roads and paving once wet.
		float water = smoothstep(0.66, 0.8, surf.b);
		float road = smoothstep(0.3, 0.45, surf.b) * (1.0 - water);
		float paving = smoothstep(0.12, 0.22, surf.b) * (1.0 - smoothstep(0.3, 0.45, surf.b));
		// Bridge decks (F's night reel, 2026-12-07): the bake writes a deck's road over the water
		// under it, so the river under Most Świętokrzyski got the street's puddles (pale blotches on
		// the water), and the deck's own wet road mirrored the lit stays into white smears. Nothing
		// on a deck's footprint mirrors, on it or under it: the deck still reads wet from the
		// ground's darkening and sheen (Codex review 2026-12-08).
		if (surf.a > 0.0) {
			water = 0.0;
			road = 0.0;
			paving = 0.0;
		}
		// The standing water ground.gdshader draws (ADR-0036: the bake's gutters and dips, the
		// same surface sample); damp road around it mirrors nothing (it read as a pale sheet).
		float puddle = city_standing_water(surf, wetness);
		// By day the water's mirror is half as strong as in loop 1 (the look loop: the deck's
		// shade on the water, tinted to it, halved); at night as before.
		float strength = water * mix(0.19, 0.85, lights_on) + puddle * (road + paving) * 0.5;
		if (abs(n.y) > 0.92 && strength > 0.01) {
			// The mirrored view ray: into the screen and up. In view space it climbs the
			// screen in a straight line; march it against the depth buffer.
			vec3 fwd = -INV_VIEW_MATRIX[2].xyz;
			vec3 r = vec3(fwd.x, -fwd.y, fwd.z);
			vec3 r_view = (VIEW_MATRIX * vec4(r, 0.0)).xyz;
			vec2 duv = (PROJECTION_MATRIX * vec4(r_view, 0.0)).xy * 0.5;
			float span = 30.0;
			if (lens) {
				// Through a lens every pixel looks its own way and the ray bends on the screen: each
				// step below is put through the projection, longer steps further out.
				r_view = reflect(normalize(vc), (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
				span = 90.0;
			}
			float step_t = span / float(reflect_steps);
			float thickness = step_t * 0.6 + 2.0;
			ivec2 bp = ivec2(FRAGCOORD.xy) % 4;
			float jitter = (BAYER[bp.y * 4 + bp.x] + 0.5) / 16.0;
			// Ripples bend the water's reflection sideways.
			float wobble = water * (sin(world.z * 1.7 + TIME * 2.3) + sin(world.x * 2.3 - TIME * 1.7)) * 0.5 * px.x * 1.5;
			for (int k = 0; k < 24; k++) {
				if (k >= reflect_steps) {
					break;
				}
				float t = step_t * (float(k) + jitter);
				vec2 uv = SCREEN_UV + duv * t + vec2(wobble, 0.0);
				if (lens) {
					float before = t;
					t *= t / span;
					thickness = 1.0 + 2.0 * step_t * before / span;
					vec4 on = PROJECTION_MATRIX * vec4(vc + r_view * t, 1.0);
					duv = (on.xy / on.w * 0.5 + 0.5 - SCREEN_UV) / max(t, 0.001);
					uv = SCREEN_UV + duv * t + vec2(wobble, 0.0);
				}
				if (uv.y < 0.0 || uv.y > 1.0 || uv.x < 0.0 || uv.x > 1.0) {
					break;
				}
				float ray = c - r_view.z * t;
				float scene = linear_depth(uv, INV_PROJECTION_MATRIX);
				if (scene < ray - 0.2 && ray - scene < thickness) {
					// High and above halve the last step three times to find where
					// the ray really meets the surface (F's heli video, 2026-12-10). Without it the
					// mirrored bridge's edge lands on whole steps (3 m at 10 steps), a saw-toothed
					// band that jumps a step at a time as the view turns. Keep the coarse hit in
					// hi until a closer sample passes the same depth window.
					float lo = max(t - step_t, 0.0);
					float hi = t;
					for (int b = 0; b < reflect_refine; b++) {
						if (lens) {
							break;  // its steps bend on the screen: the coarse hit is enough
						}
						float mid = 0.5 * (lo + hi);
						vec2 muv = SCREEN_UV + duv * mid + vec2(wobble, 0.0);
						float gap = c - r_view.z * mid - linear_depth(muv, INV_PROJECTION_MATRIX);
						if (gap > 0.2 && gap < thickness) {
							hi = mid;
						} else {
							lo = mid;
						}
					}
					t = hi;
					uv = SCREEN_UV + duv * t + vec2(wobble, 0.0);
					vec2 smear = lens ? vec2(0.0, 5.0 * px.y) : duv * step_t * 0.35;
					// A hit: smear it a little along the ray (rough water, wet asphalt).
					vec3 hit = texture(screen_tex, uv).rgb * 0.5
							+ texture(screen_tex, uv - smear).rgb * 0.25
							+ texture(screen_tex, uv + smear).rgb * 0.25;
					// By day the water shows what stands over it as a darker band (its shade),
					// not a pale copy of a concrete deck reading as a wake (loop 1).
					hit = mix(hit, col * 0.62, water * (1.0 - lights_on));
					// Fade towards the end of the march.
					// and towards the screen's edges, where the mirrored thing leaves the picture and the
					// side taps read the border's pixels (a hard cut-off line that popped in as the view
					// turned, lighting review 2026-12-13).
					vec2 edge = min(uv, 1.0 - uv);
					float fade = (1.0 - smoothstep(0.6, 1.0, t / span)) * smoothstep(0.0, 0.04, min(edge.x, edge.y));
					col = mix(col, hit, strength * fade);
					break;
				}
			}
		}
	}
	if (sky_amount > 0.0 && depth_here <= 0.0) {
		// Nothing drawn here (reversed depth: the far plane is 0): the sky.
		col = mix(col, sky(SCREEN_UV, FRAGCOORD.xy), sky_amount);
	}
	col = mix(col, col * 0.32, edge * outline_strength);
	if (lens) {
		// The far half of what the lens sees fades into the sky, outlines and all.
		vec4 end = INV_PROJECTION_MATRIX * vec4(0.0, 0.0, 0.0, 1.0);
		float haze = smoothstep(0.45, 0.97, (c - flight_depth) / (-end.z / end.w - flight_depth));
		col = mix(col, mix(edge_haze, sky(SCREEN_UV, FRAGCOORD.xy), sky_amount), haze);
	}

	if (g_rod > 0.0) {
		float l0 = dot(col, vec3(0.2126, 0.7152, 0.0722));
		float kd = (1.0 - smoothstep(0.008, 0.06, l0)) * lights_on;
		col = mix(col, vec3(l0) * vec3(0.8, 0.95, 1.25), g_rod * kd);
		col *= 1.0 + g_rod_lift * kd;
	}

	float luma = dot(col, vec3(0.299, 0.587, 0.114));
	col = max(mix(vec3(luma), col, mix(1.0, saturation, saturation_share)), vec3(0.0)) * grade;
	if (tone_amount > 0.0) {
		vec3 tint = mix(tone_shadow, tone_light, smoothstep(0.015, 0.45, luma));
		col = mix(col, col * tint, tone_amount);
	}
	col *= g_gain;
	if (g_contrast != 1.0) {
		col = g_pivot * pow(col / g_pivot, vec3(g_contrast));
	}
	if (g_vibrance != 0.0) {
		float hi = max(col.r, max(col.g, col.b));
		float lo = min(col.r, min(col.g, col.b));
		float sat = (hi - lo) / max(hi, 1e-4);
		float l2 = dot(col, vec3(0.299, 0.587, 0.114));
		col = max(mix(vec3(l2), col, 1.0 + g_vibrance * (1.0 - sat)), vec3(0.0));
	}
	col += g_lift * (1.0 - min(col, vec3(1.0)));
	if (g_shoulder > 0.0) {
		// Rolls the highlights off and leaves the pivot where it was.
		col = col * (1.0 + g_shoulder * g_pivot) / (1.0 + g_shoulder * col);
	}
	if (g_sat != 1.0) {
		float ls = dot(col, vec3(0.2126, 0.7152, 0.0722));
		float warm = smoothstep(0.05, 0.3, col.r - col.b) * smoothstep(0.15, 0.6, ls);
		col = max(mix(vec3(ls), col, mix(g_sat, 1.0, warm)), vec3(0.0));
	}
	if (g_mist > 0.0 || g_halation > 0.0) {
		// Sixteen taps on two rings (3 and 7 low-res pixels): a cheap soft blur of the scene.
		vec3 bl = vec3(0.0);
		float hl = 0.0;
		for (int i = 0; i < 8; i++) {
			float a = float(i) * 0.785398 + 0.39;
			vec2 o = vec2(cos(a), sin(a)) * px;
			vec3 s1 = texture(screen_tex, SCREEN_UV + o * 3.0).rgb;
			vec3 s2 = texture(screen_tex, SCREEN_UV + o * 7.0).rgb;
			bl += s1 + s2;
			hl += max(dot(s1, vec3(0.2126, 0.7152, 0.0722)) - 0.45, 0.0) + 1.5 * max(dot(s2, vec3(0.2126, 0.7152, 0.0722)) - 0.45, 0.0);
		}
		bl *= g_gain / 16.0;
		col = mix(col, max(col, bl), g_mist);
		col += vec3(1.0, 0.55, 0.3) * (hl / 16.0) * g_halation * 2.0;
	}
	float edge_dist = length((SCREEN_UV - 0.5) * vec2(1.0, 0.8));
	col *= 1.0 - (vignette + g_vignette) * smoothstep(0.3, 0.75, edge_dist);
	if (g_grain > 0.0) {
		float n = hash(FRAGCOORD.xy + fract(TIME * 7.13) * vec2(91.3, 37.7)) - 0.5;
		col = max(col * (1.0 + n * g_grain * 4.0) + n * g_grain * 0.02, vec3(0.0));
	}

	bool light_weather = lens && lens_weather;
	bool sheltered = false;
	if (cabin_active && lens && c < CABIN_REACH && (rain > 0.0 || snowfall > 0.0)) {
		sheltered = all(lessThanEqual(abs((view_to_cabin * vec4(vc, 1.0)).xyz), cabin_half_size));
	}
	if (rain > 0.0 && !sheltered) {
		// Rain: a grey veil by day, and three layers of falling streaks (far: short,
		// slow, many; near: long, fast, few), drifting with the view.
		col = mix(col, vec3(luma) * 0.92 + 0.02, 0.18 * rain * daylight);
		vec2 f = FRAGCOORD.xy;
		float s = 0.0;
		if (lens && rain_lens) {
			// Forward travel spreads away from the centre of the lens, while sideways travel
			// shifts the whole field. The nearer layer feels more of both.
			s = street_rain(f, vec2(11.0, 70.0), 13.0, SCREEN_UV, 1.0, 0.4 * rain * rain_density, 13.0);
			if (!light_weather) {
				s += street_rain(f, vec2(5.0, 34.0), 5.0, SCREEN_UV, 0.35, 0.60 * rain * rain_density, 1.0) * 0.65;
			}
		} else {
			if (!light_weather) {
				s = rain_layer(f + rain_shift * 0.35, vec2(5.0, 34.0), 220.0, 5.0, 0.18, 0.55 * rain * rain_density, 1.0) * 0.45
						+ rain_layer(f + rain_shift * 0.6, vec2(7.0, 48.0), 320.0, 8.0, 0.2, 0.5 * rain * rain_density, 7.0) * 0.7;
			}
			s += rain_layer(f + rain_shift, vec2(11.0, 70.0), 460.0, 13.0, 0.22, 0.4 * rain * rain_density, 13.0);
		}
		vec3 drop = mix(vec3(0.42, 0.46, 0.62), vec3(0.78, 0.82, 0.88), daylight);
		col = mix(col, drop, clamp(s, 0.0, 1.0) * 0.55);
	}

	if (snowfall > 0.0 && !sheltered) {
		// Snowfall: a faint veil by day, and three layers of flakes (far: small, slow, many;
		// near: two-pixel, faster, few), drifting with the view; they take the light behind them.
		col = mix(col, vec3(0.62, 0.64, 0.7), 0.06 * snowfall * daylight);
		vec2 f = FRAGCOORD.xy;
		float far = 0.0;
		if (!light_weather && simple_snow < 0.5) {
			far = snow_layer(f + rain_shift * 0.3, 8.0, 14.0, 2.5, 0.45 * snowfall, vec2(1.0), 2.0).x;
		}
		vec2 mid = vec2(0.0);
		if (!light_weather) {
			mid = snow_layer(f + rain_shift * 0.6, 14.0, 24.0, 4.0, 0.45 * snowfall, vec2(3.0, 4.5), 8.0);
		}
		vec2 near = snow_layer(f + rain_shift, 30.0, 40.0, 8.0, 0.35 * snowfall, vec2(5.0, 7.0), 14.0);
		float fl = clamp(far * 0.5 + mid.x * 0.75 + near.x, 0.0, 1.0);
		float bl = dot(col, vec3(0.299, 0.587, 0.114));
		// a faint blue-grey rim so a flake still reads over white snow (art review, boar reel)
		float rim = max(near.y, mid.y);
		col = mix(col, col * vec3(0.8, 0.84, 0.92), step(0.01, rim) * (1.0 - step(0.01, near.x + mid.x)) * smoothstep(0.55, 0.85, bl));
		vec3 flake = mix(vec3(0.5, 0.53, 0.62), vec3(0.95, 0.97, 1.0), daylight) + col * 0.5 + vec3(bl * 0.35);
		col = mix(col, flake, fl * 0.9);
	}

	if (levels > 0.5) {
		vec3 s = pow(col, vec3(1.0 / 2.2));
		s = floor(s * levels + 0.5) / levels;
		col = pow(s, vec3(2.2));
	}
	ALBEDO = col;
}
