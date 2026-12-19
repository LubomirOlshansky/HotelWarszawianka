shader_type spatial;
// Everything painted by vertex colour (venue buildings, furniture, frames): rgb is the paint, alpha
// how much it glows by itself, so one material draws a whole venue.
render_mode diffuse_lambert, specular_schlick_ggx;

uniform float rough = 0.8;
uniform float glow = 2.2;

void fragment() {
	vec3 c = COLOR.rgb;
	ALBEDO = c;
	EMISSION = c * COLOR.a * glow;
	ROUGHNESS = rough;
	SPECULAR = 0.3;
}

void vertex() {
	COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, vec3(lessThan(COLOR.rgb, vec3(0.04045))));
}
