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
uniform vec3 bank_span;
uniform sampler2D bank_height : filter_linear, repeat_disable;
uniform vec4 height_uv;
uniform sampler2D shore_mask : filter_linear, repeat_disable;
uniform vec4 shore_uv;
uniform vec4 churn_a;
uniform vec4 churn_b;
uniform vec2 churn_radii;
uniform vec3 near_water : source_color = vec3(0.247, 0.455, 0.533);
uniform vec3 far_water : source_color = vec3(0.435, 0.639, 0.710);
uniform vec3 green_foam : source_color = vec3(0.71, 0.85, 0.79);
uniform vec3 crest_teal : source_color = vec3(0.42, 0.68, 0.69);
uniform bool ribbons = false;
uniform bool floats = false;
uniform vec4 touch;

varying vec2 xz;
varying vec3 surface_view;
varying float crest_wave;
varying float bank_lift;
varying vec3 bank_cell;
varying float water_height;

float ridge(vec2 p, vec4 mark) {
	vec2 d = p - mark.xy;
	return max(0.0, 1.0 - abs(dot(d, mark.zw)) / crest.y)
		* max(0.0, 1.0 - abs(dot(d, vec2(-mark.w, mark.z))) / crest.z);
}

void vertex() {
	xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	float wave_gain = 1.0;
	if (!floats && !ribbons) {
		vec2 local = xz - bank_frame.xy;
		vec2 across = vec2(-bank_frame.w, bank_frame.z);
		float row = dot(local, bank_frame.zw);
		float u = (row - bank_span.x) * bank_span.y + bank_span.z;
		vec4 encoded = textureLod(bank_profile, vec2(u, 0.25), 0.0);
		vec4 encoded_boom = textureLod(bank_profile, vec2(u, 0.75), 0.0);
		vec2 weights = vec2(65280.0, 255.0) / 65535.0;
		vec2 banks = vec2(dot(encoded.rg, weights), dot(encoded.ba, weights)) * 640.0 - 128.0;
		vec2 lane_cut = vec2(dot(encoded_boom.rg, weights), dot(encoded_boom.ba, weights)) * 640.0 - 128.0;
		float wall = banks.x - 0.48;
		float toe = max(lane_cut.x - 0.85, banks.x);
		float inner_shore = min(banks.x + 12.0, toe);
		float column = VERTEX.x;
		float cross_river = mix(wall, banks.x, clamp(column, 0.0, 1.0));
		cross_river += (inner_shore - banks.x) * clamp((column - 1.0) / 5.0, 0.0, 1.0);
		cross_river += (toe - inner_shore) * clamp((column - 6.0) / 7.0, 0.0, 1.0);
		cross_river += (lane_cut.x - toe) * clamp(column - 13.0, 0.0, 1.0);
		cross_river += (lane_cut.y - lane_cut.x) * clamp((column - 14.0) / 60.0, 0.0, 1.0);
		cross_river += (banks.y + 0.25 - lane_cut.y) * clamp((column - 74.0) / 22.0, 0.0, 1.0);
		VERTEX.x = -cross_river;
		xz = bank_frame.xy + row * bank_frame.zw + cross_river * across;
		bank_cell = vec3(cross_river, row, column);

		float shore = max(0.0, cross_river - banks.x);
		float column_h = min(shore, 56.0) * 0.25 + max(shore - 56.0, 0.0) * 0.125;
		vec2 sample_uv = vec2(column_h, (row - bank_span.x) * 0.25) * height_uv.xy + height_uv.zw;
		vec3 height_sample = textureLod(bank_height, sample_uv, 0.0).rgb;
		float difference = dot(height_sample.rg, weights) * 32.0 - 16.0;
		float outside = max(lane_cut.x - cross_river, cross_river - lane_cut.y);
		float shore_fade = mix(1.0, smoothstep(0.0, 0.85, outside), step(0.019, lane_cut.y - lane_cut.x));
		bank_lift = max(difference + 0.12, 0.0) * shore_fade;
		VERTEX.y += bank_lift;
		wave_gain = mix(1.0, height_sample.b, shore_fade) * (1.0 - smoothstep(0.15, 0.25, bank_lift));
	}
	vec2 d = xz - wake.xy;
	float tub_wake = max(0.0, 1.0 - abs(-dot(d, wake.zw) - tub.y) / tub.y)
		* max(0.0, 1.0 - abs(dot(d, vec2(-wake.w, wake.z))) / tub.z) * wake_gain;
	float crest_height = max(ridge(xz, crest_a), max(ridge(xz, crest_b), ridge(xz, crest_c)));
	float ripple = chop.x + chop.y + 0.001 + sin(dot(xz, vec2(chop.z, cross_chop.x)) + clock * cross_chop.z) * chop.x
		+ sin(dot(xz, vec2(cross_chop.y, chop.w)) + clock * cross_chop.w) * chop.y;
	float lift = ripple + crest_height * crest.x + tub_wake * tub.x;
	VERTEX.y += (0.001 + (lift - 0.001) * wave_gain) * (floats ? step(0.5, UV.y) : 1.0);
	if (floats && UV.y > 0.5) {
		vec2 away = xz - touch.xy;
		float bend = max(0.0, 1.0 - length(away) / 6.0) * touch.z;
		VERTEX.xz += away * bend * 0.19;
		VERTEX.y -= bend * 0.09;
	}
	crest_wave = crest_height * wave_gain;
	water_height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	surface_view = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float churn(vec2 p, vec4 mark, float radius) {
	vec2 d = p - mark.xy;
	float side = dot(d, vec2(-mark.w, mark.z));
	float r = length(d);
	return smoothstep(radius + 5.8, radius + 8.9, r) * (1.0 - smoothstep(radius + 20.0, radius + 26.0, r))
		* smoothstep(-5.0, 3.0, side);
}

// A single continuous value per advected patch. No high-frequency carrier.
float patch_value(vec2 flow) {
	vec2 cells = (flow + vec2(0.52, -0.17) * clock) / vec2(2.7, 3.3);
	cells.x += fract(floor(cells.y) * 0.61803);
	vec2 id = floor(cells);
	vec3 h = fract(vec3(id.xyx) * vec3(0.1031, 0.1099, 0.0973));
	h += dot(h, h.yzx + 33.33);
	return fract((h.x + h.y) * h.z);
}

// Each wedge has one tone and lies within 25 cm of the crest line.
float crest_fleck(vec2 p, vec4 mark) {
	vec2 d = p - mark.xy;
	float along_crest = dot(d, vec2(-mark.w, mark.z));
	float block = (along_crest + clock * 0.28) / 1.32;
	float ink = fract(sin((floor(block) + mark.x) * 39.73) * 4219.83);
	float wedge_length = mix(0.4, 1.2, ink);
	float offset = fract(block) * 1.32;
	float taper = 1.0 - offset / wedge_length;
	float side = abs(dot(d, mark.zw) - mix(-0.06, 0.06, ink));
	float wedge = step(offset, wedge_length) * step(side, 0.18 * taper);
	return wedge * step(abs(along_crest), crest.z * 0.87) * (0.35 + 0.65 * ink);
}

vec3 foam_tone(float tone) {
	return mix(mix(vec3(185.0, 214.0, 219.0), vec3(220.0, 236.0, 238.0), step(0.33, tone)),
		vec3(244.0, 251.0, 251.0), step(0.67, tone)) / 255.0;
}

void fragment() {
	if (floats || ribbons) {
		ALBEDO = OUTPUT_IS_SRGB ? COLOR.rgb : srgb_to_linear(COLOR.rgb);
	} else {
		vec3 face = normalize(cross(dFdx(surface_view), dFdy(surface_view)));
		if (texture(shore_mask, bank_cell.xy * shore_uv.xy + shore_uv.zw).r < 0.98) {
			discard;
		}
		vec3 up_view = VIEW_MATRIX[1].xyz;
		face *= sign(dot(face, up_view));
		vec3 sparkle_dir = (VIEW_MATRIX * vec4(0.78, 0.0, -0.62, 0.0)).xyz;
		float depth = length(surface_view);
		float near = 1.0 - smoothstep(62.0, 104.0, depth);
		float slope = clamp(dot(face, sparkle_dir) * 3.7, -0.39, 0.43);
		vec3 body = mix(near_water, far_water, smoothstep(22.0, 205.0, depth));
		body *= 1.0 + slope * near;

		float grazing = 1.0 - smoothstep(0.014, 0.055, abs(CAMERA_POSITION_WORLD.y - water_height) / max(depth, 0.1));
		body = mix(body, min(sky_colour, far_water), grazing * 0.20);

		vec2 flow = bank_cell.yx;
		float detail = 1.0 - smoothstep(23.0, 45.0, depth);
		float patch = patch_value(flow);
		float rough = max(churn(xz, churn_a, churn_radii.x), churn(xz, churn_b, churn_radii.y));
		float broken = rough * mix(0.28, smoothstep(0.16, 0.87, patch) * 0.86, detail);
		body = mix(body, green_foam, broken);
		body = mix(body, crest_teal, smoothstep(0.08, 0.8, crest_wave) * 0.7);

		// Both triangles of each near-sheet cell share a stone colour.
		float cell = fract(sin(dot(floor(bank_cell.zy / vec2(1.0, 2.0)), vec2(37.17, 71.93))) * 4039.71);
		vec3 stone = mix(mix(vec3(119.0, 116.0, 108.0), vec3(143.0, 139.0, 128.0), step(0.33, cell)),
			vec3(163.0, 158.0, 146.0), step(0.67, cell)) / 255.0;
		stone *= mix(0.73, 1.0, step(0.35, bank_lift));
		body = mix(body, OUTPUT_IS_SRGB ? stone : srgb_to_linear(stone), step(0.22, bank_lift));

		float fleck = patch_value(flow * 3.0);
		float shore_foam = step(0.15, bank_lift) * step(bank_lift, 0.25) * step(0.45, fleck);
		float cap = max(crest_fleck(xz, crest_a), max(crest_fleck(xz, crest_b), crest_fleck(xz, crest_c)));
		float crest_foam = step(0.35, cap) * step(0.18, crest_wave);
		vec3 foam = foam_tone(mix(fleck * 2.0 - 0.9, (cap - 0.35) / 0.65, crest_foam));
		ALBEDO = mix(body, OUTPUT_IS_SRGB ? foam : srgb_to_linear(foam), max(shore_foam, crest_foam));
	}
}
