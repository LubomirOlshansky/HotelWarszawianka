// A unit normal packed by models.gd _pack_normal(): octahedral, 12 bits a coordinate.
vec3 unpack_normal(float f) {
	float hi = floor(f / 4096.0);
	vec2 e = vec2(hi, f - hi * 4096.0) / 4095.0 * 2.0 - 1.0;
	vec3 n = vec3(e, 1.0 - abs(e.x) - abs(e.y));
	if (n.z < 0.0) {
		n.xy = (1.0 - abs(n.yx)) * vec2(n.x >= 0.0 ? 1.0 : -1.0, n.y >= 0.0 ? 1.0 : -1.0);
	}
	return normalize(n);
}

// models.gd PARKED_* tags and family() data, shared by map and placed parking.
bool parked_part(float part) {
	return part >= -36.0 && part <= -32.0;
}

void parked_shape(inout vec3 vertex, inout vec3 normal, int code, vec4 saloon, vec4 estate, vec4 crossover) {
	int outline = code / 4;
	if (outline > 0) {
		vec4 preset = outline == 1 ? saloon : (outline == 2 ? estate : crossover);
		vertex = preset.xyz;
		normal = unpack_normal(preset.w);
	}
}

vec3 parked_color(float part, float height, int code, vec3 body) {
	int finish = code % 4;
	if (part == -33.0 && finish >= 2) {
		return (finish == 2 ? vec3(36.0, 41.0, 52.0) : vec3(229.0, 226.0, 215.0)) / 255.0;
	}
	if (part == -34.0) {
		return vec3(91.0, 101.0, 115.0) / 255.0;
	}
	if (part == -35.0) {
		const vec3 hubs[4] = {vec3(146.0, 152.0, 158.0), vec3(83.0, 89.0, 97.0),
				vec3(203.0, 208.0, 210.0), vec3(104.0, 101.0, 95.0)};
		return mix(vec3(42.0, 42.0, 46.0), hubs[finish], smoothstep(0.12, 0.42, height)) / 255.0;
	}
	if (part == -36.0 && height < 0.5) {
		return (finish == 1 ? vec3(182.0, 190.0, 196.0) : vec3(52.0, 55.0, 60.0)) / 255.0;
	}
	return body;
}
