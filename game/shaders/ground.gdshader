shader_type spatial;
// Ground, parks, paths, roads, markings and rails. UV.x carries each layer's
// depth bias: the vertex is pulled that many metres towards the camera in
// depth only (with an orthographic camera it doesn't move on screen), so a
// layer always draws over the one beneath it even where both follow the terrain.
// UV.y is the layer id (map_builder.gd L_*), UV2 is metres along/across the
// street so paving runs with it. A baked occlusion map darkens the ground next
// to walls, under parked cars and beneath trees. At night the baked street-lamp
// pools (night.gdshaderinc) light it up, and the river glints.
//
// v0.9: the surface map (tools/bake_water.py: shore distance, flow, what reflects,
// bridge decks) gives the river and ponds depth colour from the shore inwards, a
// current drifting north along the river, shore foam and sun sparkles; at night the
// lamps' light becomes broken columns of reflection on the water instead of pools,
// and nothing under a bridge deck gets the deck lamps' pools. In the rain (`wetness`,
// weather.gd) asphalt and paving go darker with a sheen of the sky; standing water (the
// surface map's G byte on dry land: gutters along the kerbs and a few dips, ADR-0036) lies
// darker still with rings where the drops land. post.gdshader mirrors what stands on screen
// into that water, and wet_streaks.gdshader draws each lamp's streak at its mirror point.
//
// Loop 1: where the occlusion ghost (ghost.gdshaderinc) shows a building's footprint
// through its dither, the buildings' baked shade is lifted (ao_map red; the parked cars'
// and trees' shade in green stays) and, inside the footprint, which its own building
// always shades, the sunlight it would get is given back (ghost_sun), so the street
// round the car reads as bright as the street outside the ghost.
//
// Loop 3b-2: layers 16 (sand), 17 (a natural bank's wet bands, a sandbar's rim), 18 (the
// foam line on a natural waterline) and 19 (the tram bed's slabs), map_builder.gd L_SAND,
// L_WET, L_FOAM, L_TRAMBED.
//
// Conditions here are all(bvecN(...)) / any(bvecN(...)), not && / ||: a short-circuit is a branch,
// and Adreno 6xx drivers only link a shader with so many (scripts/gpu_quirks.gd); keep new ones that
// way. tools/check_shader_budget.gd counts the budget.

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"
#include "res://shaders/ghost.gdshaderinc"
#include "res://shaders/tunnel_cut.gdshaderinc"

uniform float clouds = 0.18;
uniform bool debug_ao = false;
uniform float ao_strength = 1.0;
// The sun's light (linear colour x energy x how much of it to give back) and the way
// to it (world space), for ghosted footprints (main.gd).
uniform vec3 ghost_sun = vec3(0.0);
uniform vec3 ghost_sun_dir = vec3(0.0, 1.0, 0.0);
// F's ask (2026-11-07): the car's ground height (main.gd _update_ghost; -1e4: off). A bridge or
// viaduct deck's own surface more than DECK_GHOST_OVER m over it is cut by the occlusion ghost
// like a building, so the car and the traffic under the Trasa show through it.
uniform float ghost_car_y = -10000.0;
global uniform float street_tone;
global uniform float wetness;
// Winter (Settings → Pora roku, weather.gd set_season): 0..1 snow cover.
global uniform float snow_cover;
global uniform float simple_snow;
global uniform float rain;
global uniform float moon_path;
varying vec3 world_pos;
varying vec2 street;
varying float layer;

// The look loop (2026-10-28), calmer day colours (the overcast rain-day look as the guide):
// grass less yellow (a multiplier on its linear colour) and with less chroma (the share
// kept), cycle lanes in brick red (sRGB), the river by day a grey-green-blue lowland river
// (sRGB, the colour its depth shading starts from; at night it keeps the old one).
const vec3 GRASS_TINT = vec3(0.86, 1.0, 1.2);
const float GRASS_CHROMA = 0.88;
const vec3 GRASS_STREET = vec3(0.62, 0.56, 0.78);
const vec3 BRICK = vec3(0.6, 0.31, 0.28);
const vec3 DAY_WATER = vec3(0.41, 0.6, 0.6);
// The deck ghost: a deck's surface this far over the car's ground or more is cut (a car on the
// deck itself, or on a ramp beside it, keeps its road), keeping building.gdshader's ghost_keep.
const float DECK_GHOST_OVER = 2.5;
const float DECK_GHOST_KEEP = 0.0;
const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
// Lot paint drapes onto the terrain with the fill. Its depth bias clears both
// MINOR_ROAD_BIAS and the higher, more coarsely draped road surface inside a lot.
const float LOT_PAINT_BIAS = 0.46;
// Under a street-level lens no layer lies more than this many metres higher than it is; the thin ones, which only have to
// clear the grass, get their share first.
const float LENS_LIFT = 0.09;
// Road paint and rails on top of that: 8 mm over the asphalt was less than its long pieces sag, and zebras and rails
// broke up into crumbs from behind the car (2026-12-31).
const float PAINT_LIFT = 0.09;
// The bare ground under all that is drawn as if it lay this much lower (metres, depth alone): a street's asphalt spans up to
// 10 m in one piece, and where the ground bulges under it pale patches of pavement stood in the road (2026-12-31).
const float GROUND_SINK = 0.15;
// And then the whole ground lies lower again by what the road is lifted, so that the road is never drawn over what stands on
// it: the lifts alone covered the lowest 7 cm of every wheel, shoe and fence (2027-01-01). Not the kerb stones (map_builder.gd
// L_ISLAND): a stop's platform stands against them, and its dark side came through as a dashed line.
const float LENS_CLEAR = 0.09;
const float LENS_CLEAR_KERB = 14.0;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	street = UV2;
	layer = UV.y;
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float bias = max(UV.x, layer == 23.0 ? LOT_PAINT_BIAS : 0.0);
	// Through a street-level lens (eye_view.gd) a shifted layer would slide on the screen, so the bias
	// goes on the depth alone, as a share of it. A share draws the ground as if it lay that share of the
	// lens's height nearer to it, so the share falls as the lens rises: else the road covers wheels and the
	// feet of fences by half a metre under a high lens (F, 2026-12-26).
	float lens = 1.0 - PROJECTION_MATRIX[3].w;
	view.z += bias * (1.0 - lens);
	POSITION = PROJECTION_MATRIX * view;
	float above = max(CAMERA_POSITION_WORLD.y - world_pos.y, 0.5);
	POSITION.z *= 1.0 + (min(0.18 * bias * above, LENS_LIFT * (1.0 - exp(-5.0 * bias)) + PAINT_LIFT * smoothstep(0.3, 0.36, bias) - GROUND_SINK * float(UV.y < -0.5)) - LENS_CLEAR * float(layer != LENS_CLEAR_KERB)) / above * lens;
}

// The lamps on the river (F, 2026-11-15: "the lighting of the bridge and the water"): each lamp
// a long, narrow, broken column of light running towards the viewer (a point light on rippled
// water), not a copy of its round pool, and under it a faint slow wash of the whole lit deck.
// Six taps of the light map, further apart the further out, so the column breaks up by itself.
vec3 lamp_columns(vec2 wp, vec2 away, float speed) {
	vec3 core = vec3(0.0);
	vec3 wash = vec3(0.0);
	// The taps slide a little from place to place, so the column has no even rungs.
	float jitter = (value_noise(wp * 0.45) - 0.5) * 0.4;
	for (int k = 0; k < 6; k++) {
		float fk = float(k);
		vec3 l = lamp_light(wp + away * (5.0 + fk * (8.0 + fk) + jitter * (1.0 + fk)));
		float b = clamp(dot(l, vec3(0.45, 0.45, 0.1)), 0.0, 1.5);
		// In the rain the far taps fall off faster: drops break a long column up sooner.
		float fall = 1.0 - (0.13 + 0.04 * rain) * fk;
		// Only the pool's bright middle makes the column: a narrow core (F's night reel,
		// 2026-12-07; Codex review: the wider core merged neighbouring lamps into round blotches).
		core = max(core, l * smoothstep(0.7, 1.0, b) * fall);
		wash = max(wash, l * fall);
	}
	vec2 side = vec2(-away.y, away.x);
	// Rain deepens the gaps between the dashes (drops on the surface), the column stays long.
	float dash = smoothstep(0.4 + 0.15 * rain, 0.7 + 0.1 * rain, value_noise(vec2(dot(wp, side) * 0.45, dot(wp, away) * 1.4 + TIME * speed)));
	float slow = value_noise(vec2(dot(wp, side) * 0.15, dot(wp, away) * 0.5 + TIME * 0.3));
	// Narrow streaks across the lit water with dark water between them (tuned on the Mac,
	// 2026-12-08: the core alone left one wide speckled patch below a lit boulevard).
	float column = smoothstep(0.48, 0.68, value_noise(vec2(dot(wp, side) * 0.56 + (slow - 0.5) * 0.55, 0.5)));
	return core * column * (0.2 + 1.7 * dash) + wash * 0.01 * (0.4 + slow);
}

// 1 on the joint lines of a square grid of the given size (metres), else 0.
float joints(vec2 p, float size, float width) {
	vec2 d = abs(fract(p / size + 0.5) - 0.5) * size;
	return 1.0 - step(width, min(d.x, d.y));
}

