shader_type spatial;
// The light a shop, a lobby or a metro canopy throws on the pavement and the road, for reel takes only
// (film_street.gd): one flat card a light, added over the finished ground. COLOR is the light's colour times
// its strength; UV.y runs from the wall (0) out to the street (1), so the light is strongest at the glass.
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;

global uniform float lights_on;
// The ground pulls its layers up to a metre towards the lens (ground.gdshader): the card has to clear that.
uniform float lift = 0.9;

void vertex() {
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float far = length(view.xyz);
	view.xyz *= max(far - lift, 0.1) / max(far, 0.1);
	POSITION = PROJECTION_MATRIX * view;
}

void fragment() {
	float side = smoothstep(0.0, 0.3, UV.x) * smoothstep(1.0, 0.7, UV.x);
	float out_from = pow(1.0 - UV.y, 1.6) * smoothstep(0.0, 0.03, UV.y);
	ALBEDO = COLOR.rgb * side * out_from * lights_on;
}
