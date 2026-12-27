shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
varying vec3 wp;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float sdbox(vec2 p, vec2 c, vec2 h) { vec2 d = abs(p - c) - h; return max(d.x, d.y); }
float band(float d, float w) { return 1.0 - smoothstep(w, w + 0.025, abs(d)); }
float tennis(vec2 q) {
	vec2 a = abs(q);
	float m = band(a.y - 11.885, 0.035) * step(a.x, 5.52);
	m = max(m, band(a.x - 5.485, 0.035) * step(a.y, 11.92));
	m = max(m, band(a.x - 4.115, 0.035) * step(a.y, 11.92));
	m = max(m, band(a.y - 6.4, 0.035) * step(a.x, 4.15));
	m = max(m, band(a.x, 0.035) * step(a.y, 6.43));
	return m;
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (wp.z > 33.5) discard;
	vec2 p = wp.xz;
	float dist = length(wp - CAMERA_POSITION_WORLD);
	vec3 n1 = texture(noise, p * 0.04).rgb;
	vec3 n2 = texture(noise, p * 0.37).rgb;
	vec3 n3 = texture(noise, p * 1.9).rgb;
	vec3 col = mix(vec3(0.04, 0.07, 0.012), vec3(0.09, 0.14, 0.025), n1.g) * (0.7 + 0.6 * n3.r);
	float mowing = sin(dot(p, vec2(0.35, 1.15)) + (n1.g - 0.5) * 0.4);
	col *= 1.0 + 0.05 * (2.0 * n1.b - 1.0) + 0.04 * mowing;
	col = mix(col, vec3(0.15, 0.12, 0.035), smoothstep(0.62, 0.9, n1.r) * 0.2);
	float path = (1.0 - smoothstep(0.5, 0.6, abs(p.y + 20.4))) * (1.0 - smoothstep(30.0, 32.0, abs(p.x)));
	col = mix(col, vec3(0.36, 0.28, 0.19) * (0.85 + 0.3 * n3.g), path);
	float paved = 1.0 - smoothstep(-0.05, 0.05, sdbox(p, vec2(1.0, 0.0), vec2(25.0, 13.6)));
	vec2 slab = vec2(2.4, 1.6);
	vec2 q = p / slab;
	float row = floor(q.y);
	q.x += 0.5 * mod(row, 2.0);
	vec2 id = vec2(floor(q.x), row);
	vec2 f = fract(q) * slab;
	float e = min(min(f.x, slab.x - f.x), min(f.y, slab.y - f.y));
	float joint = 1.0 - smoothstep(0.007, 0.011 + 1.4 * fwidth(e), e);
	joint *= 1.0 - 0.6 * smoothstep(25.0, 60.0, dist);
	float h = hash(id);
	vec3 pave = mix(vec3(0.55, 0.47, 0.37), vec3(0.65, 0.56, 0.44), h);
	pave *= 0.84 + 0.28 * n1.g + 0.14 * (n2.r - 0.5);
	pave *= 1.0 - 0.2 * smoothstep(0.55, 0.8, n2.g);
	pave *= 1.0 - 0.1 * (1.0 - smoothstep(0.0, 0.14, e));
	pave *= 0.95 + 0.1 * n3.b;
	pave = mix(pave, vec3(0.13, 0.12, 0.11), joint);
	col = mix(col, pave, paved);
	float aa = 0.02;
	float in2 = 1.0 - smoothstep(-0.02, 0.02, sdbox(p, vec2(19.0, 0.0), vec2(5.0, 10.0)));
	vec2 c2 = p - vec2(19.0, 0.0);
	vec3 blue = vec3(0.012, 0.075, 0.2) * (0.88 + 0.24 * n3.r);
	float l2 = band(sdbox(p, vec2(19.0, 0.0), vec2(4.97, 9.97)), 0.03);
	l2 = max(l2, band(abs(c2.y) - 6.95, 0.03) * step(abs(c2.x), 5.0));
	l2 = max(l2, band(c2.x, 0.03) * step(abs(c2.y), 6.95));
	blue = mix(blue, vec3(0.8), l2);
	col = mix(col, blue, in2);
	float clay = 1.0 - smoothstep(-0.05, 0.05, sdbox(p, vec2(39.5, 0.0), vec2(14.0, 15.5)));
	vec3 cl = vec3(0.34, 0.11, 0.05) * (0.82 + 0.3 * n1.g + 0.18 * n3.g) ;
	cl *= 1.0 + 0.1 * sin(p.x * 3.0 + n2.r * 4.0);
	float tl = max(tennis(p - vec2(32.5, 0.0)), tennis(p - vec2(46.5, 0.0)));
	cl = mix(cl, vec3(0.75, 0.73, 0.68), tl);
	col = mix(col, cl, clay);
	col = mix(col, vec3(0.5, 0.26, 0.11), smoothstep(40.0, 260.0, dist) * 0.3);
	ALBEDO = col;
	ROUGHNESS = 0.95;
}
