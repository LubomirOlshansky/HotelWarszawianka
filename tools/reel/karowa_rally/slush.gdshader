shader_type spatial;
// The rally's road in snow (video only): wet asphalt, brown slush and pressed snow in long wheel tracks. UV = metres along and across
// the way (round the barrel: along the ring and out from it); COLOR.r = 1 in the middle, 0 at the ragged edge; COLOR.g = 1 on the ring round a barrel, where the slush stays between the tracks.
render_mode cull_disabled;
varying vec3 w;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec4 near = v; near.xyz *= 1.0 - 0.85 / max(length(v.xyz), 1.0);
	POSITION = PROJECTION_MATRIX * v;
	vec4 c = PROJECTION_MATRIX * near;
	POSITION.z = c.z / c.w * POSITION.w;
}
void fragment() {
	float edge = COLOR.r + (n2(w.xz * 0.9) - 0.5) * 0.45 + (n2(w.xz * 4.1) - 0.5) * 0.22;
	if (edge < 0.18) discard;
	float bend = (n2(vec2(UV.x * 0.05, 3.0)) - 0.5) * 1.6;
	float a = UV.y + bend;
	float tracks = n2(vec2(a * 2.6, UV.x * 0.07)) * 0.55 + n2(vec2(a * 6.5 + 9.0, UV.x * 0.13)) * 0.45;   // long wheel tracks
	float worn = n2(w.xz * 0.16 + 4.0) * 0.5 + n2(w.xz * 0.5) * 0.25;
	float k = tracks * 0.75 + worn * 0.42 + (1.0 - smoothstep(0.15, 0.62, COLOR.r)) * 0.5;
	k += COLOR.g * (0.12 + 0.14 * n2(w.xz * 0.9));
	float tread = step(0.5, fract(UV.x * 2.6)) * step(0.5, n2(vec2(a * 6.5 + 9.0, UV.x * 0.13))) * 0.05;
	k += tread;
	float slush = smoothstep(0.36, 0.46, k), snow = smoothstep(0.58, 0.68, k), deep = smoothstep(0.78, 0.82, k);
	vec3 c = mix(vec3(0.085, 0.082, 0.09), vec3(0.20, 0.175, 0.16), slush);
	c = mix(c, vec3(0.42, 0.39, 0.39), snow); c = mix(c, vec3(0.66, 0.66, 0.70), deep);
	ALBEDO = c * (0.94 + 0.12 * h2(floor(w.xz * 9.0)));
	ROUGHNESS = mix(0.32, 0.95, slush);
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);   // whichever way the strip is wound
	SPECULAR = mix(0.6, 0.3, slush);
}
