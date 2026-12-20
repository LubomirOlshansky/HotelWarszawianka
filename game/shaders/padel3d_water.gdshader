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
	ALBEDO = c;
}