// R2 of docs/design/start-area-real.md (2026-11-01): Plac Centralny, the square laid in 2024-25
// south and west of the Museum of Modern Art, paves the lost pre-war quarter into the ground:
// the tenements' outlines in red and grey slabs, their courtyards in reused granite setts, and
// its walks (the mapped footways, which follow the 1939 streets) in granite setts. Drawn inside
// the square, in Marszałkowska's frame (first_scene.gd FRAME_O / FRAME_S / FRAME_T: s metres
// north along the street, t metres east of it). The plots follow the old grid's direction and
// rhythm, not a surveyed plan (the orthophoto check on the Mac sets them exactly).
const vec2 CENTRALNY_O = vec2(-937.0, 210.1);
const vec2 CENTRALNY_S = vec2(-0.34917, -0.93706);
const vec2 CENTRALNY_T = vec2(0.93706, -0.34917);
const vec4 CENTRALNY_BOX = vec4(-45.0, 92.0, -245.0, -23.0);   // s0, s1, t0, t1
const float PLOT_WIDE = 19.0;    // a tenement's frontage (along s)
const float PLOT_DEEP = 24.0;    // a plot's depth (along t): the house and its courtyard
const float HOUSE_DEEP = 15.0;   // the house's own depth from the plot's front

// Plac Centralny's stones at the point wp on a plaza (walk = false) or a footway (walk = true):
// the colour (sRGB), or alpha 0 outside the square.
vec4 centralny(vec2 wp, bool walk) {
	vec2 r = wp - CENTRALNY_O;
	float s = dot(r, CENTRALNY_S);
	float t = dot(r, CENTRALNY_T);
	if (any(bvec4(s < CENTRALNY_BOX.x, s > CENTRALNY_BOX.y, t < CENTRALNY_BOX.z, t > CENTRALNY_BOX.w))) {
		return vec4(0.0);
	}
	vec2 p = vec2(s, t);
	if (walk) {
		// The walks: granite setts in rows.
		vec2 cell = floor(p / vec2(0.2, 0.15));
		float j = joints(p, 0.18, 0.02);
		return vec4(vec3(0.62, 0.6, 0.57) * (0.92 + 0.14 * hash12(cell)) * (1.0 - 0.15 * j), 1.0);
	}
	float ks = fract(s / PLOT_WIDE) * PLOT_WIDE;
	float kt = fract(t / PLOT_DEEP) * PLOT_DEEP;
	float edge = min(min(ks, PLOT_WIDE - ks), min(kt, PLOT_DEEP - kt));
	bool house = kt < HOUSE_DEEP;
	if (any(bvec2(edge < 0.6, (abs(kt - HOUSE_DEEP) < 0.3)))) {
		// The outline: red slabs, every other plot's grey.
		bool red = mod(floor(s / PLOT_WIDE) + floor(t / PLOT_DEEP), 2.0) < 1.0;
		vec3 c = red ? vec3(0.66, 0.38, 0.32) : vec3(0.52, 0.52, 0.51);
		return vec4(c * (0.95 + 0.08 * hash12(floor(wp * 2.0))), 1.0);
	}
	if (house) {
		// Where a house stood: large pale grey slabs.
		float j = joints(p, 1.2, 0.04);
		return vec4(vec3(0.78, 0.77, 0.74) * (0.96 + 0.06 * hash12(floor(p / 1.2))) * (1.0 - 0.1 * j), 1.0);
	}
	// Its courtyard: reused setts, warmer.
	float j = joints(p, 0.24, 0.03);
	return vec4(vec3(0.7, 0.65, 0.58) * (0.92 + 0.12 * hash12(floor(p / 0.24))) * (1.0 - 0.15 * j), 1.0);
}

// First-scene item 4 (2026-11-02): around the start (Marszałkowska from Rondo Dmowskiego to
// the tram stop north of the museum: both pavements, the paving round the museum, Pasaż Wiecha
// behind the stores; the frame above) the wide pavements, drawn as plazas, `paving` surfaces or
// bare ground, are Warsaw's grey concrete and granite, not the warm beige and sand the rest of
// the map keeps (the city-wide choice is parked in QUESTIONS.md), a touch cooler than R3's
// footways so they still read grey in the warm day light. Plac Centralny keeps its own stones.
// START_BOX is s0, s1, t0, t1; the grey fades out over START_FADE metres at its edge.
const vec4 START_BOX = vec4(-265.0, 365.0, -80.0, 95.0);
const float START_FADE = 12.0;
const vec3 START_PLAZA = vec3(0.8, 0.8, 0.785);
const vec3 START_PAVING = vec3(0.835, 0.835, 0.82);
// Empty ground (F, 2026-12-03): a quarter of the map is bare ground (layer -1: what no road, path,
// area or surface covers: pavements by the streets, courtyards, lots). It was one flat beige that
// read as brown earth in warm light. It is now weathered grey concrete pavement slabs (0.5 m,
// laid north-south) with large darker weathering patches; the joints fade out where a slab is
// under ~2 pixels so the helicopter view does not shimmer. The colour lives here, not in the
// vertex colour, so the runtime build, the prebuilt sectors and the far proxies
// (MapBuilder.COL["pavement"], tools/check_ground.py) agree without a re-bake.
const vec3 PAVEMENT = vec3(0.61, 0.63, 0.67);
const vec3 PAVEMENT_WORN = vec3(0.53, 0.55, 0.58);

// The start's frame at wp: x = s, y = t, z = how much of its grey applies (0 outside the box,
// 1 inside its faded edge).
vec3 start_frame(vec2 wp) {
	vec2 r = wp - CENTRALNY_O;
	float s = dot(r, CENTRALNY_S);
	float t = dot(r, CENTRALNY_T);
	float k = min(min(s - START_BOX.x, START_BOX.y - s), min(t - START_BOX.z, START_BOX.w - t));
	return vec3(s, t, clamp(k / START_FADE, 0.0, 1.0));
}

// K6 (2026-11-01): the carriageway of Krakowskie Przedmieście (and the top of Nowy Świat) is
// granite setts, not asphalt. KP_LINE is the street's centreline from the map (a 17-point
// simplification of the mapped ways, from the Castle Square end to Świętokrzyska); the setts show
// where an asphalt fragment lies within KP_HALF of it. The box test keeps the cost off every
// other road.
const vec4 KP_BOX = vec4(-740.0, -406.0, -1350.0, -338.0);   // x0, x1, z0, z1
const float KP_HALF = 7.0;
const vec2 KP_LINE[17] = vec2[17](
	vec2(-717.0, -1333.0), vec2(-696.0, -1279.0), vec2(-680.0, -1206.0), vec2(-666.0, -1095.0),
	vec2(-650.0, -1041.0), vec2(-621.0, -973.0), vec2(-600.0, -922.0), vec2(-577.0, -867.0),
	vec2(-555.0, -812.0), vec2(-530.0, -752.0), vec2(-500.0, -673.0), vec2(-471.0, -600.0),
	vec2(-446.0, -534.0), vec2(-436.0, -493.0), vec2(-434.0, -465.0),
	vec2(-421.6, -378.2), vec2(-413.4, -334.4));

// 1 where wp lies on Krakowskie Przedmieście's carriageway, else 0.
float kp_setts_at(vec2 wp) {
	if (any(bvec4(wp.x < KP_BOX.x, wp.x > KP_BOX.y, wp.y < KP_BOX.z, wp.y > KP_BOX.w))) {
		return 0.0;
	}
	float best = 1e4;
	for (int i = 0; i < 16; i++) {
		vec2 a = KP_LINE[i];
		vec2 ab = KP_LINE[i + 1] - a;
		float t = clamp(dot(wp - a, ab) / dot(ab, ab), 0.0, 1.0);
		best = min(best, length(wp - a - ab * t));
	}
	return 1.0 - smoothstep(KP_HALF - 0.4, KP_HALF, best);
}

// Próżna (F's photos, 2026-11-08; docs/landmarks/photo-reports/prozna.md): the one-way street is
// granite setts kerb to kerb, and its pavements are pale grey granite slabs behind a darker kerb
// stone. PZ_LINE is the street's centreline from the map (Plac Grzybowski to Marszałkowska); the box
// test keeps the cost off every other fragment.
const vec4 PZ_BOX = vec4(-1390.0, -1195.0, -325.0, -222.0);   // x0, x1, z0, z1
const float PZ_HALF = 3.15;
const vec2 PZ_LINE[4] = vec2[4](
	vec2(-1361.0, -243.6), vec2(-1352.0, -247.3), vec2(-1279.1, -277.2), vec2(-1240.0, -293.1));

// Distance from wp to Próżna's centreline (1e4 outside the box).
float pz_dist(vec2 wp) {
	if (any(bvec4(wp.x < PZ_BOX.x, wp.x > PZ_BOX.y, wp.y < PZ_BOX.z, wp.y > PZ_BOX.w))) {
		return 1e4;
	}
	float best = 1e4;
	for (int i = 0; i < 3; i++) {
		vec2 a = PZ_LINE[i];
		vec2 ab = PZ_LINE[i + 1] - a;
		float t = clamp(dot(wp - a, ab) / dot(ab, ab), 0.0, 1.0);
		best = min(best, length(wp - a - ab * t));
	}
	return best;
}

