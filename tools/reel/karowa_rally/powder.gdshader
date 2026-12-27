shader_type spatial;
// Snow powder behind a car (video only): a round, soft-edged puff that always faces the lens; INSTANCE_ID gives each its own thickness.
render_mode cull_disabled, depth_draw_never, shadows_disabled;
varying float thin;
void vertex() {
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]);
	thin = 0.5 + 0.5 * fract(sin(float(INSTANCE_ID) * 12.9898) * 43758.5453);
}
void fragment() {
	float d = length(UV - 0.5) * 2.0;
	ALBEDO = vec3(0.72, 0.74, 0.80); ROUGHNESS = 1.0; SPECULAR = 0.0;
	NORMAL = normalize(vec3((UV.x - 0.5), (0.5 - UV.y) + 0.35, 0.8));
	ALPHA = pow(clamp(1.0 - d, 0.0, 1.0), 1.4) * 0.085 * thin;
}
