shader_type spatial;
// Leaves on cut-out cards. The vertex colour is the leaf's paint, its alpha where on the crown the
// card sits (0 inside, 1 outside); light that comes through from behind is warm.
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;

uniform sampler2D cluster : filter_linear_mipmap, repeat_disable;
uniform vec3 through : source_color = vec3(0.75, 0.62, 0.18);
uniform float wind = 0.035;

void vertex() {
	COLOR.rgb = pow(COLOR.rgb, vec3(2.2));
	float t = TIME * 1.1 + VERTEX.x * 0.6 + VERTEX.z * 0.5;
	VERTEX += vec3(sin(t), 0.3 * sin(t * 1.7), cos(t * 0.8)) * wind * COLOR.a;
}

void fragment() {
	vec4 leaf = texture(cluster, UV);
	ALPHA = leaf.a;
	ALPHA_SCISSOR_THRESHOLD = 0.42;
	ALBEDO = COLOR.rgb * (0.35 + 1.3 * leaf.r) * mix(0.45, 1.1, COLOR.a);
	// Every card takes the light of the crown it belongs to, whichever way it faces.
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	BACKLIGHT = COLOR.rgb * through * 1.6 * leaf.r;
	ROUGHNESS = 0.9;
}