// Trasa W-Z's two slip roads under Plac Zamkowy (F's photos from the square, 2026-11-15): Grodzka
// (the Castle side, climbing past Pałac pod Blachą to the tunnel) and Nowy Zjazd (St Anne's side,
// down to Mariensztat) are granite setts from the crossing at the Stare Miasto stop on, laid in
// segmental arcs, with two rows of bigger, darker granite stones along each kerb as the gutter.
// WZ_LINE is both centrelines from the map (ways 3708 + 247 and 246 + 4393, simplified to 0.3 m),
// x, z and the half width the setts reach (blended along each piece: a line starts at 0 just past
// its zebra, so the setts begin square there, not in a round cap over the crossing); a point with a
// negative half breaks the two lines apart. The box test keeps the cost off every other fragment,
// and the loop has no branch.
const vec4 WZ_BOX = vec4(-646.0, -423.0, -1514.0, -1379.0);   // x0, x1, z0, z1
const float WZ_ARC = 1.8;      // an arc's span across the road (m)
const float WZ_GUTTER = 0.5;   // the gutter's width inside the drawn edge (m)
const int WZ_N = 29;
const vec3 WZ_LINE[29] = vec3[29](
	vec3(-641.0, -1424.1, 0.0), vec3(-640.4, -1424.3, 3.4), vec3(-637.9, -1425.1, 3.4), vec3(-634.0, -1425.8, 3.4),
	vec3(-588.0, -1428.3, 3.4), vec3(-572.4, -1430.1, 3.4), vec3(-560.4, -1432.4, 3.4), vec3(-548.1, -1435.5, 3.4),
	vec3(-535.9, -1439.4, 3.4), vec3(-525.1, -1443.4, 3.4), vec3(-518.6, -1446.4, 3.4), vec3(-510.7, -1451.3, 3.4),
	vec3(-505.4, -1456.3, 3.4), vec3(-503.0, -1459.2, 3.4), vec3(-498.8, -1466.0, 3.4), vec3(-495.9, -1473.0, 3.4),
	vec3(-494.0, -1481.0, 3.4), vec3(-492.2, -1503.0, 3.4), vec3(-492.2, -1503.0, -1.0),
	vec3(-640.0, -1394.7, 0.0), vec3(-639.4, -1394.5, 3.2), vec3(-634.5, -1392.8, 3.2), vec3(-620.1, -1389.3, 3.2),
	vec3(-606.9, -1387.9, 3.2), vec3(-594.9, -1388.3, 3.2), vec3(-507.0, -1404.3, 3.2), vec3(-479.6, -1408.6, 3.2),
	vec3(-460.0, -1409.6, 3.2), vec3(-434.8, -1408.0, 3.2));

// The slip roads' frame at wp: x metres along the line, y metres across it (signed), z how far
// inside the setts' edge (positive on the setts; -1e4 outside the box).
vec3 wz_frame(vec2 wp) {
	vec3 best = vec3(0.0, 0.0, -1e4);
	if (any(bvec4(wp.x < WZ_BOX.x, wp.x > WZ_BOX.y, wp.y < WZ_BOX.z, wp.y > WZ_BOX.w))) {
		return best;
	}
	float run = 0.0;
	for (int i = 0; i < WZ_N - 1; i++) {
		vec3 a = WZ_LINE[i];
		vec3 b = WZ_LINE[i + 1];
		vec2 ab = b.xy - a.xy;
		float len = max(length(ab), 1e-3);
		vec2 dir = ab / len;
		float t = clamp(dot(wp - a.xy, dir), 0.0, len);
		vec2 off = wp - a.xy - dir * t;
		float inside = mix(a.z, b.z, t / len) - length(off);
		float take = step(best.z, inside);
		best = mix(best, vec3(run + t, dir.x * off.y - dir.y * off.x, inside), take);
		run += len;
	}
	return best;
}

// Karowa's serpentine (F, 2026-11-20; docs/landmarks/specs/wiadukt_markiewicza.md): from the
// viaduct's west end over Wiadukt Markiewicza, round the loop, through the two arches and down to
// the bend at the escarpment's foot, the carriageway is granite setts in segmental arcs (the
// "fish scale" the 2006-07 restoration found under the asphalt; Mapillary 2019-2025), the paint
// kept (the double line under the arches). The map's lines (KR_LINE, as WZ_LINE: x, z, the setts'
// half width; printed by tools/karowa_road.py --setts, its --check compares), drawn by the W-Z slip
// roads' setts. The box test keeps the cost off every other fragment, and the lines are cut into parts
// with a box each (KR_PART: first point, last point, metres along where it starts): a pixel on the
// setts measures about 7 of the 65 pieces, 15 at most.
const vec4 KR_BOX = vec4(-363.0, -270.0, -990.0, -878.0);   // x0, x1, z0, z1
const int KR_PARTS = 20;
const vec3 KR_LINE[72] = vec3[72](
	vec3(-337.6, -934.8, 5.25), vec3(-348.8, -945.9, 5.25), vec3(-356.2, -955.9, 5.25), vec3(-357.3, -958.5, 5.18),
	vec3(-357.8, -964.1, 4.87), vec3(-356.7, -969.7, 4.70), vec3(-355.6, -972.3, 4.70), vec3(-352.1, -976.7, 4.70),
	vec3(-349.7, -979.2, 4.70), vec3(-346.9, -981.0, 4.70), vec3(-340.6, -983.2, 4.70), vec3(-337.2, -983.4, 4.70),
	vec3(-333.6, -982.9, 4.70), vec3(-330.1, -981.8, 4.70), vec3(-327.0, -979.9, 4.70), vec3(-324.3, -977.5, 4.70),
	vec3(-322.0, -974.8, 4.70), vec3(-303.7, -941.6, 4.83), vec3(-301.4, -938.2, 5.14), vec3(-299.2, -933.5, 5.51),
	vec3(-298.5, -928.1, 5.60), vec3(-300.0, -921.6, 5.60), vec3(-301.7, -918.5, 5.60), vec3(-305.8, -913.1, 5.60),
	vec3(-311.5, -907.9, 5.60), vec3(-314.5, -905.8, 5.60), vec3(-318.8, -903.4, 5.60), vec3(-327.0, -900.2, 5.60),
	vec3(-335.0, -899.3, 5.60), vec3(-341.3, -900.8, 5.31), vec3(-344.1, -902.3, 5.02), vec3(-346.8, -904.0, 4.68),
	vec3(-349.7, -907.2, 4.20), vec3(-355.8, -916.1, 3.50), vec3(-337.6, -934.8, 3.00), vec3(-325.2, -911.4, 3.00),
	vec3(-316.1, -889.9, 3.00), vec3(-314.4, -887.3, 3.01), vec3(-312.5, -885.6, 3.01), vec3(-309.8, -884.6, 3.03),
	vec3(-304.5, -884.5, 3.05), vec3(-299.2, -886.8, 3.09), vec3(-294.0, -890.8, 3.13), vec3(-288.9, -896.2, 3.17),
	vec3(-286.1, -900.3, 3.19), vec3(-282.9, -907.2, 3.20), vec3(-282.9, -907.2, 3.20), vec3(-288.9, -906.7, 3.12),
	vec3(-293.6, -907.1, 3.02), vec3(-296.3, -908.2, 3.00), vec3(-312.8, -920.9, 3.00), vec3(-337.6, -934.8, 3.00),
	vec3(-282.1, -948.6, 5.10), vec3(-279.0, -940.2, 5.10), vec3(-277.9, -934.8, 5.10), vec3(-277.4, -925.5, 5.10),
	vec3(-279.0, -918.8, 5.10), vec3(-281.6, -913.1, 5.10), vec3(-284.5, -908.2, 5.10), vec3(-334.5, -934.5, 1.50),
	vec3(-325.8, -925.4, 5.50), vec3(-321.3, -919.4, 8.50), vec3(-316.7, -921.6, 4.20), vec3(-320.4, -918.2, 4.20),
	vec3(-324.6, -915.6, 4.20), vec3(-287.0, -911.9, 6.80), vec3(-290.7, -906.1, 6.80), vec3(-295.7, -900.1, 6.80),
	vec3(-301.5, -894.9, 6.80), vec3(-308.0, -890.5, 6.80), vec3(-315.0, -887.1, 6.80), vec3(-320.6, -885.2, 6.80));
const vec4 KR_PART_BOX[20] = vec4[20](
	vec4(-362.7, -332.2, -963.9, -929.4), vec4(-363.1, -346.8, -982.0, -953.2), vec4(-356.9, -332.4, -988.2, -971.9), vec4(-342.0, -322.2, -988.2, -975.1),
	vec4(-332.2, -296.2, -985.1, -933.0), vec4(-307.4, -292.8, -943.9, -912.8), vec4(-320.2, -296.0, -924.2, -900.1), vec4(-347.0, -308.8, -911.5, -893.6),
	vec4(-361.2, -335.9, -921.5, -895.4), vec4(-340.7, -311.3, -937.9, -884.2), vec4(-317.6, -296.0, -890.5, -881.3), vec4(-302.5, -279.6, -910.5, -883.5),
	vec4(-296.9, -279.6, -910.5, -903.4), vec4(-340.7, -290.5, -937.9, -904.0), vec4(-287.3, -272.2, -953.8, -920.3), vec4(-289.7, -272.2, -930.7, -903.0),
	vec4(-343.1, -312.7, -943.1, -910.8), vec4(-328.9, -312.4, -925.9, -911.3), vec4(-308.4, -280.1, -918.8, -888.0), vec4(-327.5, -294.6, -901.8, -878.3));
const vec3 KR_PART[20] = vec3[20](
	vec3(0.0, 3.0, 0.00), vec3(3.0, 7.0, 31.03), vec3(7.0, 11.0, 50.81), vec3(11.0, 14.0, 67.68),
	vec3(14.0, 18.0, 78.62), vec3(18.0, 22.0, 127.79), vec3(22.0, 25.0, 148.63), vec3(25.0, 29.0, 166.79),
	vec3(29.0, 33.0, 195.04), vec3(34.0, 37.0, 242.61), vec3(37.0, 41.0, 295.55), vec3(41.0, 45.0, 312.06),
	vec3(46.0, 48.0, 338.62), vec3(48.0, 51.0, 349.35), vec3(52.0, 55.0, 458.71), vec3(55.0, 58.0, 482.49),
	vec3(59.0, 61.0, 557.83), vec3(62.0, 64.0, 583.02), vec3(65.0, 68.0, 630.77), vec3(68.0, 71.0, 653.25));

