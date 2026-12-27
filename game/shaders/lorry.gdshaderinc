// Long-haul lorries (lorries.gd, lorry_model.gd): one instance of the buses' MultiMesh, its origin at
// the hitch, facing as the tractor. Its paint channels carry more than paint: red + 2 x the step of
// the trailer's turn, green + 2 x the look (cab + 3 x trailer + 12 x cab paint), blue + 2 x the
// livery (fleet_looks.gd LORRY_LIVERIES after the couriers').
const int LORRY_LIVERY = 6;
const float LORRY_REAR = 12.0;
// A vertex tag, -(40 + 16 x role + a bit for each cab or trailer that has the part).
const int LORRY_PART = 0;
const int LORRY_ACCENT = 1;
const int LORRY_NAME = 2;
const int LORRY_CAB_PART = 3;
const int LORRY_CAB_PAINT = 4;
const int LORRY_CAB_ACCENT = 5;

bool lorry_is_cab_role(int role) {
	return role >= LORRY_CAB_PART;
}

// Takes the look out of the paint.
int lorry_look(inout vec3 paint) {
	vec2 packed = floor(paint.rg * 0.5);
	paint.rg -= packed * 2.0;
	return int(packed.y);
}

int lorry_cab(int look) {
	return look % 3;
}

int lorry_trailer(int look) {
	return (look / 3) % 4;
}

// The tractor's frame and rear wheels reach behind the hitch, under the trailer's floor.
bool lorry_on_trailer(vec3 v) {
	return v.z > 1.3 || (v.y > 1.04 && v.z > -1.95);
}

mat2 lorry_fold(float red) {
	float a = (floor(red * 0.5) / 8191.0 - 0.5) * PI;
	float s = sin(a);
	float c = cos(a);
	return mat2(vec2(c, -s), vec2(s, c));
}

// A name plate's place in the text, 64 x 11 pixels, read from outside.
vec2 lorry_name_at(vec3 v, int trailer) {
	float px = trailer == 3 ? 0.15 : 0.16;
	float mid = trailer == 3 ? 2.4 : 2.72;
	return vec2(0.5 - sign(v.x) * (v.z - 5.2) / (64.0 * px), 0.5 - (v.y - mid) / (11.0 * px));
}
