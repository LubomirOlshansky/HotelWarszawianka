shader_type spatial;
render_mode unshaded;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform vec3 horizon : source_color = vec3(0.93, 0.74, 0.46);
uniform vec3 deep : source_color = vec3(0.05, 0.15, 0.27);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	// Seen this low the river is mostly sky: pale gold far off, slate blue nearer, with long thin
	// ripples that shrink with distance so they never read as slabs.
	float away = clamp((wp.z - 33.5) / 285.0, 0.0, 1.0);
	float fade = 1.0 - smoothstep(0.1, 0.7, away);
	float w1 = texture(noise, vec2(wp.x * 0.012 + TIME * 0.003, wp.z * 0.09)).g;
	float w2 = texture(noise, vec2(wp.x * 0.05 - TIME * 0.006, wp.z * 0.5)).r;
	float rip = mix(0.5, w1 * 0.55 + w2 * 0.45, 0.3 + 0.7 * fade);
	vec3 c = mix(vec3(0.2, 0.22, 0.27), horizon * 0.8, smoothstep(0.0, 0.55, away) * 0.8 + 0.12 + (rip - 0.5) * 0.7);
	c = mix(c, vec3(0.1, 0.12, 0.08), smoothstep(0.86, 1.0, away) * 0.75);
	c += vec3(1.0, 0.8, 0.5) * smoothstep(0.62, 0.8, rip) * 0.5 * fade;
	float bank_distance = wp.z - 33.5;
	float shore = 1.0 - smoothstep(0.6, 2.6, bank_distance + (w1 - 0.5) * 0.7);
	c *= 1.0 - 0.32 * shore;
	float band_wave = bank_distance + (w2 - 0.5) * 1.8;
	float bands = (1.0 - smoothstep(1.0, 3.8, abs(band_wave - 7.0)));
	bands += (1.0 - smoothstep(1.4, 5.2, abs(band_wave - 18.0))) * 0.75;
	bands += (1.0 - smoothstep(2.2, 7.0, abs(band_wave - 36.0))) * 0.5;
	c += vec3(0.032, 0.038, 0.04) * bands * (0.55 + w1);
	ALBEDO = c;
}
