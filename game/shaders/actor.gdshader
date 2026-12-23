shader_type spatial;
// Moving things built from coloured boxes: traffic, trams, rivals, pedestrians.
// UV.x says how a vertex is coloured (models.gd): 0 = its colour times the instance
// paint (INSTANCE_CUSTOM.rgb, MultiMesh only), 1 = its own colour, 2 = trousers from a
// small palette picked by INSTANCE_CUSTOM.a, and its own colour that glows when the
// city's lights are on: 3 = headlamp, 4 = tail lamp, 5 = a lit window (bus, tram),
// 6 = a lit sign (taxi), 7 = an amber lamp that blinks (roadworks, loop 1; all in one
// beat with their halos, glow.gdshader); 8 = the player's car (car.gd, the look loop): its own
// colour, lit from within at night by UV.y (a hero material: never darker than the road
// under it), a little brighter on the faces that look up. UV.y = +1 / -1 marks the left /
// right leg of a pedestrian, which swing as they walk (not when INSTANCE_CUSTOM.a >= 2: standing). Under the street lamps (night.gdshaderinc; main.gd
// hands this material the baked light map) they catch the light at night.
//
// Loop 2c (car models): a traffic family's mesh (models.gd family()) holds up to four shapes of
// the same parts, a hatch, a saloon, an estate and an SUV in one MultiMesh: its vertices have
// UV.x + 16, CUSTOM0..2 hold their position (xyz) and packed normal (w) in shapes 1..3, and
// INSTANCE_CUSTOM.a picks the shape (0: the mesh's own). For a BLINK lamp (7) UV.y shifts the
// beat by that share of a blink (the police light bar's two lamps take turns; 0 for roadworks).
//
// Loop 3g-1 (police, docs/design/police.md section 9): SIREN. On a family mesh INSTANCE_CUSTOM.a
// is the shape plus 4 x a mode (traffic.gd POLICE): 0 the old BLINK lamps, 1 a police light bar
// switched off (its lenses dim, still two-tone), 2 flashing: the patrol car's blue and red lenses
// in turns, 0.2 s each (2.5 Hz, UV.y shifts the beat), the guards' amber pair together at 1.5 Hz;
// a lit lens glows by day too, more at night.
//
// Road life (2026-11-26, docs/design/road-life.md): DRESS. A family's parts 9 and 10 are a car's
// dressing, there only in mode 3 (part 9: the driving school's L box, the "Elka") and mode 4
// (part 10: a wedding car's ribbons and bouquet); in any other mode their vertices fold to a
// point (no triangles drawn, no draw call of their own). A BLINK lamp with UV.y over 9.5 flashes at
// the hazard beat (1.4 Hz, all together). New traffic lenses (part 15) can also use that beat
// on vans, and take the illuminated left/right flags from the family's custom alpha.
// Traffic's low five alpha bits retain shape and mode. Bits 5–8 are brake, left, right and flash.

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"

global uniform float rain;
global uniform float snow_cover;
// access.gd push_lights(): x calm (emergency lenses steady and softer), y color_safe (red lens white).
global uniform vec2 access_lights;
uniform float clouds = 0.18;
// Pedestrians swing their legs; vehicles leave this at 0.
uniform float walk = 0.0;
// Event flags (event_day.gd, 11 listopada): the cloth (UV.y = 2) ripples in the wind, more the
// further it is from the pole; every other material leaves this at 0.
uniform float sway = 0.0;
varying vec3 world_pos;
varying vec3 tint;
varying vec3 glow;
varying float blink;
// Loop 3g-1 SIREN: x 0 none, 1 off, 2 flashing; y the beat's shift; z flashes a second.
varying vec3 siren;
varying float fixed_part;
varying vec3 world_n;

const vec3 TROUSERS[4] = vec3[](vec3(0.18, 0.22, 0.33), vec3(0.12, 0.12, 0.13), vec3(0.42, 0.40, 0.37), vec3(0.55, 0.45, 0.32));

// A unit normal packed by models.gd _pack_normal(): octahedral, 12 bits a coordinate.
vec3 unpack_normal(float f) {
	float hi = floor(f / 4096.0);
	vec2 e = vec2(hi, f - hi * 4096.0) / 4095.0 * 2.0 - 1.0;
	vec3 n = vec3(e, 1.0 - abs(e.x) - abs(e.y));
	if (n.z < 0.0) {
		n.xy = (1.0 - abs(n.yx)) * vec2(n.x >= 0.0 ? 1.0 : -1.0, n.y >= 0.0 ? 1.0 : -1.0);
	}
	return normalize(n);
}

