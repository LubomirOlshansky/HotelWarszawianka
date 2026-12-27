shader_type spatial;
// A soft dark spot under a foot or the ball: the light that a body close to the court takes away.
render_mode unshaded, depth_draw_never, shadows_disabled, blend_mix;

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	ALBEDO = vec3(0.0, 0.02, 0.05);
	ALPHA = COLOR.a * pow(clamp(1.0 - d, 0.0, 1.0), 1.5);
}
