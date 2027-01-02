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
// A part of 8.25 (cabin.gd) is that same paint indoors, under the car's roof: the street lamps hardly reach it.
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
#include "res://shaders/parked.gdshaderinc"
#include "res://shaders/lorry.gdshaderinc"

global uniform float rain;
global uniform float snow_cover;
// access.gd push_lights(): x calm (emergency lenses steady and softer), y color_safe (red lens white).
global uniform vec2 access_lights;
// Left roof, right roof, guard, and the auxiliary gain relative to its roof side.
global uniform vec4 emergency_lights;
uniform bool blue_bar = false;
uniform float clouds = 0.18;
// Pedestrians swing their legs; vehicles leave this at 0.
uniform float walk = 0.0;
// rider_models.gd: radians a second of a stride or a pedal stroke. Over 0 the mesh's four shapes are one
// figure at the quarters of a cycle, and every vertex runs through them (0: the shapes are variants).
uniform float gait = 0.0;
// Event flags (event_day.gd, 11 listopada): the cloth (UV.y = 2) ripples in the wind, more the
// further it is from the pole; every other material leaves this at 0.
uniform float sway = 0.0;
// This instance's people hold umbrellas (models.gd rain_sync): the right forearm comes up to the
// stick (the phone's forearm, models.gd LOOK_PHONE) and the bag that hung from that hand goes.
instance uniform bool umbrella_up = false;
varying vec3 world_pos;
varying vec3 tint;
varying vec3 glow;
varying float blink;
// x mode, y shared gain, z lens type (-1 no lens: a part indoors, 1.4 hazard, 1.5 lens, 1.75 auxiliary, 2 upper core).
varying flat vec3 siren;
varying float fixed_part;
varying vec3 world_n;

// Courier vans (models.gd _van_livery; fleet_looks.gd dress_material() sets these): the bands'
// and names' colours per livery, and the names drawn in the pixel font, one row each.
uniform vec4 courier_accent[12] : source_color;
uniform vec4 courier_ink[12] : source_color;
uniform sampler2D courier_names : hint_default_black, filter_linear_mipmap, repeat_disable;
// Long-haul lorries (lorry.gdshaderinc): the cabs' paints.
uniform vec4 lorry_cabs[8] : source_color;
// A flank's name plate: xy its place in the text, z the livery (0: not a plate).
varying vec3 name_at;
const float NAME_ROWS = 12.0;
// Street-lamp light inside a car, against 1.4 on everything in the open: a trace, so the dash still brightens
// under each lamp. The full share lit the trim over the road itself.
const float INDOOR_LAMPS = 0.12;
const float LAMP_LUMA = 0.4;
const vec3 TROUSERS[4] = vec3[](vec3(0.18, 0.22, 0.33), vec3(0.12, 0.12, 0.13), vec3(0.42, 0.40, 0.37), vec3(0.55, 0.45, 0.32));

