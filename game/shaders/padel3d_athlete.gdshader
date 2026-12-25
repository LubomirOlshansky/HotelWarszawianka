shader_type spatial;
// One surface for a whole player of blocks (cube_cast.gd): vertex colour is the paint (sRGB), its alpha the
// material number (0 knit, 1 skin, 2 hair, 3 leather, 4 eyes, 5 racket), UV.x the part of the face.
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_lambert, specular_schlick_ggx;

// Which eyes, mouth and brows show (cube_cast.gd's numbers): the others shrink to a point.
uniform int eyes = 1;
uniform int mouth = 4;
uniform int brows = 7;

const float ROUGH[6] = {0.83, 0.6, 0.78, 0.57, 0.36, 0.42};

varying flat int kind;

void vertex() {
	kind = int(COLOR.a * 5.0 + 0.5);
	COLOR.rgb = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), step(0.04045, COLOR.rgb));
	int part = int(UV.x + 0.5);
	if (part > 0 && part != eyes && part != mouth && part != brows) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = ROUGH[kind];
	SPECULAR = kind == 5 || kind == 4 ? 0.4 : 0.15;
}
