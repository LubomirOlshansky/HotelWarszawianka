shader_type spatial;
// The wild boars (boar_models.gd): one low-poly mesh holds the sow and the piglet, one MultiMesh draws
// a family. The walk is worked out here from the distance walked, so a hoof on the ground stays where
// it was put: scripts give the phase, not a clock (one that stands runs on it too, for its tail and nose).
//
// UV.x: colour (0 its own; 1 a stripe or the dark between two, coat on an older one) + 10 on the
// piglet's vertices. UV.y: the bone (body 0, head 1, ear 2, tail 3; legs 4-7 upper, 8-11 lower, 12-15
// hoof, in the order hind left, front left, hind right, front right). 16: tusks.
// INSTANCE_CUSTOM: r the stride's phase (0..1), g the gait (0 stands, 1 walks, 2 trots, 3 runs), b the
// head (0 carried, 1 nose on the ground), a the look (1 piglet + 2 tusks or stripes, + 0..0.99 tone).

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"

global uniform float rain;
uniform float clouds = 0.18;

// Copies of boar_models.gd's RIG (check_dziki.gd holds them equal): hip height, upper and lower leg,
// front and hind hip z; and the neck and tail joints (y, z).
const vec3 LEG[2] = vec3[](vec3(0.47, 0.25, 0.27), vec3(0.25, 0.135, 0.145));
const vec2 HIP_Z[2] = vec2[](vec2(-0.27, 0.35), vec2(-0.13, 0.17));
const vec4 JOINT[2] = vec4[](vec4(0.66, -0.36, 0.62, 0.53), vec4(0.345, -0.17, 0.33, 0.255));
// How far a hoof travels on the ground, against the hip's height.
const float REACH = 0.8;

varying vec3 world_pos;
varying vec3 tint;

// Turns (y, z) about x: a leg hanging straight down swings back by `a`.
vec2 swing(vec2 yz, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(yz.x * c + yz.y * s, yz.y * c - yz.x * s);
}