void vertex() {
	float code = UV.x;
	float siren_mode = 0.0;
	int shape = 0;
	int instance_bits = 0;
	if (code > 15.5) {
		code -= 16.0;
		instance_bits = int(INSTANCE_CUSTOM.a + 0.5);
		siren_mode = float((instance_bits >> 2) & 7);
		shape = instance_bits & 3;
		if (shape > 0) {
			vec4 m = shape == 1 ? CUSTOM0 : (shape == 2 ? CUSTOM1 : CUSTOM2);
			VERTEX = m.xyz;
			NORMAL = unpack_normal(m.w);
		}
	}
	vec3 c = srgb_to_linear(COLOR.rgb);
	int part = int(code + 0.5);
	if ((part == 9 && siren_mode < 2.5) || (part == 9 && siren_mode > 3.5) || (part == 10 && siren_mode < 3.5)) {
		VERTEX = vec3(0.0);
	}
	// A chain front (parts 11-14) on a wall that faces away from the camera: the camera never sees
	// that wall, but the occlusion ghost (building.gdshader) cuts the building and showed the
	// front's dark back through it. Its basis z is the wall's outward normal (storefronts.gd).
	if (part >= 11 && part <= 14 && dot(MODEL_MATRIX[2].xz, INV_VIEW_MATRIX[2].xz) < 0.0) {
		VERTEX = vec3(0.0);
	}
	glow = vec3(0.0);
	blink = 0.0;
	siren = vec3(0.0);
	if (part == 0) {
		c *= srgb_to_linear(INSTANCE_CUSTOM.rgb);
	} else if (part == 2) {
		c = srgb_to_linear(TROUSERS[int(clamp(fract(INSTANCE_CUSTOM.a) * 4.0, 0.0, 3.0))]);
	} else if (part == 3) {
		glow = vec3(1.0, 0.9, 0.7) * 3.0;
		if (UV.y > 0.5 && (instance_bits & 256) != 0) {
			siren = vec3(2.0, 0.5, 0.0);
		}
	} else if (part == 4) {
		glow = vec3(1.0, 0.06, 0.04) * 2.2;
		if (UV.y > 0.5 && (instance_bits & 32) != 0) {
			siren = vec3(2.0, 0.5, 0.0);
		}
	} else if (part == 5) {
		glow = vec3(1.0, 0.82, 0.55) * 0.75;
	} else if (part == 6) {
		glow = c * 1.6;
	} else if (part == 7 && UV.y > 9.5) {
		// The hazard lamps: off (a dim lens) unless mode 2.
		siren = vec3(max(siren_mode, 1.0), 0.0, 1.4);
	} else if (part == 7 && siren_mode > 0.5) {
		siren = vec3(siren_mode, UV.y, shape == 1 ? 1.5 : 2.5);
	} else if (part == 7) {
		glow = c * 4.0;
		blink = 1.0 + UV.y;
	} else if (part == 8) {
		// A touch more orange than the paint: a saturated red tops out at a low luma, so
		// the glow needs some green to climb clear of the road (kept red-orange, hue ~13
		// degrees: the jobs' beacon is orange, 24).
		glow = (c + vec3(0.0, 0.028, 0.008)) * UV.y * (0.75 + 0.25 * max(NORMAL.y, 0.0));
	} else if (part == 11) {
		// A painted chain-store fascia. Keep the saturated colour under the white lettering.
		c *= srgb_to_linear(INSTANCE_CUSTOM.rgb);
		glow = c * 0.65;
	} else if (part == 12) {
		// The pane's vertex shade distinguishes the pale interior from the dark glass.
		vec3 interior = INSTANCE_CUSTOM.a < 0.5 ? vec3(0.73, 0.88, 1.0) : vec3(1.0, 0.76, 0.53);
		glow = c * interior * 1.55;
		c *= 0.25;
	} else if (part == 13 && INSTANCE_CUSTOM.a < 1.5) {
		// The clothing shop's display silhouettes fold to a point in the other shops.
		VERTEX = vec3(0.0);
	} else if (part == 15) {
		// |UV.y| is 1/2 at the front (left/right), 3/4 at the rear. Negative marks a van.
		int side = int(abs(UV.y)) & 1;
		int indicator_bit = side == 1 ? 64 : 128;
		if ((instance_bits & indicator_bit) != 0) {
			// Reuse the siren's daytime emission with a fixed lit phase.
			siren = vec3(2.0, 0.5, 0.0);
		} else if (UV.y < 0.0 && siren_mode == 2.0) {
			siren = vec3(2.0, 0.0, 1.4);
		} else {
			siren = vec3(1.0, 0.0, 0.0);
		}
	}
	tint = c;
	fixed_part = 0.0;
	if (snow_cover > 0.001) {
		// winter only: summer pays no vertex work for the shrubs' dulling (audit 2026-12-17)
		fixed_part = float(part == 1 && shape == 0);
	}
	// A person's look (models.gd PERSON, person_look; F 2026-12-22): a row marked 20 + bit is drawn
	// only when the instance's look (its alpha's 16s) has that bit, one marked 40 + bit only without
	// it (the phone forearm swaps for the hanging one). Folded rows shrink to the feet.
	if (part <= 2 && UV.y > 19.5) {
		bool without = UV.y > 39.5;
		int bit = int(UV.y - (without ? 40.0 : 20.0) + 0.5);
		bool has = ((int(INSTANCE_CUSTOM.a / 16.0) >> bit) & 1) != 0;
		if (has == without) {
			VERTEX = vec3(0.0);
		}
	}
	// A pedestrian's alpha of 2 or more (trains.gd STAND_A) below its look's 16s: one waiting on a
	// platform, standing still. Only the legs (UV.y +-1) swing.
	if (walk > 0.0 && abs(UV.y) > 0.5 && abs(UV.y) < 1.5 && mod(INSTANCE_CUSTOM.a, 16.0) < 2.0) {
		float phase = TIME * 9.0 + float(INSTANCE_ID) * 1.7;
		VERTEX.z += UV.y * sin(phase) * walk * clamp(1.0 - VERTEX.y / 0.9, 0.0, 1.0);
	}
	if (sway > 0.0 && UV.y > 1.5) {
		float w = TIME * 3.4 + float(INSTANCE_ID) * 2.3 + VERTEX.x * 5.0;
		float arm = clamp(VERTEX.x * 1.1, 0.0, 1.0);
		VERTEX.z += sin(w) * sway * arm;
		VERTEX.y += sin(w * 0.7 + 1.3) * sway * 0.35 * arm;
	}
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = vec3(0.0, 1.0, 0.0);
	if (snow_cover > 0.001) {
		world_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	}
}

