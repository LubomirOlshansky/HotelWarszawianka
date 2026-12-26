shader_type spatial;
#include "res://shaders/common.gdshaderinc"
render_mode unshaded, fog_disabled, cull_disabled;

// Branches share the hull's wave function. Only the opaque sheet uses the bank profile.
uniform float clock;
uniform vec4 chop;
uniform vec4 cross_chop;
uniform vec4 crest;
uniform vec4 tub;
uniform vec4 crest_a;
uniform vec4 crest_b;
uniform vec4 crest_c;
uniform vec4 wake;
uniform float wake_gain;
global uniform vec3 sky_colour;
uniform sampler2D bank_profile : filter_linear, repeat_disable;
uniform vec4 bank_frame;
uniform vec4 bank_span;
uniform vec4 churn_a;
uniform vec4 churn_b;
uniform vec2 churn_radii;
uniform vec3 near_water : source_color = vec3(0.247, 0.455, 0.533);
uniform vec3 far_water : source_color = vec3(0.435, 0.639, 0.710);
uniform vec3 white_foam : source_color = vec3(0.94, 0.98, 0.98);
uniform vec3 green_foam : source_color = vec3(0.71, 0.85, 0.79);
uniform bool ribbons = false;
uniform bool floats = false;
uniform vec4 touch;

varying vec2 xz;
varying vec3 surface_view;
varying float white_water;
varying float bank_distance;
varying float water_height;

float ridge(vec2 p, vec4 mark) {
	vec2 d = p - mark.xy;
	return max(0.0, 1.0 - abs(dot(d, mark.zw)) / crest.y)
		* max(0.0, 1.0 - abs(dot(d, vec2(-mark.w, mark.z))) / crest.z);
}

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	xz = p.xz;
	if (!floats && !ribbons) {
		vec2 local = xz - bank_frame.xy;
		vec2 across = vec2(-bank_frame.w, bank_frame.z);
		float u = (dot(local, bank_frame.zw) - bank_span.x) * bank_span.y + bank_span.z;
		vec4 encoded = textureLod(bank_profile, vec2(u, 0.5), 0.0);
		vec2 weights = vec2(65280.0, 255.0) * (640.0 / 65535.0);
		vec2 banks = vec2(dot(encoded.rg, weights), dot(encoded.ba, weights)) - 128.0;
		float cross_river = dot(local, across);
		float moved = clamp(cross_river, banks.x - 0.48, banks.y + 0.25) - cross_river;
		VERTEX.x -= moved;
		xz += across * moved;
		bank_distance = cross_river + moved - banks.x;
	}
	vec2 d = xz - wake.xy;
	float tub_wake = max(0.0, 1.0 - abs(-dot(d, wake.zw) - tub.y) / tub.y)
		* max(0.0, 1.0 - abs(dot(d, vec2(-wake.w, wake.z))) / tub.z) * wake_gain;
	float crest_height = max(ridge(xz, crest_a), max(ridge(xz, crest_b), ridge(xz, crest_c)));
	float ripple = chop.x + chop.y + 0.001 + sin(dot(xz, vec2(chop.z, cross_chop.x)) + clock * cross_chop.z) * chop.x
		+ sin(dot(xz, vec2(cross_chop.y, chop.w)) + clock * cross_chop.w) * chop.y;
	float lift = ripple + crest_height * crest.x + tub_wake * tub.x;
	VERTEX.y += lift * (floats ? step(0.5, UV.y) : 1.0);
	if (floats && UV.y > 0.5) {
		vec2 away = xz - touch.xy;
		float bend = max(0.0, 1.0 - length(away) / 6.0) * touch.z;
		VERTEX.xz += away * bend * 0.19;
		VERTEX.y -= bend * 0.20;
	}
	white_water = max(crest_height, tub_wake);
	water_height = p.y + lift;
	surface_view = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float churn(vec2 p, vec4 mark, float radius) {
	vec2 d = p - mark.xy;
	float side = dot(d, vec2(-mark.w, mark.z));
	float r = length(d);
	return smoothstep(radius + 5.8, radius + 8.9, r) * (1.0 - smoothstep(radius + 20.0, radius + 26.0, r))
		* smoothstep(-5.0, 3.0, side);
}

void fragment() {
	if (floats || ribbons) {
		// Foam ribbon tops follow the sheet. The model colours are already in COLOR.
		ALBEDO = OUTPUT_IS_SRGB ? COLOR.rgb : srgb_to_linear(COLOR.rgb);
	} else {
		vec3 face = normalize(cross(dFdx(surface_view), dFdy(surface_view)));
		vec3 up_view = VIEW_MATRIX[1].xyz;
		face *= sign(dot(face, up_view));
		vec3 sparkle_dir = (VIEW_MATRIX * vec4(0.78, 0.0, -0.62, 0.0)).xyz;
		float depth = length(surface_view);
		float near = 1.0 - smoothstep(62.0, 104.0, depth);
		float slope = clamp(dot(face, sparkle_dir) * 5.2, -0.56, 0.59);
		vec3 body = mix(near_water, far_water, smoothstep(22.0, 205.0, depth));
		body *= 1.0 + slope * near;

		vec2 flow = vec2(dot(xz, bank_frame.zw), dot(xz, vec2(-bank_frame.w, bank_frame.z)));
		float across = flow.y * 1.65;
		float row = floor(across);
		float slide = fract(row * 0.61803);
		float streak = fract((flow.x + clock * (4.3 + slide * 1.7)) * 0.22 + slide);
		float glint = step(0.64, slide) * smoothstep(0.18, 0.35, streak) * (1.0 - smoothstep(0.67, 0.95, streak))
			* (1.0 - smoothstep(0.05, 0.22, abs(fract(across) - 0.5)));
		float fleck = step(0.88, slide) * step(0.46, streak) * (1.0 - step(0.53, streak)) * glint;
		body = mix(body, far_water, (0.34 * glint + 0.28 * fleck) * near);
		float grazing = 1.0 - smoothstep(0.014, 0.055, abs(CAMERA_POSITION_WORLD.y - water_height) / max(depth, 0.1));
		body = mix(body, min(sky_colour, far_water), grazing * 0.20);

		float breaker = sin(flow.x * 2.1 + flow.y * 2.9 + clock * 3.3) * sin(flow.y * 4.2 - flow.x * 0.63 - clock * 2.0);
		float rough = max(churn(xz, churn_a, churn_radii.x), churn(xz, churn_b, churn_radii.y));
		float broken = rough * smoothstep(0.04, 0.75, breaker) * 0.88;
		float wall = (1.0 - smoothstep(0.08, 1.5, bank_distance)) * (0.52 + 0.46 * breaker);
		float foam = max(max(wall, fleck * 0.15 * near), smoothstep(0.51, 0.84, white_water + 0.12 * breaker));
		ALBEDO = mix(mix(body, green_foam, broken), white_foam, foam);
	}
}
