shader_type spatial;
// Welded mesh and the net: thin wires that fade to an even veil where a wire is under a pixel, so
// they never shimmer. UV is in metres.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 wire : source_color = vec4(0.06, 0.09, 0.12, 0.85);
uniform float cell = 0.05;
uniform float thick = 0.004;

void fragment() {
	vec2 p = UV / cell;
	vec2 w = max(fwidth(p), vec2(0.0001));
	vec2 d = abs(fract(p - 0.5) - 0.5);
	float half_wire = thick / cell * 0.5;
	vec2 sharp = 1.0 - smoothstep(vec2(half_wire), vec2(half_wire) + w, d);
	vec2 even = vec2(clamp(half_wire * 2.0, 0.0, 1.0)) + 0.04;
	vec2 one = mix(sharp, even, smoothstep(0.35, 0.9, w));
	ALBEDO = wire.rgb;
	ALPHA = wire.a * (one.x + one.y - one.x * one.y);
}
