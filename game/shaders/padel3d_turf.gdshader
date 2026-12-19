shader_type spatial;
// Padel turf with its lines in one surface: short fibres, sand worked into them, and the softer
// patches play leaves. `grain` is a tiling noise (r fibres, g patches, b sand).
render_mode diffuse_lambert, specular_schlick_ggx;

uniform vec3 turf : source_color = vec3(0.07, 0.29, 0.52);
uniform vec3 line : source_color = vec3(0.93, 0.95, 0.92);
// Anisotropic with clamp, wrapped by hand (`tile`): Godot 4.7.2 gives the anisotropic repeat sampler
// slot 17 of the fragment stage, and the iPhone 11's GPU (A13, no argument buffers) has 16, so a
// repeat_enable here made Metal reject the court's pipelines (black court, 2026-12-18).
uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_disable;
varying vec2 at;

void vertex() {
	at = VERTEX.xz;
}

vec3 tile(vec2 uv) {
	return textureGrad(grain, fract(uv), dFdx(uv), dFdy(uv)).rgb;
}

float stripe(float d, float half_width) {
	float w = max(fwidth(d), 0.002);
	return 1.0 - smoothstep(half_width - w * 0.5, half_width + w, abs(d));
}

void fragment() {
	vec3 fine = tile(at * 0.42);
	vec3 wide = tile(at * 0.11 + 0.37);
	float near = 1.0 - smoothstep(0.01, 0.06, fwidth(at.y));
	float patches = mix(0.72, 1.12, wide.g);
	float fibre = mix(1.0, mix(0.5, 1.5, fine.r), 0.5 + 0.5 * near);
	vec3 c = turf * patches * fibre;
	// Single grains of sand catch the light close to the camera.
	float sand = smoothstep(0.80, 0.92, tile(at * 1.7 + 0.11).b);
	c = mix(c, vec3(0.42, 0.52, 0.56), sand * 0.35 * near);
	// Service lines, and the centre line that runs 20 cm past them.
	float l = stripe(abs(at.y) - 6.95, 0.025);
	l = max(l, stripe(at.x, 0.025) * step(abs(at.y), 7.15));
	c = mix(c, line * mix(0.86, 1.04, fine.r), l * 0.94);
	ALBEDO = c;
	ROUGHNESS = 0.92;
	SPECULAR = 0.25;
}
