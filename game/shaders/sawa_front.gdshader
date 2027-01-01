shader_type spatial;
render_mode depth_draw_never, shadows_disabled;

// One surface for the two pictures and the clear glazing. The printed sheets follow the
// street adverts' lighting, and the clear panes use the city's sky and day/night globals.
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"
#include "res://shaders/ghost.gdshaderinc"

uniform sampler2D posters : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float ghost_keep = 0.0;
varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	bool printed = COLOR.a < 0.01;
	vec3 c = srgb_to_linear(COLOR.rgb);
	float grazing = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 3.0);
	if (printed) {
		c = texture(posters, UV).rgb;
		EMISSION = c * 0.6 * lights_on;
	} else {
		c = mix(c, srgb_to_linear(sky_colour), 0.18 + grazing * 0.22);
		EMISSION = c * (0.08 * daylight + 0.04 * lights_on);
	}
	ALBEDO = c;
	ROUGHNESS = printed ? 0.88 : 0.2;
	SPECULAR = printed ? 0.2 : 0.35;
	float ghost = ghost_fade(VERTEX.xy, world_pos.xz) * (1.0 - ghost_keep);
	float opacity = printed ? 1.0 : COLOR.a + 0.25 * grazing * mix(0.3, 1.0, daylight);
	ALPHA = opacity * (1.0 - ghost);
}
