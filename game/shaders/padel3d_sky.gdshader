shader_type sky;
// A golden evening: three colours by height, a soft sun with its glow, and thin lit cloud bands.
uniform vec3 top : source_color = vec3(0.5, 0.44, 0.5);
uniform vec3 middle : source_color = vec3(0.93, 0.56, 0.27);
uniform vec3 low : source_color = vec3(0.97, 0.56, 0.24);
uniform vec3 sun_color : source_color = vec3(1.0, 0.9, 0.72);
uniform vec3 sun_at = vec3(-0.25, 0.2, -1.0);
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;

void sky() {
	float h = clamp(EYEDIR.y, -0.1, 1.0);
	vec3 c = mix(low, middle, smoothstep(0.0, 0.16, h));
	c = mix(c, top, smoothstep(0.12, 0.6, h));
	float s = max(dot(EYEDIR, normalize(sun_at)), 0.0);
	float turn = atan(EYEDIR.x, -EYEDIR.z) / 6.2831853;
	float n = texture(noise, vec2(turn * 2.0, h * 3.2)).g * 0.65 + texture(noise, vec2(turn * 5.0 + 0.3, h * 11.0)).r * 0.35;
	float cloud = smoothstep(0.5, 0.78, n) * smoothstep(0.02, 0.14, h) * (1.0 - smoothstep(0.5, 0.9, h));
	c = mix(c, mix(top * 1.05, sun_color, 0.35 + 0.5 * pow(s, 6.0)), cloud * 0.5);
	c += sun_color * (pow(s, 12.0) * 0.16 + pow(s, 90.0) * 0.3);
	c = mix(c, sun_color * 1.5, smoothstep(0.9991, 0.9995, s));
	COLOR = c;
}
