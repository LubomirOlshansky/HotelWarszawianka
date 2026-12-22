shader_type spatial;
render_mode unshaded, blend_premul_alpha, fog_disabled, depth_test_disabled, depth_draw_never, cull_disabled;
// A light low mist for the Młotek reel and any other shot (promo_mist.gd): one full-screen quad after the post
// pass. The mist is thickest on the ground and thins out upwards, so the towers stand out of it; it
// drifts slowly and takes its colour from the lights around it (the picture's own small mip levels),
// so a lit window gets a soft halo and a dark city only a faint blue one. The blocks behind the tower
// stand deeper in it, which cuts the tower's outline free. No beams.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float amount = 1.0;
// World height the mist lies on, and over how many metres it thins out.
uniform float ground = 0.0;
// The subject's foot: what lies behind it, seen from the camera, sinks into the haze by `back`.
uniform vec3 subject = vec3(0.0);
uniform float back = 1.0;
uniform float depth_m = 7.0;
// 0..1 through the loop, and how far the city's lamps are up.
uniform float phase = 0.0;
uniform float city = 1.0;
// Linear colours: the mist by moonlight, and what the city's lamps add to it.
uniform vec3 moonlit = vec3(0.020, 0.030, 0.062);
uniform vec3 lamplit = vec3(0.062, 0.050, 0.058);
// How much of the light around a pixel hangs in the mist over it.
uniform float halo = 0.8;
// The same light over clear air, and the picture height the halo's width was judged at.
uniform float veil_gain = 0.18;
uniform float judged_px = 720.0;
// One big lamp up in the mist (a tower's lit head): its place, its light there and how far it reaches.
uniform vec3 lamp_at = vec3(0.0);
uniform vec3 lamp = vec3(0.0);
uniform float lamp_reach = 17.0;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

// Two copies of the drift half a loop apart, each faded out where it jumps back: it never restarts.
float wisps(vec2 p) {
	float a = fract(phase);
	float b = fract(phase + 0.5);
	vec2 way = vec2(0.10, -0.04);
	float na = texture(noise_tex, p + way * a).r;
	float nb = texture(noise_tex, p + way * b + 0.37).r;
	float w = smoothstep(0.0, 1.0, 1.0 - abs(a * 2.0 - 1.0));
	// Two half-strength copies are flatter than one: give half of the lost contrast back.
	float gain = mix(1.0, inversesqrt(w * w + (1.0 - w) * (1.0 - w)), 0.5);
	return clamp(0.5 + (mix(nb, na, w) - 0.5) * gain, 0.0, 1.0);
}

void fragment() {
	float d = texture(depth_tex, SCREEN_UV).r;
	float surface = d > 0.0 ? 1.0 : 0.0;   // the sky keeps the post pass's gradient
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, max(d, 0.00001), 1.0);
	vec3 at = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz;
	float h = max(at.y - ground, -4.0);
	// The wisps lie on the ground plane where the pixel is ground, and slide up a wall with it.
	float n = wisps(vec2(at.x + at.y, at.z - at.y) / 190.0) * 0.65 + wisps(vec2(at.x - at.y, at.z + at.y) / 71.0) * 0.35;
	float low = exp(-max(h, 0.0) / depth_m) * smoothstep(0.20, 0.75, n);
	float behind = smoothstep(12.0, 170.0, dot(at - subject, -INV_VIEW_MATRIX[2].xyz));
	float far = back * behind * mix(0.30, 0.55, n) * exp(-max(h - 10.0, 0.0) / 60.0);
	float body = (1.0 - (1.0 - clamp(low * 0.72, 0.0, 0.85)) * (1.0 - far)) * amount;
	body = min(body, 0.88);
	body *= surface;
	vec2 res = vec2(textureSize(screen_tex, 0));
	float lod = log2(min(res.x, res.y) / judged_px);
	vec3 around = textureLod(screen_tex, SCREEN_UV, 4.0 + lod).rgb * 0.45
			+ textureLod(screen_tex, SCREEN_UV, 5.5 + lod).rgb * 0.35 + textureLod(screen_tex, SCREEN_UV, 7.0 + lod).rgb * 0.2;
	// A thin veil of the same light hangs over everything: the halo round a lit window.
	float veil = veil_gain * min(amount, 1.5) * surface;
	vec3 to_lamp = at - lamp_at;
	to_lamp -= INV_VIEW_MATRIX[2].xyz * dot(to_lamp, INV_VIEW_MATRIX[2].xyz);
	vec3 glow = lamp * exp(-length(to_lamp) / lamp_reach) * min(amount, 1.5) * surface;
	ALBEDO = (moonlit + lamplit * city + around * halo) * body + around * veil * (1.0 - body)
			+ glow * (0.05 + 0.30 * body);
	ALPHA = body;
}
