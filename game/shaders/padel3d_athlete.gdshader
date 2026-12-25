shader_type spatial;
// One surface for a whole player: vertex colour is the paint (sRGB), its alpha the material number
// (0 knit, 1 skin, 2 hair, 3 leather, 4 eyes, 5 racket), as tools/split_padel3d_athletes.py writes it.
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D cloth : source_color, filter_linear_mipmap, repeat_enable;

// The story's people are the same models in other clothes (cast.gd): shirt, trim, hair, skin.
uniform bool dyed = false;
uniform vec3 dye_from[4];
uniform vec3 dye_to[4];

const float ROUGH[6] = {0.83, 0.55, 0.78, 0.57, 0.36, 0.42};

varying flat int kind;

void vertex() {
	kind = int(COLOR.a * 5.0 + 0.5);
	COLOR.rgb = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), step(0.04045, COLOR.rgb));
	if (dyed) {
		int d = kind == 2 ? 2 : kind == 1 ? 3 : -1;
		if (kind == 0) {
			// By hue alone: a fold in shadow is still the shirt.
			vec3 hue = COLOR.rgb / max(max(COLOR.r, COLOR.g), max(COLOR.b, 0.001));
			vec3 shirt = dye_from[0] / max(dye_from[0].r, max(dye_from[0].g, dye_from[0].b));
			vec3 trim = dye_from[1] / max(dye_from[1].r, max(dye_from[1].g, dye_from[1].b));
			// A skirt is marked by its alpha (split_padel3d_athletes.py): it wears the second colour.
			d = COLOR.a < 0.05 && distance(hue, shirt) < distance(hue, trim) ? 0 : 1;
		}
		if (d >= 0) {
			float shade = dot(COLOR.rgb, vec3(0.333)) / dot(dye_from[d], vec3(0.333));
			COLOR.rgb = dye_to[d] * clamp(shade, 0.35, 1.6);
		}
	}
}

void fragment() {
	vec3 weave = texture(cloth, UV).rgb;
	if (dyed && kind == 0) {
		// Another person's shirt: the seams stay as a shade, the first owner's badge on back and sleeve goes.
		vec2 back = abs(UV - vec2(0.500, 0.082));
		vec2 sleeve = abs(UV - vec2(0.910, 0.142));
		bool badge = (back.x < 0.034 && back.y < 0.034) || (sleeve.x < 0.034 && sleeve.y < 0.034);
		weave = badge ? vec3(0.93) : vec3(dot(weave, vec3(0.333)));
	}
	ALBEDO = COLOR.rgb * weave;
	ROUGHNESS = ROUGH[kind];
	SPECULAR = kind == 2 ? 0.12 : 0.4;  // strands are thinner than a pixel and would sparkle
}
