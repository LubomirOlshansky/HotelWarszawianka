shader_type spatial;
// A spectator (art/padel3d/crowd.glb): the vertex colour names the part, the person's own instance
// data dresses it. Instance colour is the top; custom data is (skin, hair, trousers, when they move).
render_mode diffuse_lambert, specular_disabled;

uniform float sway = 1.0;
// People away from the court lights sink into the stand's blue shade: 0 as they are, 1 only shade.
uniform float hush = 0.0;
uniform vec3 shade : source_color = vec3(0.16, 0.22, 0.36);

const vec3 SKIN[6] = {vec3(0.80, 0.55, 0.40), vec3(0.70, 0.43, 0.28), vec3(0.52, 0.29, 0.17), vec3(0.30, 0.15, 0.09), vec3(0.13, 0.065, 0.04), vec3(0.86, 0.63, 0.48)};
const vec3 HAIR[6] = {vec3(0.012, 0.009, 0.007), vec3(0.04, 0.02, 0.01), vec3(0.13, 0.065, 0.025), vec3(0.45, 0.28, 0.1), vec3(0.28, 0.27, 0.26), vec3(0.3, 0.07, 0.02)};
const vec3 LEGS[6] = {vec3(0.02, 0.025, 0.05), vec3(0.03, 0.06, 0.13), vec3(0.4, 0.31, 0.2), vec3(0.012, 0.012, 0.014), vec3(0.09, 0.14, 0.22), vec3(0.2, 0.17, 0.12)};

varying flat vec3 paint;

void vertex() {
	// COLOR arrives as part * top, so the part is read before the top colour is mixed in.
	int part = int(UV.x * 8.0 + 0.5);
	vec3 top = COLOR.rgb;
	int leg = int(INSTANCE_CUSTOM.z * 11.99);
	vec3 skin = SKIN[int(INSTANCE_CUSTOM.x * 5.99)];
	vec3 cloth = LEGS[leg % 6];
	if (part == 0) paint = skin;
	else if (part == 1) paint = HAIR[int(INSTANCE_CUSTOM.y * 5.99)];
	else if (part == 2) paint = top;
	else if (part == 3) paint = cloth;
	else if (part == 4) paint = mix(vec3(0.5), vec3(0.04), step(0.5, fract(INSTANCE_CUSTOM.w * 7.0)));
	else paint = leg < 8 ? cloth : skin;   // two in three wear long trousers
	paint *= UV.y;
	paint = mix(paint, shade * (0.35 + 0.9 * dot(paint, vec3(0.3, 0.5, 0.2))), hush);
	float t = TIME * (1.2 + INSTANCE_CUSTOM.w) + INSTANCE_CUSTOM.w * 40.0;
	VERTEX.xz += vec2(sin(t), cos(t * 0.7)) * 0.012 * sway * max(VERTEX.y, 0.0);
}

void fragment() {
	ALBEDO = paint;
	ROUGHNESS = 0.9;
}