void vertex() {
	int look = int(INSTANCE_CUSTOM.a);
	int kind = look & 1;
	bool extra = (look & 2) != 0;
	int part = int(UV.x + 0.5);
	int bone = int(UV.y + 0.5);
	vec3 c = COLOR.rgb;
	if (part % 10 == 1 && !extra) {
		c = vec3(0.45, 0.34, 0.25);
	}
	c *= 0.9 + 0.2 * fract(INSTANCE_CUSTOM.a);
	tint = srgb_to_linear(c);

	float phase = INSTANCE_CUSTOM.r;
	float gait = INSTANCE_CUSTOM.g;
	float going = clamp(gait * 3.0, 0.0, 1.0);
	float trot = clamp(gait - 1.0, 0.0, 1.0);
	float run = clamp(gait - 2.0, 0.0, 1.0);
	float size = kind == 1 ? 0.53 : 1.0;
	vec3 leg = LEG[kind];
	if (kind == 0 && extra && bone < 3) {
		// The tusked boar: taller and wider in the shoulders than the sow, the rump as it was.
		float fore = smoothstep(0.15, -0.2, VERTEX.z) * smoothstep(-0.8, -0.5, VERTEX.z);
		VERTEX.y += fore * 0.12 * max(VERTEX.y - 0.55, 0.0);
		VERTEX.x *= 1.0 + 0.12 * fore;
	}
	vec2 yz = VERTEX.yz;
	vec2 nyz = NORMAL.yz;

	// The trunk: up and down twice a stride, rolling and swinging a little once.
	float beat = phase * TAU;
	float bob = going * size * (mix(0.008, 0.028, trot) * -cos(beat * 2.0 + 0.6) - 0.01);
	float pitch = going * (mix(0.012, 0.02, trot) * sin(beat * 2.0) + run * 0.09 * sin(beat));
	float roll = going * mix(0.045, 0.02, trot) * sin(beat);

	if (bone < 4 || bone > 15) {
		if (bone == 1 || bone == 2 || bone == 16) {
			vec2 at = JOINT[kind].xy;
			// Nodding with each front step; low while it looks for food, rooting from side to side.
			float a = mix(0.03 + going * mix(0.075, 0.045, trot) * sin(beat * 2.0 + 0.9), 0.85 + 0.07 * sin(beat * 3.0), INSTANCE_CUSTOM.b);
			if (bone == 2) {
				a += going * mix(0.03, 0.12, trot) * sin(beat * 2.0 - 0.6) * (VERTEX.y - at.x) * 4.0 / size;
			}
			yz = at + swing(yz - at, a);
			nyz = swing(nyz, a);
			VERTEX.x += (at.y - VERTEX.z) * (0.09 * going * sin(beat + 0.5) + 0.22 * INSTANCE_CUSTOM.b * sin(beat));
		} else if (bone == 3) {
			vec2 at = JOINT[kind].zw;
			float a = 0.2 + 0.5 * trot;
			float low = at.x - VERTEX.y;
			yz = at + swing(yz - at, a);
			nyz = swing(nyz, a);
			VERTEX.x += low * 0.55 * sin(beat + 1.0);
		}
		// Bent sideways like a spine, the rump against the shoulders.
		VERTEX.x += roll * 0.35 * yz.y;
		yz.x += bob + pitch * yz.y;
		yz.x -= roll * VERTEX.x;
		VERTEX.x += roll * (yz.x - leg.x);
	} else {
		int limb = bone & 3;
		bool front = (limb & 1) == 1;
		float hip_z = front ? HIP_Z[kind].x : HIP_Z[kind].y;
		vec2 hip = vec2(leg.x + bob + pitch * hip_z - roll * VERTEX.x, hip_z);
		// A walk sets them down hind left, front left, hind right, front right; a trot in diagonal
		// pairs; a run the fronts together, then the hinds.
		float at = float(limb) * 0.25 + (front ? 0.25 * trot : 0.0);
		at = mix(at, (front ? 0.45 : 0.0) + (limb > 1 ? 0.12 : 0.0), run);
		float down = mix(mix(0.66, 0.46, trot), 0.32, run);
		float u = fract(phase - at);
		float far = REACH * leg.x * going;
		float lift = 0.0;
		float z = u / down - 0.5;
		if (u > down) {
			float s = (u - down) / (1.0 - down);
			lift = sin(s * PI);
			z = 0.5 - smoothstep(0.0, 1.0, s);
		}
		vec2 hoof = vec2(lift * going * size * mix(0.045, 0.11, trot), hip_z + z * far + (front ? 0.0 : 0.02 * size));
		vec2 d = hoof - hip;
		float r = clamp(length(d), 0.01, leg.y + leg.z - 0.002);
		float lean = atan(d.y, -d.x);
		// The wrist folds forward, the hock back.
		float bend = acos(clamp((leg.y * leg.y + r * r - leg.z * leg.z) / (2.0 * leg.y * r), -1.0, 1.0));
		float a1 = lean + (front ? -bend : bend);
		vec2 knee = hip + leg.y * vec2(-cos(a1), sin(a1));
		vec2 to = hoof - knee;
		float a2 = atan(to.y, -to.x);
		if (bone < 8) {
			yz = hip + swing(yz - vec2(leg.x, hip_z), a1);
			nyz = swing(nyz, a1);
		} else if (bone < 12) {
			yz = knee + swing(yz - vec2(leg.x - leg.y, hip_z), a2);
			nyz = swing(nyz, a2);
		} else {
			float a3 = lift * going * (0.35 + 0.5 * trot);
			yz = hoof + swing(yz - vec2(0.0, hip_z), a3);
			nyz = swing(nyz, a3);
		}
	}
	VERTEX.yz = yz;
	NORMAL.yz = nyz;
	// The other animal of the mesh, and the tusks of one that has none, fold away.
	if ((part >= 10) != (kind == 1) || (bone == 16 && !extra)) {
		VERTEX = vec3(0.0);
	}
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	ALBEDO = tint * cloud_shade(world_pos.xz, TIME, clouds, daylight, rain);
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
	EMISSION = tint * lamp_light(world_pos.xz) * 1.4 * lights_on;
}