void fragment() {
	vec3 col = tint;
	// Winter (F 2026-12-17, shrubs staying summer green in Zima): poured dressing's shrubs (a green fixed part) go dull frosted green with a
	// dusting on top, as building.gdshader does for hedges; other colours keep a light top dusting.
	if (snow_cover > 0.001 && fixed_part > 0.5) {
		float s_green = step(col.r * 1.3 + 0.002, col.g) * step(col.b * 1.3, col.g);
		float s_cold = smoothstep(0.0, 0.3, snow_cover);
		float s_lum = dot(col, vec3(0.3, 0.59, 0.11));
		col = mix(col, vec3(s_lum) * vec3(0.86, 0.94, 0.84) * 0.72, s_green * s_cold * 0.8);
		float s_up = smoothstep(0.55, 0.85, world_n.y);
		float s_on = s_up * s_green * smoothstep(0.2, 0.9, snow_cover) * 0.75;
		col = mix(col, vec3(0.80, 0.84, 0.90), s_on);
	}
	ALBEDO = col * cloud_shade(world_pos.xz, TIME, clouds, daylight, rain);
	ROUGHNESS = 0.7;
	SPECULAR = 0.3;
	vec3 em = vec3(0.0);
	if (lights_on > 0.001) {
		vec3 g = glow;
		if (blink > 0.5) {
			// On a little over half the time, about once a second.
			g *= step(0.42, fract(TIME * 1.15 + blink - 1.0));
		}
		em = (g + tint * lamp_light(world_pos.xz) * 1.4) * lights_on;
	}
	if (siren.x > 0.5) {
		// Loop 3g-1 SIREN: a lit lens glows (by day too); an unlit one is dim but keeps its hue.
		float lit = siren.x > 1.5 ? step(0.5, fract(TIME * siren.z + siren.y)) : 0.0;
		// Beacons (police, guard, ambulance, fire: z 1.5 and up), not the van hazards (z 1.4),
		// obey access.gd: Calm burns every lit lens steady at half strength (police.gd's halos
		// do the same); colour-safe turns the red lens warm white (the halos' HALO_SAFE).
		vec3 lens = tint;
		if (siren.z > 1.45) {
			if (siren.x > 1.5 && access_lights.x > 0.5) {
				lit = 0.5;
			}
			if (access_lights.y > 0.5 && tint.g < 0.4 * tint.r && tint.b < 0.4 * tint.r) {
				lens = vec3(1.0, 0.97, 0.88);
			}
		}
		ALBEDO = lens * mix(0.3, 1.0, lit);
		em += lens * lit * (1.2 + 2.8 * lights_on);
	}
	EMISSION = em;
}
