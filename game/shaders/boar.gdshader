shader_type spatial;
// The wild boars (boar_models.gd): one MultiMesh draws a family. The walk is worked out here from the
// distance walked, so a hoof on the ground stays where it was put: scripts give the phase, not a clock (one
// that stands runs on it too, for its tail and nose).
//
// UV.x: whose the facet is (0 everybody's, 1 coat, 2 a grown one's, 3 a tusk, 4 coat that is a stripe on a striped piglet).
// UV.y: the bone (body 0, head 1, ear 2, tail 3; legs 4-7: hind left, front left, hind right, front right).
// INSTANCE_CUSTOM: r the stride's phase (0..1), g the gait (0 stands, 1 walks, 2 trots, 3 runs), b the
// head (0 carried, 1 nose on the ground), a the look (1 piglet + 2 tusks or stripes, + 0..0.99 tone).

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"

global uniform float rain;
uniform float clouds = 0.18;
// The crossing uses the same mesh with a head turn, a seated pose and a light edge on the coat.
uniform bool street_family = false;

// Copies of boar_models.gd's HIP (grown, piglet) and REACH (check_dziki.gd holds them equal). Two numbers, not a
// const table: old Adreno drivers draw nothing with a table indexed in a shader.
const float HIP_GROWN = 0.4;
const float HIP_PIGLET = 0.2;
const float REACH = 1.0;
// The neck and the tail's root (y, z), in the grown boar's measures.
const vec2 NECK = vec2(0.72, -0.3);
const vec2 RUMP = vec2(0.72, 0.43);

varying vec3 world_pos;
varying vec3 tint;
varying float back_light;

// Turns (y, z) about x: what hangs straight down swings back by `a`.
vec2 swing(vec2 yz, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(yz.x * c + yz.y * s, yz.y * c - yz.x * s);
}

void vertex() {
	int look = int(INSTANCE_CUSTOM.a);
	bool piglet = (look & 1) == 1;
	bool extra = (look & 2) != 0;
	int part = int(UV.x + 0.5);
	int bone = int(UV.y + 0.5);
	vec3 c = COLOR.rgb;
	if (piglet && extra && part == 4) {
		c = street_family ? vec3(0.96, 0.85, 0.66) : vec3(0.886, 0.765, 0.58);
	} else if (piglet && (part == 1 || part == 4)) {
		// The same shades in the young one's ginger.
		c = min(c * vec3(1.42, 1.38, 1.22), vec3(1.0));
	}
	c *= 0.92 + 0.16 * fract(INSTANCE_CUSTOM.a);
	tint = srgb_to_linear(c);

	float hip = HIP_GROWN;
	float beat = INSTANCE_CUSTOM.r * TAU;
	float gait = INSTANCE_CUSTOM.g;
	float going = clamp(gait * 3.0, 0.0, 1.0);
	float trot = clamp(gait - 1.0, 0.0, 1.0);
	float run = clamp(gait - 2.0, 0.0, 1.0);
	float graze = street_family ? 0.0 : INSTANCE_CUSTOM.b;
	float head_turn = street_family ? INSTANCE_CUSTOM.b : 0.0;
	vec3 v = VERTEX;
	vec3 n = NORMAL;

	// The trunk: up and down twice a stride, waddling from side to side once.
	float bob = going * mix(0.012, 0.045, trot) * -cos(beat * 2.0 + 0.6);
	float pitch = going * (mix(0.015, 0.03, trot) * sin(beat * 2.0) + run * 0.12 * sin(beat));
	float roll = going * mix(0.075, 0.04, trot) * sin(beat);

	if (bone < 4) {
		if (bone == 1 || bone == 2) {
			float a = mix(0.02 + going * mix(0.07, 0.06, trot) * sin(beat * 2.0 + 0.9), 0.62 + 0.08 * sin(beat * 3.0), graze);
			if (bone == 2) {
				// The ears flop after the head.
				a += going * mix(0.12, 0.35, trot) * sin(beat * 2.0 - 0.6) * clamp((v.y - 0.98) * 5.0, 0.0, 1.0) * 0.3;
			}
			if (piglet) {
				v = vec3(0.0, NECK) + (v - vec3(0.0, NECK)) * 1.16;
			}
			v.yz = NECK + swing(v.yz - NECK, a);
			n.yz = swing(n.yz, a);
			v.x += (NECK.y - v.z) * (0.08 * going * sin(beat + 0.5) + 0.25 * graze * sin(beat));
			float neck_z = v.z - NECK.y;
			v.xz = swing(vec2(v.x, neck_z), head_turn * smoothstep(0.0, 0.23, abs(neck_z))) + vec2(0.0, NECK.y);
			n.xz = swing(n.xz, head_turn);
		} else if (bone == 3) {
			float a = 0.25 + 0.7 * trot;
			float low = RUMP.x - v.y;
			v.yz = RUMP + swing(v.yz - RUMP, a);
			n.yz = swing(n.yz, a);
			v.x += low * 0.8 * sin(beat * 2.0 + 1.0);
		}
		v.y += bob + pitch * -v.z;
		float x = v.x;
		v.x += roll * (v.y - hip);
		v.y -= roll * x;
	} else {
		int limb = bone & 3;
		bool front = (limb & 1) == 1;
		// A walk sets them down hind left, front left, hind right, front right; a trot in diagonal
		// pairs; a run the fronts together, then the hinds.
		float at = float(limb) * 0.25 + (front ? 0.25 * trot : 0.0);
		at = mix(at, (front ? 0.45 : 0.0) + (limb > 1 ? 0.12 : 0.0), run);
		float down = mix(mix(0.62, 0.46, trot), 0.32, run);
		float u = fract(INSTANCE_CUSTOM.r - at);
		float lift = 0.0;
		float z = u / down - 0.5;
		if (u > down) {
			float s = (u - down) / (1.0 - down);
			lift = sin(s * PI);
			z = 0.5 - smoothstep(0.0, 1.0, s);
		}
		// The leg leans from the hip to where the hoof is, which stays level: nothing slides or digs in.
		float reach = z * REACH * hip * going;
		float low = clamp((hip - v.y) / (hip - 0.1), 0.0, 1.0);
		v.z += reach * low;
		n = normalize(vec3(n.x, n.y + n.z * reach / hip * step(0.11, v.y), n.z));
		v.y += lift * going * mix(0.09, 0.15, trot) * low + bob * (1.0 - low);
	}
	if (street_family && (look & 4) != 0) {
		// Lower the haunches into a sit, keeping hooves at ground level.
		float hind = smoothstep(-0.22, 0.56, v.z);
		v.y -= (0.065 + 0.32 * hind) * smoothstep(0.08, hip, v.y);
	}
	back_light = street_family ? smoothstep(0.25, 0.9, n.y) * smoothstep(0.3, 0.82, v.y) : 0.0;
	VERTEX = v * ((piglet ? HIP_PIGLET : HIP_GROWN) / hip);
	NORMAL = n;
	// What this one doesn't have folds away.
	if ((part == 2 && piglet) || (part == 3 && (piglet || !extra))) {
		VERTEX = vec3(0.0);
	}
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	ALBEDO = mix(tint, vec3(0.54, 0.33, 0.19), back_light * 0.32) * cloud_shade(world_pos.xz, TIME, clouds, daylight, rain);
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
	EMISSION = (tint * lamp_light(world_pos.xz) * (street_family ? 0.9 : 1.4) + back_light * vec3(0.105, 0.067, 0.037)) * lights_on;
}
