shader_type spatial;
// A spectator of boxes (padel3d/crowd.gd): UV.x names the part, UV.y its light, UV2 the joint that moves it
// and the height of the hips; the person's own instance data dresses it. Instance colour is the top; custom
// data is (skin, hair, trousers, when and how they move).
render_mode diffuse_lambert, specular_disabled;

// People away from the court lights sink into the stand's blue shade: 0 as they are, 1 only shade.
uniform float hush = 0.0;
uniform vec3 shade : source_color = vec3(0.16, 0.22, 0.36);
// Where the ball is: every head turns after it.
uniform vec3 ball = vec3(0.0, 1.0, 0.0);
// After a point: how many of them throw their arms up, and how high they jump.
uniform float joy = 0.0;

const vec3 SKIN[6] = {vec3(0.80, 0.55, 0.40), vec3(0.70, 0.43, 0.28), vec3(0.52, 0.29, 0.17), vec3(0.30, 0.15, 0.09), vec3(0.13, 0.065, 0.04), vec3(0.86, 0.63, 0.48)};
const vec3 HAIR[6] = {vec3(0.012, 0.009, 0.007), vec3(0.04, 0.02, 0.01), vec3(0.13, 0.065, 0.025), vec3(0.45, 0.28, 0.1), vec3(0.28, 0.27, 0.26), vec3(0.3, 0.07, 0.02)};
const vec3 LEGS[6] = {vec3(0.02, 0.025, 0.05), vec3(0.03, 0.06, 0.13), vec3(0.4, 0.31, 0.2), vec3(0.012, 0.012, 0.014), vec3(0.09, 0.14, 0.22), vec3(0.2, 0.17, 0.12)};
const float NECK = 0.55;
const float SHOULDER = 0.48;

varying flat vec3 paint;

void vertex() {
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
	else if (part == 6) paint = vec3(0.012);
	else paint = leg < 8 ? cloth : skin;   // two in three wear long trousers
	paint *= UV.y;
	paint = mix(paint, shade * (0.35 + 0.9 * dot(paint, vec3(0.3, 0.5, 0.2))), hush);

	float who = INSTANCE_CUSTOM.w;
	int joint = int(UV2.x + 0.5);
	float t = TIME * (1.2 + who) + who * 40.0;
	// Up with the arms: not all at once, and a few never.
	float up = smoothstep(0.0, 0.25, joy - 0.8 * fract(who * 13.0));
	float hop = up * abs(sin(TIME * (7.0 + 2.0 * who) + who * 9.0));
	if (joint == 1) {
		vec3 to = transpose(mat3(MODEL_MATRIX)) * (ball - MODEL_MATRIX[3].xyz);
		float yaw = clamp(atan(to.x, max(to.z, 0.05)), -1.1, 1.1) * (0.75 + 0.25 * fract(who * 5.0));
		float c = cos(yaw);
		float s = sin(yaw);
		mat2 turn = mat2(vec2(c, -s), vec2(s, c));
		VERTEX.xz = turn * VERTEX.xz;
		NORMAL.xz = turn * NORMAL.xz;
	} else if (joint > 1) {
		float side = joint == 2 ? -1.0 : 1.0;
		// Hands on the knees or by the side, or a clap now and then.
		bool claps = fract(who * 3.0) < 0.3;
		float lift = UV2.y > 0.0 ? 0.25 : 0.95;
		float in_ = 0.0;
		if (claps) {
			lift = mix(lift, 1.35, 0.9);
			in_ = 0.30 + 0.16 * sin(TIME * 11.0 + who * 30.0);
		}
		lift = mix(lift, 2.75 + 0.25 * sin(TIME * 9.0 + who * 20.0 + side), up);
		in_ = mix(in_, -0.18, up);
		vec3 pivot = vec3(0.255 * side, UV2.y + SHOULDER, 0.0);
		vec3 p = VERTEX - pivot;
		mat3 raise = mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(lift), -sin(lift)), vec3(0.0, sin(lift), cos(lift)));
		float a = in_ * side;
		mat3 close = mat3(vec3(cos(a), 0.0, sin(a)), vec3(0.0, 1.0, 0.0), vec3(-sin(a), 0.0, cos(a)));
		mat3 all = close * raise;
		VERTEX = pivot + all * p;
		NORMAL = all * NORMAL;
	}
	VERTEX.xz += vec2(sin(t), cos(t * 0.7)) * 0.014 * max(VERTEX.y - UV2.y, 0.0);
	VERTEX.y += hop * 0.13;
}

void fragment() {
	ALBEDO = paint;
	ROUGHNESS = 0.9;
}
