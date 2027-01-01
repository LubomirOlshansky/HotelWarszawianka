shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://shaders/night.gdshaderinc"

uniform bool blade_heap = false;

varying vec3 world_pos;
varying flat vec4 finish; // corner twist, face shade, snow cover, vertical cut

void vertex() {
	finish = blade_heap ? vec4(0.0, COLOR.r, 1.0, 0.0) : INSTANCE_CUSTOM;
	VERTEX.y += VERTEX.x * VERTEX.z * finish.x;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Tiny fixed grains give the same snow a little texture without breaking up the cut.
	vec2 tile = floor(world_pos.xz * 7.0 + world_pos.y * 4.0);
	float grain = fract(dot(tile, vec2(0.367, 0.713)));
	float snow = smoothstep(0.0, 0.24, finish.z);
	vec3 asphalt = vec3(0.084, 0.092, 0.106);
	vec3 powder = mix(vec3(0.84, 0.90, 0.98), vec3(0.68, 0.79, 0.93), finish.w);
	vec3 base = mix(asphalt, powder, snow) * finish.y * mix(0.93, 1.03, grain);
	vec3 light = vec3(1.0);
	if (daylight < 1.0) {
		vec3 night = vec3(0.19, 0.23, 0.31) + lamp_light(world_pos.xz) * 0.48;
		light = mix(night, light, daylight);
	}
	ALBEDO = base * light;
}