// The deck's circle (karowa.gd MK_C, its roadway's middle) and the tyre marks of the rally's last
// stage on it: three soft paired arcs, each drifting off the line as its angle grows (radius at the
// middle, drift per radian, middle angle, half length in radians).
const vec2 KR_C = vec2(-336.0, -939.0);
const vec3 KR_SKID_R = vec3(38.2, 40.6, 42.3);
const vec3 KR_SKID_D = vec3(3.4, -2.6, 4.2);
const vec3 KR_SKID_A = vec3(0.62, 1.12, 1.42);
const vec3 KR_SKID_L = vec3(0.34, 0.27, 0.2);

// How dark the rubber is at wp, 0 to 1: the arcs' two tyre lines, 1.5 m apart, faded at both ends.
float kr_skid(vec2 wp) {
	vec2 d = wp - KR_C;
	vec3 da = vec3(atan(d.y, d.x)) - KR_SKID_A;
	vec3 off = abs(abs(vec3(length(d)) - KR_SKID_R - KR_SKID_D * da) - 0.75);
	vec3 mark = (1.0 - smoothstep(vec3(0.08), vec3(0.2), off)) * (1.0 - smoothstep(KR_SKID_L * 0.55, KR_SKID_L, abs(da)));
	return max(mark.x, max(mark.y, mark.z));
}

// Karowa's frame at wp (as wz_frame; -1e4 in z outside the box).
vec3 kr_frame(vec2 wp) {
	vec3 best = vec3(0.0, 0.0, -1e4);
	if (any(bvec4(wp.x < KR_BOX.x, wp.x > KR_BOX.y, wp.y < KR_BOX.z, wp.y > KR_BOX.w))) {
		return best;
	}
	for (int k = 0; k < KR_PARTS; k++) {
		vec4 box = KR_PART_BOX[k];
		if (any(bvec4(wp.x < box.x, wp.x > box.y, wp.y < box.z, wp.y > box.w))) {
			continue;
		}
		vec3 part = KR_PART[k];
		float run = part.z;
		for (int i = int(part.x); i < int(part.y); i++) {
			vec3 a = KR_LINE[i];
			vec3 b = KR_LINE[i + 1];
			vec2 ab = b.xy - a.xy;
			float len = length(ab);
			vec2 dir = ab / len;
			float along = dot(wp - a.xy, dir);
			float t = clamp(along, 0.0, len);
			vec2 off = wp - a.xy - dir * t;
			float inside = mix(a.z, b.z, t / len) - length(off);
			// (`along` runs on past a line's end, so the rows of setts go on in its round cap.)
			best = mix(best, vec3(run + along, dir.x * off.y - dir.y * off.x, inside), step(best.z, inside));
			run += len;
		}
	}
	return best;
}

// Plac Piłsudskiego: measured in the field's own frame (docs/areas/plac_pilsudskiego.md).
// PLAC_BOX bounds the field and its walks in world xz. All finer tests stay inside it.
const vec4 PLAC_BOX = vec4(-890.0, -695.0, -890.0, -678.0);  // x0, x1, z0, z1
const vec2 PLAC_ORIGIN = vec2(-800.0, -790.0);
const vec2 PLAC_U = vec2(0.969445, -0.245307);              // -14.2° from +x towards +z
const vec2 PLAC_V = vec2(0.245307, 0.969445);
const vec3 PLAC_LIGHT = vec3(203.0, 206.0, 209.0) / 255.0;
const vec3 PLAC_DARK = vec3(178.0, 182.0, 187.0) / 255.0;
const vec3 PLAC_BAND = vec3(150.0, 153.0, 156.0) / 255.0;
const vec3 PLAC_BORDER = vec3(125.0, 126.0, 123.0) / 255.0;
const vec3 PLAC_WALK = vec3(196.0, 194.0, 187.0) / 255.0;
const vec3 PLAC_WALK_JOINT = vec3(169.0, 168.0, 162.0) / 255.0;

// Signed distance to the sides in the field's frame, positive inside (L-infinity).
#define PLAC_RECT(p, u0, v0, u1, v1) min(min((p).x - (u0), (u1) - (p).x), min((p).y - (v0), (v1) - (p).y))

float plac_at(vec2 p) {
	// The rectangles overlap at the arm roots, so the inward 0.5 m border has no seams there.
	float east = PLAC_RECT(p, -10.0, -53.6, 81.5, 63.3);
	float shoulders = PLAC_RECT(p, -26.0, -44.3, 81.5, 53.2);
	float tomb = PLAC_RECT(p, -79.0, -14.4, 81.5, 23.1);
	return max(east, max(shoulders, tomb));
}

float plac_walk_at(vec2 p) {
	float north = PLAC_RECT(p, -10.0, -76.0, 5.6, -53.6);
	// The stair in plan opens into a fan where the walk reaches the Metropolitan corner.
	float corner = PLAC_RECT(p, -25.4, -104.0, 5.6, -64.8);
	corner = min(corner, p.y + 103.3 - 0.90 * (p.x + 25.4));
	float south = PLAC_RECT(p, -10.3, 63.3, 5.2, 112.0);
	south = min(south, 106.4 + 0.31 * (5.2 - p.x) - p.y);
	float east = PLAC_RECT(p, 81.5, -53.6, 86.5, 63.3);
	float forecourt = PLAC_RECT(p, -86.5, -14.4, -79.0, 23.1);
	float northeast = PLAC_RECT(p, 69.6, -58.0, 84.0, -53.6);
	float southeast = PLAC_RECT(p, 69.1, 63.3, 84.5, 73.2);
	return max(max(north, corner), max(south, max(forecourt, max(east, max(northeast, southeast)))));
}

// Fraction of the pixel covered by the grid lines. Integrating the periodic stripes
// keeps the 0.3 m bands stable when a pixel covers a large part of a slab.
float plac_joint(vec2 p, vec2 pixel, float spacing, float width) {
	float duty = width / spacing;
	vec2 a = (p + 0.5 * (width - pixel)) / spacing;
	vec2 b = (p + 0.5 * (width + pixel)) / spacing;
	vec2 area = (floor(b) - floor(a)) * duty + min(fract(b), duty) - min(fract(a), duty);
	vec2 line = clamp(area * spacing / pixel, vec2(0.0), vec2(1.0));
	return 1.0 - (1.0 - line.x) * (1.0 - line.y);
}

// Grass: soft lighter and darker patches with less yellow and a slight hue drift.
vec4 grass_at(vec2 wp, vec3 base) {
	float g = value_noise(wp * 0.35) * 0.6 + value_noise(wp * 1.7) * 0.4;
	base *= mix(vec3(0.88, 0.94, 0.84), vec3(1.08, 1.05, 0.9), g);
	base *= GRASS_TINT;
	base = mix(vec3(dot(base, LUMA)), base, GRASS_CHROMA);
	return vec4(base, 0.97 + 0.06 * hash12(floor(wp * 4.0)));
}

// Light and colour behind the car (2 January 2027): stone and grass under a street-level lens, by day and night.
// By day the pale plazas and walks stood near-white beside the shade: stone over TONE_KNEE (linear luma) keeps
// TONE_KEEP of what it has above it and half of its tint. At night the blue sky light turned stone lavender and the
// lamps lit the lawns a bright flat green: both give up part of their colour there. Warm lamps light
// the stone's own colour, or their pools would turn mustard. Under snow the stone keeps its blue. From above, and with `street_tone` 0,
// nothing changes.
const float TONE_KNEE = 0.26;
const float TONE_KEEP = 0.45;
const vec3 NIGHT_STONE = vec3(0.98, 0.93, 0.76);
const vec3 NIGHT_GRASS = vec3(0.62, 0.5, 0.5);

// The map builder's road colour, in sRGB.
const vec3 ASPHALT_LOT = vec3(79.0, 83.0, 90.0) / 255.0;
// How much darker the wheel tracks and the gutter are than the asphalt round them.
const float TRACK_DARK = 0.13;
const float GUTTER_DARK = 0.2;
// The same grain and repairs on the streets and on the mapped asphalt lots.
float asphalt_shade(vec2 wp, float n1) {
	float grain = hash12(floor(wp * 6.0));
	float patch = smoothstep(0.63, 0.7, value_noise(wp * 0.11 + 3.7));
	return 0.95 + 0.07 * grain - 0.06 * patch + 0.04 * n1;
}