void vertex() {
	float code = UV.x;
	float siren_mode = 0.0;
	int shape = 0;
	int instance_bits = 0;
	bool road_lights_off = false;
	bool parked = parked_part(code);
	vec3 parked_paint = vec3(0.0);
	if (parked) {
		int preset = int(clamp(round(INSTANCE_CUSTOM.a), 0.0, 15.0));
		parked_shape(VERTEX, NORMAL, preset, CUSTOM0, CUSTOM1, CUSTOM2);
		parked_paint = parked_color(code, VERTEX.y, preset, INSTANCE_CUSTOM.rgb);
		code = 1.0;
	} else if (code > 15.5) {
		code -= 16.0;
		// A lifted car stores -1 minus the packed value (traffic.gd).
		road_lights_off = INSTANCE_CUSTOM.a < 0.0;
		instance_bits = int(abs(INSTANCE_CUSTOM.a + 0.5));
		siren_mode = float((instance_bits & 31) >> 2);
		shape = (instance_bits & 31) % 4;
		// A figure that walks is always shape 0: the code of light trousers would round up to the next pose.
		if (walk > 0.0 && mod(INSTANCE_CUSTOM.a, 16.0) < 2.0) {
			shape = 0;
		}
		if (gait > 0.0) {
			// The one curve of two harmonics through the four keys: a pedal's circle stays a circle.
			// An alpha of 4 or more under its look's 16s holds the pose.
			float at = float(INSTANCE_ID) * 1.7 + (mod(INSTANCE_CUSTOM.a, 16.0) < 4.0 ? TIME * gait : 0.0);
			float c1 = 0.5 * cos(at);
			float s1 = 0.5 * sin(at);
			float c2 = 0.25 * cos(2.0 * at);
			vec4 w = vec4(0.25 + c2 + c1, 0.25 - c2 + s1, 0.25 + c2 - c1, 0.25 - c2 - s1);
			VERTEX = VERTEX * w.x + CUSTOM0.xyz * w.y + CUSTOM1.xyz * w.z + CUSTOM2.xyz * w.w;
			NORMAL = normalize(NORMAL * w.x + unpack_normal(CUSTOM0.w) * w.y + unpack_normal(CUSTOM1.w) * w.z
					+ unpack_normal(CUSTOM2.w) * w.w);
			shape = 0;
		} else if (shape > 0) {
			vec4 m = shape == 1 ? CUSTOM0 : (shape == 2 ? CUSTOM1 : CUSTOM2);
			VERTEX = m.xyz;
			NORMAL = unpack_normal(m.w);
		}
	}
	vec3 c = srgb_to_linear(parked ? parked_paint : COLOR.rgb);
	int part = int(code + 0.5);
	vec3 paint = INSTANCE_CUSTOM.rgb;
	// A courier van's livery is packed in blue. Its FIXED parts tagged -32 (bands) and -33 (the
	// name plates, painted like the body) fold away on every other instance.
	int livery = int(floor(paint.b * 0.5));
	paint.b -= float(2 * livery);
	name_at = vec3(0.0);
	if (UV.x > 15.5 && livery >= LORRY_LIVERY) {
		// A long-haul lorry: the parts of the other cabs and trailers fold away, the rest takes its
		// paint, and the trailer turns about the hitch.
		int look = lorry_look(paint);
		if (part <= 1 && UV.y <= -40.0) {
			int tag = int(-UV.y + 0.5) - 40;
			int role = tag / 16;
			int kind = lorry_is_cab_role(role) ? lorry_cab(look) : lorry_trailer(look);
			if (((tag >> kind) & 1) == 0) {
				VERTEX = vec3(0.0);
			} else if (role == LORRY_CAB_PAINT) {
				c = lorry_cabs[look / 12].rgb;
			} else if (role == LORRY_ACCENT || role == LORRY_CAB_ACCENT) {
				c = courier_accent[livery - 1].rgb;
			} else if (role == LORRY_NAME) {
				c = srgb_to_linear(paint);
				name_at = vec3(lorry_name_at(VERTEX, lorry_trailer(look)), float(livery));
			}
		}
		if (lorry_on_trailer(VERTEX)) {
			mat2 turn = lorry_fold(INSTANCE_CUSTOM.r);
			VERTEX.xz = turn * VERTEX.xz;
			NORMAL.xz = turn * NORMAL.xz;
		}
	} else if (UV.x > 15.5 && part == 1 && UV.y <= -32.0 && UV.y >= -33.0) {
		if (livery == 0) {
			VERTEX = vec3(0.0);
		} else if (UV.y > -32.5) {
			c = courier_accent[livery - 1].rgb;
		} else {
			c = srgb_to_linear(paint);
			// The box van's plate sits higher (shape 1). 64 x 11 pixels of 4.4 cm, read from outside.
			vec2 mid = shape == 1 ? vec2(1.18, 2.02) : vec2(1.15, 1.7);
			name_at = vec3(0.5 - sign(VERTEX.x) * (VERTEX.z - mid.x) / 2.816,
					0.5 - (VERTEX.y - mid.y) / 0.484, float(livery));
		}
	}
	// Only CAR PAINT/FIXED faces use these negative tags: four roles per cabin group.
	if (UV.x > 15.5 && part <= 1 && UV.y <= -16.0 && UV.y >= -31.0) {
		vec2 look = floor(paint.rg * 0.5);
		paint.rg -= look * 2.0;
		int tag = int(-UV.y) - 16;
		int group = tag / 4;
		int role = tag % 4;
		int cabin = siren_mode >= 3.0 ? 0 : int(look.x);
		if (group > 0 && group != cabin + 1) {
			VERTEX = vec3(0.0);
		}
		int finish = int(look.y);
		if (role == 1 && finish >= 2) {
			paint = (finish == 2 ? vec3(36.0, 41.0, 52.0) : vec3(229.0, 226.0, 215.0)) / 255.0;
		} else if (role == 2) {
			c = srgb_to_linear((finish == 1 ? vec3(182.0, 190.0, 196.0) : vec3(52.0, 55.0, 60.0)) / 255.0);
		} else if (role == 3) {
			const vec3 hubs[4] = {vec3(146.0, 152.0, 158.0), vec3(83.0, 89.0, 97.0),
					vec3(203.0, 208.0, 210.0), vec3(104.0, 101.0, 95.0)};
			c = srgb_to_linear(hubs[finish] / 255.0);
		}
	}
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
		c *= srgb_to_linear(paint);
	} else if (part == 2) {
		c = srgb_to_linear(TROUSERS[int(clamp(fract(INSTANCE_CUSTOM.a) * 4.0, 0.0, 3.0))]);
	} else if (part == 3 && !road_lights_off) {
		glow = vec3(1.0, 0.9, 0.7) * 3.0;
		if (UV.y > 0.5 && (instance_bits & 256) != 0) {
			siren = vec3(2.0, 0.5, 0.0);
		}
	} else if (part == 4 && !road_lights_off) {
		glow = vec3(1.0, 0.06, 0.04) * 2.2;
		if (UV.y > 0.5 && (instance_bits & 32) != 0) {
			siren = vec3(2.0, 0.5, 0.0);
		}
	} else if (part == 5) {
		// Negative window UV.y dims the view into a rear saloon. Existing panes use full glow.
		glow = vec3(1.0, 0.82, 0.55) * 0.75 * (UV.y < 0.0 ? -UV.y : 1.0);
	} else if (part == 6) {
		glow = c * 1.6;
	} else if (part == 7 && UV.y > 9.5) {
		// The hazard lamps: off (a dim lens) unless mode 2.
		siren = vec3(max(siren_mode, 1.0), 0.0, 1.4);
	} else if (part == 7 && UV.y >= 6.0) {
		// The fire engine's existing white stripe catches a faint wash from its own bar.
		float gain = UV.y < 6.25 ? emergency_lights.x : emergency_lights.y;
		if (siren_mode > 1.5) {
			glow = vec3(0.06, 0.22, 1.0) * gain * 0.25;
		}
	} else if (part == 7 && siren_mode > 0.5) {
		bool right = fract(UV.y) > 0.25;
		float gain = shape == 1 ? emergency_lights.z : (right ? emergency_lights.y : emergency_lights.x);
		bool aux = UV.y >= 2.0 && UV.y < 3.0;
		if (aux) {
			gain *= emergency_lights.w;
		}
		siren = vec3(siren_mode, gain, UV.y >= 4.0 ? 2.0 : (aux ? 1.75 : 1.5));
	} else if (part == 7) {
		glow = c * 4.0;
		blink = 1.0 + UV.y;
	} else if (part == 8) {
		// A touch more orange than the paint: a saturated red tops out at a low luma, so
		// the glow needs some green to climb clear of the road (kept red-orange, hue ~13
		// degrees: the jobs' beacon is orange, 24).
		glow = (c + vec3(0.0, 0.028, 0.008)) * UV.y * (0.75 + 0.25 * max(NORMAL.y, 0.0));
		if (code > 8.1) {
			siren.z = -1.0;
		}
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
		if (!road_lights_off && (instance_bits & indicator_bit) != 0) {
			// Reuse the siren's daytime emission with a fixed lit phase.
			siren = vec3(2.0, 0.5, 0.0);
		} else if (!road_lights_off && UV.y < 0.0 && siren_mode == 2.0) {
			siren = vec3(2.0, 0.0, 1.4);
		} else {
			siren = vec3(1.0, 0.0, 0.0);
		}
	}
	tint = c;
	fixed_part = 0.0;
	if (snow_cover > 0.001) {
		// winter only: summer pays no vertex work for the shrubs' dulling (audit 2026-12-17)
		fixed_part = float(part == 1 && shape == 0 && (!parked || UV.x == -34.0 || UV.x == -35.0));
	}
	// A person's look (models.gd PERSON, person_look; F 2026-12-22): a row marked 20 + bit is drawn
	// only when the instance's look (its alpha's 16s) has that bit, one marked 40 + bit only without
	// it (the phone forearm swaps for the hanging one). Folded rows shrink to the feet.
	// The corn scooter uses the same bits on its emissive strip, lamp and speaker.
	if ((part <= 2 || part == 6) && UV.y > 19.5) {
		bool without = UV.y > 39.5;
		int bit = int(UV.y - (without ? 40.0 : 20.0) + 0.5);
		bool has = ((int(INSTANCE_CUSTOM.a / 16.0) >> bit) & 1) != 0;
		float pose = mod(INSTANCE_CUSTOM.a, 16.0);
		// Alpha bit 3 marks people waiting under a bus shelter (pedestrians.gd).
		if (umbrella_up && pose < 8.0 && (bit == 4 || bit == 0)) {
			has = bit == 4;
		}
		if (has == without) {
			VERTEX = vec3(0.0);
		}
	}
	// A pedestrian's alpha of 2 or more (trains.gd STAND_A) below its look's 16s: one waiting on a
	// platform, standing still. Only the legs (UV.y +-1) swing.
	if (walk > 0.0 && abs(UV.y) > 0.5 && abs(UV.y) < 1.5 && mod(INSTANCE_CUSTOM.a, 8.0) < 2.0) {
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
	vec2 name_dx = dFdx(name_at.xy) * vec2(1.0, 1.0 / NAME_ROWS);
	vec2 name_dy = dFdy(name_at.xy) * vec2(1.0, 1.0 / NAME_ROWS);
	if (name_at.z > 0.5) {
		float row = (floor(name_at.z + 0.5) - 1.0 + clamp(name_at.y, 0.0, 1.0)) / NAME_ROWS;
		float ink = textureGrad(courier_names, vec2(name_at.x, row), name_dx, name_dy).r;
		col = mix(col, courier_ink[int(name_at.z + 0.5) - 1].rgb, smoothstep(0.2, 0.6, ink));
	}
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
	// A name plate takes the street lamps with its letters on it, or the light washes them out.
	vec3 lens = name_at.z > 0.5 ? col : tint;
	if (siren.x > 0.5) {
		// Loop 3g-1 SIREN: a lit lens glows (by day too); an unlit one is dim but keeps its hue.
		float lit = 0.0;
		if (siren.z > 1.45) {
			lit = siren.x > 1.5 ? siren.y : 0.0;
			if (siren.x > 1.5 && access_lights.x > 0.5) {
				lit = 0.5 * (siren.z == 1.75 ? emergency_lights.w : 1.0);
			}
			bool red_lens = tint.g < 0.4 * tint.r && tint.b < 0.4 * tint.r;
			if (red_lens && access_lights.y > 0.5 && (!blue_bar || siren.z > 1.75)) {
				lens = vec3(1.0, 0.97, 0.88);
			} else {
				if (red_lens && blue_bar) {
					lens = srgb_to_linear(vec3(0.2392, 0.4824, 1.0));
				}
				// The core keeps the existing peak. Dim the surrounding lens for contrast.
				if (siren.z <= 1.75 && access_lights.x <= 0.5) {
					lens *= 0.8;
				}
			}
		} else if (siren.x > 1.5) {
			lit = siren.z > 0.0 ? step(0.5, fract(TIME * 1.4)) : 1.0;
		}
		ALBEDO = lens * mix(0.3, 1.0, lit);
		em = lens * lit * (1.2 + 2.8 * lights_on);
	}
	if (lights_on > 0.001) {
		vec3 g = glow;
		if (blink > 0.5) {
			// On a little over half the time, about once a second.
			g *= step(0.42, fract(TIME * 1.15 + blink - 1.0));
		}
		// Under a lamp a near-white jacket or coat glowed like a lamp itself (31 Dec 2026): what the
		// street lamps light up is held to LAMP_LUMA.
		float cap = min(1.0, LAMP_LUMA / max(dot(lens, vec3(0.299, 0.587, 0.114)), 0.001));
		em += (g + lens * lamp_light(world_pos.xz) * (siren.z < -0.5 ? INDOOR_LAMPS : 1.4) * cap) * lights_on;
	}
	EMISSION = em;
}
