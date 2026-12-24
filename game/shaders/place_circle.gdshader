shader_type spatial;
// The circle round a place to reach (beacon.gd `Circle`): a tint on the ground, a line at its edge
// and a low see-through wall that fades upwards. The vertex colour is the marker's colour and its
// alpha how much of it shows; UV.x is 1 on the wall. By day the wall covers a little of what is
// behind it; at night it adds its light instead, so it glows without hiding the street.
//
// Like every see-through surface it draws after the post-process quad (render_priority 1 on the
// material), which would paint over it otherwise.

render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

global uniform float lights_on;
global uniform vec2 access_lights;

// Metres the surface is pulled towards the camera (depth only): the road's layers are already
// pulled up to 0.42 m (ground.gdshader). The wall needs less, so that a car hides what is behind it.
const float LIFT_GROUND = 0.9;
const float LIFT_WALL = 0.3;

varying flat float breath;

void vertex() {
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	v.z += mix(LIFT_GROUND, LIFT_WALL, UV.x);
	POSITION = PROJECTION_MATRIX * v;
	COLOR.rgb = pow(COLOR.rgb, vec3(2.2)); // the mesh is painted in sRGB
	// The wall breathes slowly; still with Calm on (access.gd).
	breath = 1.0 - 0.22 * UV.x * (0.5 + 0.5 * sin(TIME * 3.0)) * step(access_lights.x, 0.5);
}

void fragment() {
	float a = COLOR.a * breath;
	ALBEDO = COLOR.rgb * a;
	ALPHA = a * (1.0 - lights_on * UV.x);
}
