shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;
// A soft spot of light for the Młotek reel's parked cars (promo_reel_mlotek.gd): a car's hazard lamp
// (INSTANCE_CUSTOM.x 1: turned to the camera) or its pool on the asphalt (0: lies as it is placed).
// `level` is how far the row's lamps are up.

uniform float level = 0.0;
varying flat vec4 tint;

void vertex() {
	tint = COLOR;
	if (INSTANCE_CUSTOM.x > 0.5) {
		float size = length(MODEL_MATRIX[0].xyz);
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * size, INV_VIEW_MATRIX[1] * size, INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	}
}

void fragment() {
	float d = clamp(1.0 - length(UV * 2.0 - 1.0), 0.0, 1.0);
	ALBEDO = tint.rgb * level * d * d;
	ALPHA = 1.0;
}
