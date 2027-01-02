shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://shaders/night.gdshaderinc"

uniform bool blade_heap = false;
uniform bool patch_marker = false;
// Match ground.gdshader's depth convention. The cover sits between the road and road paint.
uniform float ground_bias = 0.32;

varying vec3 world_pos;
varying flat vec4 finish; // corner twist, face shade, snow cover, vertical cut

void vertex() {
	finish = blade_heap ? vec4(0.0, COLOR.r, 1.0, 0.0) : INSTANCE_CUSTOM;
	VERTEX.y += VERTEX.x * VERTEX.z * finish.x;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float lens = 1.0 - PROJECTION_MATRIX[3].w;
	view.z += ground_bias * (1.0 - lens);
	POSITION = PROJECTION_MATRIX * view;
	POSITION.z *= 1.0 + min(0.18 * ground_bias,
		(0.14 * (1.0 - exp(-5.0 * ground_bias)) + 0.04 * smoothstep(0.3, 0.36, ground_bias))
		/ max(CAMERA_POSITION_WORLD.y - world_pos.y, 0.5)) * lens;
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
	ALBEDO = patch_marker ? vec3(1.0, 0.73, 0.15) : base * light;
}