void fragment() {
	vec3 base = srgb_to_linear(COLOR.rgb);
	vec2 wp = world_pos.xz;
	float n1 = value_noise(wp * 0.9);
	float n2 = value_noise(wp * 3.1);
	float shade = 0.95 + 0.1 * (n1 * 0.6 + n2 * 0.4);
	float ripple = 0.0;
	int id = int(round(layer));
	// The empty ground's 0.5 m slabs (id < 0 below): their derivatives taken here, in uniform
	// control flow (some Mali and Adreno drivers leave fwidth undefined inside a branch).
	vec2 pave_q = wp / 0.5;
	float pave_aa = max(max(fwidth(pave_q.x), fwidth(pave_q.y)), 0.002);
	vec2 lot_aa = max(fwidth(street), vec2(0.002));
	// The road's wear (map_builder.gd L_TRACK, L_GUTTER): the road's own asphalt, darker along a
	// lane's two wheel tracks (1.5 m apart) and by the kerb. street.y: metres off the strip's middle.
	// Fades out where a pixel is wider than a track (the helicopter, the far streets): no shimmer.
	float wear = 0.0;
	float setts = 0.0;  // 1 where a road is laid in stone
	float wear_near = 1.0 - smoothstep(0.35, 0.9, lot_aa.y);
	if (id == 24) {
		wear = wear_near * TRACK_DARK * (1.0 - smoothstep(0.08, 0.38, abs(abs(street.y) - 0.75)));
		id = 6;
	} else if (id == 25) {
		wear = wear_near * GUTTER_DARK * (1.0 - smoothstep(0.05, 0.48, abs(street.y)));
		id = 6;
	}
	// The track's sleepers (every 0.65 m) and ballast grains (7 a metre): filtered by the pixel's
	// footprint (railway step 3, 2026-12-06: unfiltered they shimmered into moire at the game's
	// zoom, F's "texture like artifacts"). Derivatives here, in uniform control flow.
	float sleeper_u = street.x / 0.65;
	float sleeper_w = max(fwidth(sleeper_u), 0.001);
	float grain_aa = clamp(max(fwidth(wp.x), fwidth(wp.y)) * 7.0 - 0.35, 0.0, 1.0);
	float rail_px = max(fwidth(street.y), 0.001);  // the ballast's street.y: metres off the track's centre
	vec3 wz = wz_frame(wp);  // Trasa W-Z's cobbled slip roads (a box test elsewhere)
	vec4 surf = city_surface_at(wp);  // loop 3d-2b: per sector (city_maps.gdshaderinc)
	// A bridge deck over this point, and whether this fragment lies under it.
	float deck_y = surf.a > 0.0 ? surf.a * 255.0 / 4.0 - 32.0 : -1e4;
	bool under_deck = world_pos.y < deck_y - 1.5;
#ifndef STREET_LENS
	// The deck ghost (F, 2026-11-07): a deck's road, walks and markings between the car under it
	// and the camera go in the ghost, as a building's walls do; the ground under
	// the deck (under_deck) and everything near the car's own height stay whole.
	if (all(bvec3(surf.a > 0.0, !under_deck, world_pos.y > ghost_car_y + DECK_GHOST_OVER))) {
		float cut = ghost_fade(VERTEX.xy, wp);
		ivec2 bp = ivec2(FRAGCOORD.xy) % 4;
		if ((BAYER[bp.y * 4 + bp.x] + 0.5) / 16.0 < cut * (1.0 - DECK_GHOST_KEEP)) {
			discard;
		}
	}
	// The tunnel cutaway (F, 2026-11-08; tunnel_cut.gdshaderinc): the ground over the tunnel round the
	// car opens down to the tunnel's walls and road.
	if (all(bvec2(tunnel_test(world_pos).x < 0.0, world_pos.y > tunnel_cut.w + TUNNEL_CUT_OVER))) {
		discard;
	}
#endif
	vec3 emit = vec3(0.0);
	float puddle = 0.0;
	float sheen = 0.0;
	vec4 aom = city_ao_at(wp);
	float asp = 0.0;
	if (any(bvec2(id == 4, id == 2))) {
		// Paving slabs: small along footpaths, large granite on plazas.
		float size = id == 4 ? 1.2 : 2.4;
		vec2 cell = floor(street / size);
		shade = 0.96 + 0.07 * hash12(cell) - 0.08 * joints(street, size, 0.09);
		if (id == 4) {
			// R3: a footway is Warsaw's grey concrete pavers in running bond (0.6 x 0.3 m).
			vec2 q = street / vec2(0.6, 0.3);
			q.x += 0.5 * mod(floor(q.y), 2.0);
			vec2 f = abs(fract(q) - 0.5);
			float joint = step(0.44, f.x) + step(0.4, f.y);
			shade = 0.95 + 0.07 * hash12(floor(q)) - 0.07 * min(joint, 1.0);
		}
		// Behind the car the pale walks lay on the grey pavement as stripes (F, 2026-12-31: "what sticks out"): a
		// Warsaw pavement is one grey from kerb to wall. From above they stay pale, to tell streets from yards.
		base = mix(base, srgb_to_linear(PAVEMENT), id == 4 ? 0.75 * step(0.8, COLOR.b) * (1.0 - PROJECTION_MATRIX[3].w) : 0.0);
		float pzd = id == 4 ? pz_dist(wp) : 1e4;
		if (pzd < 11.0) {
			// Próżna's walk: pale grey granite slabs 0.6 x 0.4 m, the kerb stone darker and wider.
			vec2 q = street / vec2(0.6, 0.4);
			q.x += 0.5 * mod(floor(q.y), 2.0);
			vec2 f = abs(fract(q) - 0.5);
			float joint = step(0.46, f.x) + step(0.45, f.y);
			base = srgb_to_linear(mix(vec3(0.74, 0.72, 0.69), vec3(0.66, 0.65, 0.63), step(0.8, hash12(floor(q)))));
			shade = 0.97 + 0.05 * hash12(floor(q) + 3.1) - 0.08 * min(joint, 1.0);
			if (pzd < PZ_HALF + 0.75) {
				base = srgb_to_linear(vec3(0.58, 0.57, 0.55));
			}
		}
		vec4 stones = centralny(wp, id == 4);
		if (stones.a > 0.0) {
			base = srgb_to_linear(stones.rgb);
			shade = 1.0;
		} else {
			float grey = start_frame(wp).z;
			if (grey > 0.0) {
				base = mix(base, srgb_to_linear(id == 2 ? START_PLAZA : START_PAVING), grey);
			}
		}
	} else if (any(bvec2(id == 6, all(bvec2(id == 7, wz.z > 0.0))))) {
		// (A lane or edge line painted on the W-Z's slip roads takes the setts too: the real
		// cobbles carry no paint.)
		// Asphalt: fine grain, a little lighter wear, darker repair patches.
		shade = asphalt_shade(wp, n1) * (1.0 - wear);
		bool karowa = wz.z <= 0.0;
		if (karowa) {
			wz = kr_frame(wp);  // Karowa's serpentine: the same setts (its paint stays: id 6 only)
		}
		if (wz.z > 0.0) {
			// Trasa W-Z's slip roads: 0.16 x 0.14 m setts in arcs WZ_ARC wide (each arc's rows bow
			// towards the road's start), bluish and warm greys with a few pink stones, sand joints;
			// by the kerb the gutter, 0.3 x 0.22 m stones in two straight rows, darker.
			float gut = step(wz.z, WZ_GUTTER);
			float arc = fract(wz.y / WZ_ARC) - 0.5;
			vec2 q = mix(vec2(wz.y / 0.16, (wz.x + WZ_ARC * 0.7 * arc * arc) / 0.14), vec2(wz.x / 0.3, wz.z / 0.22), gut);
			q.x += 0.5 * mod(floor(q.y), 2.0);
			vec2 f = abs(fract(q) - 0.5);
			// F (2026-11-21): one stone is a pixel or less from the game's camera, and the hard
			// joints and per-stone greys turned to noise (and crawl as the camera moves). Where a
			// stone is under ~2 pixels they fade to a calm mottle of three-stone patches; the arcs
			// (1.8 m) stay, drawn wider with a soft edge, so the fish scale reads from the camera.
			float fine = 1.0 - smoothstep(0.45, 0.9, max(fwidth(q.x), fwidth(q.y)));
			float aw = max(fwidth(arc), 0.002) * 1.5;
			float arc_line = smoothstep(0.44 - aw, 0.44 + aw, abs(arc)) * (1.0 - gut) * 0.8;
			float joint = mix(0.28, min(step(0.4, f.x) + step(0.38, f.y), 1.0), fine);
			joint = max(joint, arc_line);
			float pick = mix(0.25 + 0.5 * hash12(floor(q / 3.0) + floor(wz.y / WZ_ARC) * 17.0), hash12(floor(q) + floor(wz.y / WZ_ARC) * 17.0), fine);
			vec3 stone = mix(vec3(0.5, 0.52, 0.55), vec3(0.6, 0.58, 0.56), smoothstep(0.2, 0.8, pick));
			stone = mix(stone, vec3(0.63, 0.55, 0.52), step(0.92, pick));
			stone = mix(stone, vec3(0.44, 0.45, 0.47), gut);
			base = srgb_to_linear(mix(stone, vec3(0.42, 0.4, 0.37), joint * 0.7));
			setts = 1.0;
			shade = 0.9 + mix(0.09, 0.18 * hash12(floor(q) + 5.7), fine) - 0.1 * joint;
			if (karowa) {
				// Worn wheel tracks (each lane's two, 1.5 m apart) and the rally's rubber.
				float half_lane = (wz.z + abs(wz.y)) * 0.5;
				float track = abs(abs(abs(wz.y) - half_lane) - 0.75);
				shade *= (1.0 - 0.1 * (1.0 - smoothstep(0.1, 0.45, track))) * (1.0 - 0.6 * kr_skid(wp));
			}
		} else if (any(bvec2(kp_setts_at(wp) > 0.5, pz_dist(wp) < PZ_HALF + 0.35))) {
			// Granite setts, 0.12 x 0.1 m in rows broken like bricks; each stone its own grey
			// or warm pink; dark joints. Krakowskie's roadway is the plain blue-grey one
			// (street photos of 2021 and 2026), Próżna's (west of KP_BOX) the warm one.
			vec2 q = wp / vec2(0.12, 0.1);
			q.x += 0.5 * mod(floor(q.y), 2.0);
			vec2 f = abs(fract(q) - 0.5);
			float joint = step(0.42, f.x) + step(0.4, f.y);
			float pick = hash12(floor(q));
			vec3 stone = mix(vec3(0.6, 0.59, 0.57), vec3(0.7, 0.62, 0.58), step(0.7, pick));
			stone = mix(stone, vec3(0.6 + 0.07 * step(0.7, pick)), step(KP_BOX.x, wp.x));
			base = srgb_to_linear(stone);
			setts = 1.0;
			shade = 0.9 + 0.2 * hash12(floor(q) + 7.3) - 0.22 * min(joint, 1.0);
		}
	} else if (id == 1) {
		vec4 grass = grass_at(wp, base);
		// Lime-green slabs between grey stones and autumn trees read as paint from the car: a deeper, duller green there.
		base = grass.rgb * mix(GRASS_STREET, vec3(1.0), PROJECTION_MATRIX[3].w);
		shade = grass.a;
	} else if (id == 5) {
		// Cycle lanes and crossings: Warsaw brick red (the look loop; the mapped coral read
		// louder than the player's red car).
		base = srgb_to_linear(BRICK);
		shade = 0.94 + 0.08 * hash12(floor(wp * 5.0));
	} else if (id == 7) {
		shade = 0.88 + 0.12 * value_noise(wp * 1.3); // worn paint
	} else if (any(bvec2(id == 9, id == 15))) {
		// Ballast gravel; along a track, concrete sleepers across it every 0.65 m.
		// Grains fade to their mean once a pixel holds several (no sparkle).
		shade = mix(0.86 + 0.24 * hash12(floor(wp * 7.0)), 0.98, grain_aa);
		if (id == 9) {
			// A concrete sleeper (0.44 of each 0.65 m bay), each a little different: its share of the
			// pixel's footprint (a box filter of the bay pulse), so far away it reads as an even mix.
			float lo = sleeper_u - 0.5 * sleeper_w;
			float hi = sleeper_u + 0.5 * sleeper_w;
			float cover_hi = floor(hi) * 0.44 + clamp(fract(hi) - 0.18, 0.0, 0.44);
			float cover_lo = floor(lo) * 0.44 + clamp(fract(lo) - 0.18, 0.0, 0.44);
			float cover = clamp((cover_hi - cover_lo) / sleeper_w, 0.0, 1.0);
			float own = mix(0.9 + 0.14 * hash12(vec2(floor(sleeper_u), 3.0)), 0.97, clamp(sleeper_w - 0.5, 0.0, 1.0));
			base = mix(base, srgb_to_linear(vec3(0.66, 0.64, 0.6)), cover);
			shade = mix(shade, own, cover);
			// The two rails, 0.72 m either side of the centre: never thinner than a pixel, so
			// they read as two unbroken lines at the game's zoom (the 0.2 m rail strips on top
			// of them broke into dashes there).
			float half_w = max(0.1, 0.5 * rail_px);
			float off = abs(abs(street.y) - 0.72);
			float rail = (1.0 - smoothstep(half_w - 0.5 * rail_px, half_w + 0.5 * rail_px, off)) * min(1.0, 0.2 / (2.0 * half_w) + 0.35);
			base = mix(base, srgb_to_linear(vec3(0.23, 0.22, 0.21)), rail);
			shade = mix(shade, 1.0, rail);
		}
	} else if (id == 10) {
		// Steps: a darker edge line on every tread.
		shade = fract(street.x / 0.34) < 0.22 ? 0.8 : 1.0;
	} else if (id == 11) {
		// Flowerbeds: leaves with dots of flowers.
		vec2 cell = floor(wp * 2.5);
		float pick = hash12(cell);
		if (pick > 0.62) {
			vec3 bloom[4] = vec3[4](vec3(0.85, 0.25, 0.3), vec3(0.95, 0.75, 0.2), vec3(0.65, 0.4, 0.8), vec3(0.95, 0.95, 0.9));
			base = srgb_to_linear(bloom[int(pick * 40.0) % 4]);
		}
		shade = 0.9 + 0.15 * hash12(cell + 3.1);
	} else if (id == 12) {
		shade = 0.85 + 0.2 * value_noise(wp * 0.8) + 0.06 * hash12(floor(wp * 5.0)); // dirt
	} else if (id == 13) {
		// Playground rubber in muted tiles.
		vec2 tile = floor(street / 2.0);
		vec3 rubber[3] = vec3[3](vec3(0.78, 0.45, 0.35), vec3(0.45, 0.6, 0.75), vec3(0.55, 0.7, 0.45));
		base = srgb_to_linear(rubber[int(hash12(tile) * 30.0) % 3]);
	} else if (any(bvec2(id == 22, id == 23))) {
		if (id == 23) {
			// Paint is centred on each baked segment. Rims also cover the divider
			// tips at their intersections without doubling the centre stripe.
			float divider = abs(fract(street.x / 2.5 + 0.5) - 0.5) * 2.5;
			vec2 d = vec2(divider, abs(street.y));
			vec2 stripe = clamp((0.065 - d) / lot_aa + 0.5, 0.0, 1.0);
			float fine = 1.0 - smoothstep(0.45, 1.25, max(lot_aa.x, lot_aa.y));
			base = srgb_to_linear(mix(ASPHALT_LOT, vec3(0.91), max(stripe.x * COLOR.a, stripe.y) * fine));
		}
		shade = asphalt_shade(wp, n1);
	} else if (id <= 0) {
		if (id < 0) {
			// Empty ground (layer -1): grey concrete pavement everywhere (PAVEMENT above). The joint
			// is a soft edge one pixel wide (no crawl) and fades out with the slab under ~2 pixels.
			vec2 e = abs(fract(pave_q) - 0.5);
			float fine = 1.0 - smoothstep(0.35, 0.8, pave_aa);
			float joint = smoothstep(0.43 - pave_aa, 0.43 + pave_aa, max(e.x, e.y));
			float worn = smoothstep(0.55, 0.85, value_noise(wp * 0.07 + 5.1));
			base = srgb_to_linear(mix(PAVEMENT, PAVEMENT_WORN, worn));
			shade = 0.95 + 0.06 * mix(0.5, hash12(floor(pave_q)), fine) + 0.05 * (n1 - 0.5) - 0.07 * joint * fine;
			asp = smoothstep(0.35, 0.65, aom.a + 0.15 * (n1 - 0.5));
			base = mix(base, srgb_to_linear(ASPHALT_LOT), asp);
			// The prior slab shade, including its joints, fades out where asphalt takes over.
			shade = mix(shade, asphalt_shade(wp, n1), asp);
			// No procedural lawn from grounds.bin's green channel (F, 2026-12-03: its noise edge read
			// ragged and too bright). Lawns are traced, kerbed beds (game/data/ground_poc.json).
		}
		// Bare ground: in the start box it is pavement, grey concrete slabs (0.5 m, laid along
		// Marszałkowska) like the footways.
		vec3 f = start_frame(wp);
		if (f.z > 0.0) {
			vec2 q = f.xy / 0.5;
			vec2 e = abs(fract(q) - 0.5);
			float joint = step(0.43, max(e.x, e.y));
			base = mix(base, srgb_to_linear(START_PAVING), f.z);
			shade = mix(shade, 0.95 + 0.06 * hash12(floor(q)) - 0.07 * joint, f.z);
			asp *= 1.0 - f.z;
		}
	} else if (id == 20) {
		// First-scene item 5: a tactile pad at a crossing: rows of studs 0.1 m apart.
		vec2 q = fract(wp / 0.1) - 0.5;
		shade = 0.9 + 0.12 * step(length(q), 0.28);
	} else if (id == 14) {
		shade = 0.95 + 0.06 * hash12(floor(wp * 4.0)); // traffic island concrete
	} else if (id == 21) {
		// Smooth roads loop 7: a tram track on its own bed: gravel, and a darker timber-brown
		// sleeper (0.24 m wide) across it every 0.6 m, each a little different.
		shade = 0.9 + 0.18 * hash12(floor(wp * 7.0));
		float sl = fract(street.x / 0.6);
		if (all(bvec2(sl > 0.3, sl < 0.7))) {
			base = srgb_to_linear(vec3(0.43, 0.4, 0.37));
			shade = 0.92 + 0.12 * hash12(vec2(floor(street.x / 0.6), 5.0));
		}
	} else if (id == 19) {
		// Loop 3b-2: the tram bed: concrete track slabs, a joint across it every 3 m.
		vec2 slab = floor(street / vec2(3.0, 2.0));
		shade = 0.95 + 0.06 * hash12(slab) - 0.1 * step(fract(street.x / 3.0), 0.05);
	} else if (any(bvec2(id == 16, id == 17))) {
		// Loop 3b-2: sand (beaches, sandbars) and the wet bands of a natural bank or a
		// sandbar's rim (their colour, sand or earth, from the vertex): a fine grain, soft
		// drifts on the dry sand; darker after dark (the beach read as a pale lavender plane).
		shade = 0.95 + 0.06 * hash12(floor(wp * 4.5));
		if (id == 16) {
			shade += 0.06 * (value_noise(wp * 0.45) - 0.5);
		}
		base *= mix(0.6, 1.0, daylight);
	} else if (id == 18) {
		// Loop 3b-2: the foam line on a natural waterline: a 1-px line that breathes a little,
		// dim after dark (night water stays calm and dark).
		shade = 0.9 + 0.1 * value_noise(wp * 0.8 + vec2(TIME * 0.15, 0.0));
		base *= mix(0.32, 1.0, daylight);
	} else if (id == 3) {
		// Water. The river (B = 1 in the surface map) flows along its baked direction;
		// ponds and fountains are still.
		float d = surf.r * 64.0;
		bool flowing = surf.b > 0.9;
		float ang = (surf.g * 255.0 - 128.0) / 127.0 * PI;
		vec2 flow = flowing ? vec2(sin(ang), -cos(ang)) * 0.75 : vec2(0.0);
		// A flow map: the pattern slides downstream in two phases that take turns
		// (offsets stay under 10 m, so the current can turn with the banks without
		// tearing the pattern), stretched along the river's general line (NNW).
		float ph0 = fract(TIME * 0.075);
		float ph1 = fract(TIME * 0.075 + 0.5);
		float k0 = 1.0 - abs(2.0 * ph0 - 1.0);
		const vec2 AX = vec2(-0.34, -0.94);
		const vec2 AY = vec2(0.94, -0.34);
		vec2 p0 = wp - flow * ph0 * 13.3;
		vec2 p1 = wp - flow * ph1 * 13.3 + vec2(3.7, 1.9);
		vec2 s0 = vec2(dot(p0, AX) * 0.2, dot(p0, AY) * 0.85);
		vec2 s1 = vec2(dot(p1, AX) * 0.2, dot(p1, AY) * 0.85);
		float r1 = mix(value_noise(s1), value_noise(s0), k0);
		float r2 = mix(value_noise(s1 * vec2(3.6, 1.7) + vec2(0.0, TIME * 0.07)), value_noise(s0 * vec2(3.6, 1.7) + vec2(0.0, TIME * 0.07)), k0);
		ripple = r1 * 0.55 + r2 * 0.45;
		// Depth from the shore inwards: light and a little green at the edge, deep blue
		// mid-river. Loop 1: a slow lowland river, not the open sea: a touch deeper and
		// greyer, the flow a low-contrast drift (calmer still after dark), few glints.
		float deep = smoothstep(1.5, flowing ? 42.0 : 14.0, d);
		// The look loop: by day the depth shading starts from a grey-green-blue (the mapped
		// azure read as an open sea); at night from the old colour, so night is unchanged.
		base = mix(base, srgb_to_linear(DAY_WATER), daylight);
		base = mix(base * vec3(1.02, 1.1, 0.98) + vec3(0.0, 0.02, 0.012), base * vec3(0.38, 0.56, 0.86), deep);
		base = mix(vec3(dot(base, vec3(0.3, 0.59, 0.11))), base, mix(0.75, 0.9, daylight));
		float calm = mix(0.5, 1.0, daylight);
		base *= 1.0 + (smoothstep(0.3, 0.75, ripple) - 0.5) * 0.16 * calm;
		vec3 glint = mix(srgb_to_linear(sky_colour) * 0.7, srgb_to_linear(vec3(0.74, 0.86, 0.93)), daylight);
		// The pale crests: a third as strong by day (they read as white streaks), as before at night.
		base = mix(base, glint, smoothstep(0.68, 0.86, ripple) * 0.24 * calm * mix(1.0, 0.33, daylight));
		// Shore foam: a broken band that laps in and out (thin round ponds and fountains).
		float lap = 0.5 + 0.5 * sin(TIME * 1.2 + value_noise(wp * 0.25) * 6.0);
		float band = flowing ? 1.4 + 1.0 * lap : 0.5 + 0.3 * lap;
		float foam = (1.0 - smoothstep(0.3, band, d)) * step(0.42, value_noise(wp * 1.7 + vec2(TIME * 0.25, 0.0)));
		base = mix(base, vec3(0.8, 0.86, 0.88), foam * (surf.b > 0.5 ? 0.6 : 0.0));
		// Sun sparkles: a rare pixel on the highest crests flickers (day only). The look loop:
		// a quarter as many (1 cell in 1,600 was 1 in 400), each a 0.3 m cell, 1-2 px.
		float spark = step(0.999375, hash12(floor(wp * 3.4) + floor(TIME * 3.0) * 17.0)) * smoothstep(0.66, 0.82, ripple);
		base += vec3(1.0, 0.96, 0.85) * spark * daylight * (1.0 - 0.8 * rain) * 0.7;
		if (under_deck) {
			base *= 0.6; // in the bridge's shade
		}
		// After dark the river goes deep and inky.
		base *= mix(vec3(0.22, 0.2, 0.3), vec3(1.0), daylight);
		// Loop 3i (BACKLOG "night water too plain at the widest zoom"): after dark a faint
		// sheen of the night sky comes back as light, strongest on the slow crests, and the
		// city's glow warms the water near the banks. Low contrast, so the lamps' reflections
		// still carry the river; only below dusk's daylight (0.45), so dusk keeps its own colour.
		float night = smoothstep(0.35, 0.0, daylight) * (under_deck ? 0.3 : 1.0) * (1.0 - 0.6 * rain);
		// Broad slow patches (40-80 m) so the sheen still reads at the widest zoom, where the
		// ripple is finer than a pixel.
		float crest = smoothstep(0.5, 0.85, ripple);
		float broad = smoothstep(0.3, 0.8, value_noise(vec2(dot(wp, AX) * 0.012, dot(wp, AY) * 0.03) + vec2(TIME * 0.004, 0.0)));
		emit += srgb_to_linear(sky_colour) * night * (0.05 + 0.16 * broad + 0.1 * crest) * mix(1.0, 0.75, deep);
		emit += srgb_to_linear(vec3(0.55, 0.32, 0.42)) * night * 0.1 * (1.0 - smoothstep(2.0, 40.0, d));
		// Moon + river follows the eye. Only the river itself emits it, clear of decks.
		if (all(bvec4(flowing, surf.a == 0.0, moon_path > 0.0, all(bvec2(lights_on > 0.5, rain < 0.99))))) {
			float dx = (SCREEN_UV.x - 0.66) / 0.08;
			float moon_band = exp(-dx * dx * 1.4);
			vec2 cell = floor(FRAGCOORD.xy * vec2(1.0 / 3.0, 1.0));
			float phase = floor(TIME * 2.5 + hash12(cell + 5.0) * 9.0);
			float flash = step(1.0 - 0.6 * moon_band, hash12(cell + phase));
			vec3 silver = vec3(0.62, 0.7, 0.92);
			emit += silver * (flash * 0.6 + moon_band * 0.1) * moon_path * (1.0 - rain);
		}
	}
	// The square's finish can dress grass or bare terrain. The road, kerbs and markings
	// keep their own layers, including where the east walk meets them.
	if (all(bvec3(id <= 4, id != 3, all(bvec4(wp.x >= PLAC_BOX.x, wp.x <= PLAC_BOX.y,
			wp.y >= PLAC_BOX.z, wp.y <= PLAC_BOX.w))))) {
		vec2 r = wp - PLAC_ORIGIN;
		vec2 p = vec2(dot(r, PLAC_U), dot(r, PLAC_V));
		vec2 pixel = max(fwidth(p), vec2(0.002));
		float edge = plac_at(p);
		if (edge >= 0.0) {
			id = 2;
			vec2 grid = p - vec2(-10.0, -53.6);
			float view_m = 2.0 / max(abs(PROJECTION_MATRIX[1][1]), 1e-4);
			float slab = step(0.5, hash12(floor(grid / 1.5)));
			float pixel_m = max(pixel.x, pixel.y);
			float mosaic = (1.0 - smoothstep(65.0, 110.0, view_m)) * (1.0 - smoothstep(0.65, 1.5, pixel_m));
			// The 6 m bands carry the square's look from the reel camera too (the top view's grid),
			// so they hold to 260 m of view; the pixel-integrated joint keeps them from crawling.
			float band = mix(0.0975, plac_joint(grid, pixel, 6.0, 0.3), 1.0 - smoothstep(260.0, 400.0, view_m));
			float border = 1.0 - smoothstep(0.5 - 0.5 * pixel_m, 0.5 + 0.5 * pixel_m, edge);
			// Light and mid slabs differ by a third of the swatch step: the mosaic reads as granite,
			// not as a printed code, at the driving zoom.
			vec3 col = mix(PLAC_LIGHT, PLAC_DARK, 0.5 + (slab - 0.5) * 0.35 * mosaic);
			base = srgb_to_linear(mix(mix(col, PLAC_BAND, band), PLAC_BORDER, border));
			shade = 1.0 + 0.045 * (n2 - 0.5) * mosaic;
		} else if (plac_walk_at(p) >= 0.0) {
			id = 2;
			float joint = plac_joint(p, pixel, 3.0, 0.12);
			base = srgb_to_linear(mix(PLAC_WALK, PLAC_WALK_JOINT, joint));
			shade = 1.0;
		} else if (any(bvec2(id <= 0, id == 4))) {
			// Trim path ends that cross the two lawn extensions. Keep the garden paths.
			bool park = all(bvec4(all(bvec2(id <= 0, edge >= -1.1)), p.x >= -79.0, p.x <= -10.0,
					any(bvec2(p.y < -14.4, p.y > 23.1))));
			bool lawn = any(bvec2(PLAC_RECT(p, 5.2, 63.3, 69.1, 73.2) >= 0.0,
					PLAC_RECT(p, 5.6, -56.0, 69.6, -53.6) >= 0.0));
			if (any(bvec2(park, lawn))) {
				id = 1;
				vec3 grass_base = (park ? vec3(127.0, 176.0, 79.0) : vec3(143.0, 189.0, 88.0)) / 255.0;
				vec4 grass = grass_at(wp, srgb_to_linear(grass_base));
				base = grass.rgb;
				shade = grass.a;
			}
		}
	}
	// The street's tone: every stone surface (2 plaza, 4 walk, 10 steps, 14 island, bare ground that is no car park, a
	// road's setts) and grass. Tram slabs, brick lanes and asphalt keep their colour. The yellow tactile pads (20) keep their colour.
	float tone = street_tone * (1.0 - PROJECTION_MATRIX[3].w);
	float luma = dot(base, LUMA);
	float stone = tone * max(float(any(bvec2(any(bvec4(id == 2, id == 4, id == 10, id == 14)), id <= 0))) * (1.0 - asp),
			setts);
	float over = max(luma - TONE_KNEE, 0.0) * stone;
	base = mix(base, vec3(luma), 0.5 * smoothstep(0.0, 0.2, over)) * (1.0 - over * (1.0 - TONE_KEEP) / max(luma, 1e-3));
	base *= mix(vec3(1.0), NIGHT_GRASS, float(id == 1) * tone * (1.0 - daylight));
	// The surface's colour before the rain darkens it: what the lamp pools light (below).
	vec3 lit_base = base;
	vec3 night_stone = mix(vec3(1.0), NIGHT_STONE, stone * (1.0 - daylight) * step(snow_cover, 0.001));
	base *= night_stone;
	// Rain: wet asphalt and paving darken, puddles lie darker still and mirror the sky.
	// The painted car parks (22, 23) and the asphalt lots on bare ground (asp) wet like a road.
	bool asphalt = any(bvec3(id == 6, id == 22, id == 23));
	if (all(bvec2(wetness > 0.001, any(bvec2(any(bvec4(asphalt, id == 2, id == 4, id == 5)), any(bvec4(id == 7, id == 14, id == 19, id < 0))))))) {
		float road_share = max(float(asphalt), asp);
		base *= mix(1.0, mix(id == 7 ? 0.82 : 0.74, 0.62, road_share), wetness);
		// Loop 3i: the markings (7) lie in the same puddles as the asphalt under them, so a
		// painted line goes dark and mirrors the sky where it crosses one, not over it.
		// No puddles on a bridge deck (A > 0): they mirrored the lit stays (F's night reel).
		// ADR-0036: water stands where the bake says (gutters, dips), not in noise blobs; the same
		// surface sample as post.gdshader's mirror, so the two agree.
		puddle = city_standing_water(surf, wetness) * float(any(bvec2(any(bvec4(asphalt, id == 2, id == 4, id == 7)), id < 0)));
		// Wet asphalt reads near-black between the lights (ADR-0036), paving a little less.
		base *= mix(1.0, mix(0.85, 0.72, road_share), wetness);
		base *= 1.0 - 0.55 * puddle;
		sheen = wetness * mix(0.09, 0.14, road_share) + puddle * 0.32;
		// Standing water carries the low clouds' city glow at night and the grey sky by day: a
		// dark mirror's tone, never a pale stain.
		emit += mix(vec3(0.03, 0.038, 0.07), vec3(0.03, 0.034, 0.04), daylight) * puddle;
		if (all(bvec2(puddle > 0.0, rain > 0.0))) {
			// Rings grow and fade in 0.9 m cells. Drizzle only activates a share of them.
			vec2 cell = floor(wp / 0.9);
			vec2 drop = vec2(hash12(cell), hash12(cell + 7.1));
			vec2 c = (cell + 0.2 + 0.6 * drop) * 0.9;
			float ph = fract(TIME * 1.3 + hash12(cell + 3.3));
			float ring = 1.0 - smoothstep(0.0, 0.06, abs(length(wp - c) - ph * 0.42));
			float active_cell = step(fract(drop.x + drop.y), rain);
			sheen += ring * active_cell * (1.0 - ph) * puddle * rain * 0.6;
		}
	}
	// Winter snow cover: lawns and bare ground white, paving trodden, roads
	// ploughed to slush with white banks in the gutters, water none.
	if (snow_cover > 0.001) {
		float s_soft = min(1.0, float(any(bvec4(id == 1, id == 11, id == 12, id == 13))) + float(any(bvec4(id == 15, id == 16, id <= 0, id == 9))));
		float s_walk = float(any(bvec4(id == 2, id == 4, id == 10, id == 20))) + float(id == 5);
		// Car parks (22, 23) are slush like the roads under a soft, uneven dusting (s_on below): driven
		// over but never ploughed. Hard-edged patches read as a camouflage pattern on so wide a surface.
		float s_lot = float(any(bvec2(id == 22, id == 23)));
		float s_road = float(any(bvec4(id == 6, id == 7, id == 19, id == 21))) + s_lot;
		// The road's edge that the surface map calls ground (a texel is wider than a kerb) is bank too:
		// left bare it showed as a row of grey wedges along the kerb.
		float s_bank = smoothstep(0.1, 0.5, surf.g) * step(surf.r, 0.0) * step(0.2, surf.b) * step(surf.b, 0.6);
		s_bank = max(s_bank, step(surf.r, 0.0) * step(surf.a, 0.0) * (1.0 - step(0.2, surf.b) * step(surf.b, 0.6)));
		float keep = s_soft * 1.5 + s_walk * 1.05 + s_road * s_bank + float(id == 14) * 0.95 + float(id == 8) * 0.55;
		float s_patch = value_noise(wp * 0.45 + 1.3);
		if (simple_snow < 0.5) {
			s_patch = s_patch * 0.6 + value_noise(wp * 1.9 + 3.3) * 0.4;
		}
		float hold = snow_cover * keep;
		float s_on = smoothstep(1.0 - hold * 1.35, 1.0 - hold * 1.35 + 0.07, s_patch);
		s_on = max(s_on, s_lot * snow_cover * (0.38 + 0.3 * smoothstep(0.2, 0.85, s_patch)));
		vec3 s_white = vec3(0.80, 0.84, 0.90) * mix(0.9, 1.0, n2);
		// bare ground under snow is grey slush, not its dry colour (art review: tan read as sand)
		vec3 s_slush = mix(vec3(0.62, 0.65, 0.69), vec3(0.29, 0.31, 0.33), s_road);
		base = mix(base, s_slush * mix(0.92, 1.0, n2), snow_cover * min(1.0, s_walk + s_road) * 0.75);
		// Lawns the snow leaves bare are dead winter grass, dull grey-brown, never the summer green
		// (F 2026-12-17: green patches through the snow). Brought in by the first snow, not its amount.
		float s_lum = dot(base, vec3(0.3, 0.59, 0.11));
		vec3 s_dead = mix(vec3(s_lum) * vec3(1.05, 0.98, 0.84), srgb_to_linear(vec3(0.40, 0.37, 0.31)), 0.5);
		base = mix(base, s_dead, s_soft * smoothstep(0.0, 0.3, snow_cover) * 0.9);
		base = mix(base, s_white, s_on);
	}
#ifdef STREET_LENS
	float ghost = 0.0;
#else
	float ghost = ghost_fade(VERTEX.xy, wp);
#endif
	float ao = mix(1.0, mix(aom.r, 1.0, ghost) * aom.g, ao_strength);
	ALBEDO = base * shade * ao * (1.0 - clouds * daylight * (1.0 - rain) * cloud_shadow(wp, TIME));
	if (ghost > 0.0) {
		// Inside a ghosted footprint (deep in the buildings' shade): its sunlight back.
		float inside = smoothstep(0.5, 0.8, (1.0 - aom.r) / 0.72);
		vec3 n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
		emit += ALBEDO * ghost_sun * max(dot(n, ghost_sun_dir), 0.0) * inside * ghost;
	}
	vec3 fwd = -INV_VIEW_MATRIX[2].xyz;
	vec2 away = normalize(fwd.xz + vec2(1e-5));
	if (sheen > 0.0) {
		// The wet surface mirrors the (overcast) sky.
		emit += mix(srgb_to_linear(sky_colour) * 0.35, srgb_to_linear(vec3(0.72, 0.76, 0.8)), daylight) * sheen * (0.25 + 0.5 * daylight);
	}
	if (lights_on > 0.001) {
		// Lamp pools, softened a little by the contact shadows; under a bridge deck only the
		// lamps hung under it (its own lamps stand on top). (A little light even on dark asphalt: sodium-lit roads
		// read orange.) On the water, the lamps reflect instead: broken columns of light
		// towards the viewer, shimmering, on dark, calm water (loop 1: the pink and cyan
		// glints that washed over half the river went; the mirror carries the neon).
		// The look loop: the pools are banded pixel light, capped under the lit windows'
		// brightness, and tint grass, cycle lanes and flowerbeds instead of adding to them.
		vec3 glow;
		if (id == 3) {
			// In the rain (F's night reel, 2026-12-07) the drops break the river's surface: the lamps'
			// columns go a little dimmer (lamp_columns also breaks them up), so the dozens of deck
			// lamps on a bridge stop paving the water beside it with bright blotches.
			glow = lamp_columns(wp, away, 0.8) * 0.7 * (under_deck ? 0.3 : 1.0) * (1.0 - 0.3 * rain);
		} else {
			// Under a deck the lamp-light map holds the deck's own lamps (on top): the ground there
			// takes the lamps hung under the slab instead, from the surface map's G byte (the
			// river's flow on water; bake_water.py writes them on dry ground under a deck, 2 texels clear of
			// any water). Kruczkowskiego under the Al. Jerozolimskie viaduct was a black hole (night-drive reel).
			// A texel of water in the filter's reach (R, its shore distance, is never 0 on water)
			// brings its flow into G: none there.
			float under_lamps = surf.r > 0.0 ? 0.0 : surf.g * (255.0 / 160.0);
			// F 2026-12-10 ("the lamps' light too"): the pools are smooth on every night, dry too,
			// like the cars' headlights (#1486); the bands are gone from the ground.
			vec4 pool = under_deck ? pool_bands(vec2(under_lamps, 0.0), FRAGCOORD.xy, 1.0, wetness)
					: lamp_pool(wp, FRAGCOORD.xy, 1.0, wetness);
			// Wet asphalt shows the lamps more as streaks than as pools (look D, F 2026-12-08): the soft
			// pool dims a little and the streak below brightens. Only where a streak can stand (road and
			// paving out from under a deck, wet_streaks.gdshader's land mask) the full dimming; grass and the road
			// under a viaduct got it with nothing to replace it (lighting review 2026-12-13), so less there.
			bool streaked = all(bvec3(any(bvec4(id == 6, id == 2, id == 4, id == 7)), !under_deck, surf.a <= 0.0));
			pool.a *= 1.0 - (streaked ? 0.45 : 0.25) * wetness;
			// The lamp lights the wet surface's own colour half as dark as the wet base: a wet road
			// catches a lamp's light brighter than its dark albedo says (it was lit like near-black).
			glow = pool_glow(mix(base / night_stone, lit_base, 0.5) * mix(vec3(1.0), night_stone, smoothstep(0.5, 0.95, pool.b)) * shade * mix(1.0, ao, 0.6), pool, any(bvec3(id == 1, id == 5, id == 11)));
		}
		emit += glow * lights_on;
	}
	EMISSION = emit;
	if (debug_ao) {
		ALBEDO = vec3(ao) * 0.45; // dim, so the sunlight doesn't push it to white
	}
	ROUGHNESS = 1.0 - 0.45 * min(sheen * 3.0, 1.0);
	SPECULAR = 0.1 + 0.3 * min(sheen * 3.0, 1.0);
}
