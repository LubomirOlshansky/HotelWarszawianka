shader_type spatial;
// Static original picture across both faces of the LED wall: moon, river and bridge
// in blue on a dark field. UV is in metres, continuous around the corner.
render_mode unshaded, cull_disabled, depth_draw_opaque, shadows_disabled, fog_disabled;

global uniform float lights_on;
uniform vec2 size = vec2(45.0, 9.6);

float ink(float distance_to_edge) {
	return 1.0 - smoothstep(0.0, 0.035, distance_to_edge);
}

void fragment() {
	vec2 p = UV / size;
	vec3 col = mix(vec3(0.04, 0.09, 0.22), vec3(0.09, 0.25, 0.51), 1.0 - p.y);
	float moon = length((p - vec2(0.70, 0.73)) * vec2(size.x / size.y, 1.0));
	col += vec3(0.08, 0.22, 0.43) * exp(-moon * 8.0);
	col = mix(col, vec3(0.50, 0.80, 0.98), ink(moon - 0.095));

	// The silhouette on the far bank and strokes of reflected blue in the river.
	float house = floor(p.x * 59.0);
	float roof = 0.36 + 0.16 * fract(sin(house * 83.31) * 437.12);
	col = mix(col, vec3(0.06, 0.19, 0.38), step(p.y, roof) * step(0.32, p.y));
	float ripple = abs(fract(p.y * 40.0 + 0.3 * sin(p.x * 59.0)) - 0.5);
	vec3 river = mix(vec3(0.03, 0.10, 0.27), vec3(0.20, 0.57, 0.88),
			ink(ripple - 0.035) * exp(-abs(p.x - 0.70) * 8.0));
	col = mix(col, river, step(p.y, 0.33));

	float deck = ink(abs(p.y - 0.36) - 0.016);
	float pier_x = abs(fract(p.x * 3.0 + 0.5) - 0.5);
	float pier = ink(pier_x - 0.013) * step(0.19, p.y) * step(p.y, 0.64);
	float cable = ink(abs(p.y - (0.64 - pier_x * 0.54)) - 0.009) * step(0.33, p.y);
	col = mix(col, vec3(0.39, 0.72, 0.94), max(deck, max(pier, cable)));

	vec2 grid = abs(fract(UV / vec2(2.15, 3.2) + vec2(0.0, 0.5)) - 0.5) * vec2(2.15, 3.2);
	float mullion = mix(0.34, 1.0, smoothstep(0.03, 0.075, min(grid.x, grid.y)));
	vec2 pixels = abs(fract(UV * 5.0) - 0.5);
	float leds = 1.0 - 0.09 * smoothstep(0.35, 0.5, max(pixels.x, pixels.y));
	vec2 rim = min(UV, size - UV);
	float edge = smoothstep(0.08, 0.28, min(rim.x, rim.y));
	ALBEDO = pow(mix(vec3(0.035, 0.05, 0.11), col, edge), vec3(2.2))
			* mullion * leds * (0.82 + 0.72 * lights_on);
}
