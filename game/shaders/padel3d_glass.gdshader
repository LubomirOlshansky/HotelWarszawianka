shader_type spatial;
// Court glass without a reflection pass: nearly clear face on, greener and brighter at a glancing
// angle, with two soft slanted streaks of sky that slide as the camera moves.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 tint : source_color = vec4(0.42, 0.72, 0.74, 0.045);
uniform vec4 sheen : source_color = vec4(1.0, 0.86, 0.68, 0.3);
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float rim = pow(1.0 - facing, 3.0);
	float s = world.x * 0.5 + world.z * 0.42 + world.y * 0.55 + CAMERA_POSITION_WORLD.x * 0.2;
	float streak = smoothstep(0.72, 1.0, sin(s * 1.7)) * 0.6 + smoothstep(0.9, 1.0, sin(s * 1.7 + 0.9)) * 0.4;
	float lift = clamp(world.y / 3.0, 0.0, 1.0);
	ALBEDO = mix(tint.rgb, sheen.rgb, clamp(streak * sheen.a + rim * 0.2, 0.0, 1.0));
	ALPHA = clamp(tint.a + rim * 0.12 + streak * sheen.a * 0.22 * lift, 0.0, 0.4);
}
