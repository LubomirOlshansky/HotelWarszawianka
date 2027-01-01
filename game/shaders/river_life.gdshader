shader_type spatial;
// Everything alive along the boat race: the people on the quay, the crews of the rafts, flags, sausages and
// inflatables. One mesh holds a whole reach, and each part turns about its own joint here, so a crowd of
// hundreds moves smoothly in one draw (river_life.gd writes the joints).
//
// CUSTOM0: the joint (x, y, z) and how high the part hops (m).
// CUSTOM1: the axis it turns about, as long as the angle it turns (radians), and its calm: the share of the
// movement left when no boat is near (0 to 1), or -1 for an arm that hangs down and goes up when one comes.
// UV2: turns a second and the phase, both in turns.
// INSTANCE_CUSTOM (crowds only): x shifts the beat, yzw is the colour of whatever is painted pure magenta.

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"

global uniform float rain;
uniform float clouds = 0.18;
uniform float clock = 0.0;
// The two boats people look at: x, z, x, z.
uniform vec4 heroes = vec4(1e6);

varying vec3 world_pos;
varying vec3 tint;

vec3 turned(vec3 v, vec3 axis, float a) {
	float c = cos(a);
	return v * c + cross(axis, v) * sin(a) + axis * dot(axis, v) * (1.0 - c);
}

void vertex() {
	vec3 ink = COLOR.r > 0.98 && COLOR.g < 0.02 && COLOR.b > 0.98 ? INSTANCE_CUSTOM.yzw : COLOR.rgb;
	tint = srgb_to_linear(ink);
	vec3 at = (MODEL_MATRIX * vec4(CUSTOM0.xyz, 1.0)).xyz;
	float near = min(distance(at.xz, heroes.xy), distance(at.xz, heroes.zw));
	float joy = 1.0 - smoothstep(22.0, 58.0, near);
	float beat = (clock * UV2.x * mix(0.72, 1.0, joy) + UV2.y + INSTANCE_CUSTOM.x) * TAU;
	float size = length(CUSTOM1.xyz);
	vec3 v = VERTEX;
	if (size > 0.001) {
		float calm = CUSTOM1.w;
		float a = calm < 0.0 ? size * joy * (0.82 + 0.18 * sin(beat)) : size * mix(calm, 1.0, joy) * sin(beat);
		vec3 axis = CUSTOM1.xyz / size;
		v = CUSTOM0.xyz + turned(v - CUSTOM0.xyz, axis, a);
		NORMAL = turned(NORMAL, axis, a);
	}
	v.y += CUSTOM0.w * abs(sin(beat * 0.5)) * mix(0.12, 1.0, joy);
	VERTEX = v;
	world_pos = (MODEL_MATRIX * vec4(v, 1.0)).xyz;
}

void fragment() {
	ALBEDO = tint * cloud_shade(world_pos.xz, TIME, clouds, daylight, rain);
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
	EMISSION = tint * (lamp_light(world_pos.xz) * 1.4 * lights_on + 0.07);
}
