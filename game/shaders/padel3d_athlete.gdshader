shader_type spatial;
// One surface for a whole player: vertex colour is the paint (sRGB), its alpha the material number
// (0 knit, 1 skin, 2 hair, 3 leather, 4 eyes, 5 racket), as tools/split_padel3d_athletes.py writes it.
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D cloth : source_color, filter_linear_mipmap, repeat_enable;

const float ROUGH[6] = {0.83, 0.55, 0.78, 0.57, 0.36, 0.42};

varying flat int kind;

void vertex() {
	kind = int(COLOR.a * 5.0 + 0.5);
	COLOR.rgb = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), step(0.04045, COLOR.rgb));
}

void fragment() {
	ALBEDO = COLOR.rgb * texture(cloth, UV).rgb;
	ROUGHNESS = ROUGH[kind];
	SPECULAR = kind == 2 ? 0.12 : 0.4;  // strands are thinner than a pixel and would sparkle
}
