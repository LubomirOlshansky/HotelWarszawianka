shader_type spatial;
#include "res://shaders/common.gdshaderinc"
render_mode unshaded, fog_disabled, cull_disabled;

// The race's river: one opaque low-poly sheet (`river_water_grid.gd`), and with a flag set the wake's wedges
// (`ribbons`). Every vertex rides the same waves as the hulls:
// the numbers come from river_waves.gd. Colour is by facet: dark troughs, jade faces, cream crests.
uniform float clock;
uniform vec4 chop;
uniform vec4 cross_chop;
uniform vec3 tub;
uniform vec4 swell_side;
// Four trains, spelled out: old Adreno drivers draw nothing with an array indexed in a shader.
uniform vec4 swell_at_0;
uniform vec4 swell_at_1;
uniform vec4 swell_at_2;
uniform vec4 swell_at_3;
uniform vec4 swell_shape_0;
uniform vec4 swell_shape_1;
uniform vec4 swell_shape_2;
uniform vec4 swell_shape_3;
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
// The graphics level: 0 Low, 1 Medium, 2 High, 3 Ultra, 4 Max. Each adds to the one before.
uniform int look = 2;
uniform vec3 deep : source_color = vec3(0.025, 0.225, 0.315);
uniform vec3 body_colour : source_color = vec3(0.055, 0.445, 0.52);
uniform vec3 jade : source_color = vec3(0.35, 0.80, 0.69);
uniform vec3 far_water : source_color = vec3(0.34, 0.62, 0.70);
uniform bool ribbons = false;

varying vec2 xz;
varying vec3 surface_view;
varying float swell_lift;
varying float bank_lift;
varying vec3 bank_cell;
varying float water_height;

float swell(vec2 p, vec4 at, vec4 shape) {
	vec2 d = p - at.xy;
	float along = dot(d, at.zw);
	float side = abs(dot(d, vec2(-at.w, at.z)));
	float gain = smoothstep(0.0, swell_side.z, shape.x - abs(along)) * (1.0 - smoothstep(swell_side.x, swell_side.y, side));
	return 2.0 * shape.y * gain * pow(max(0.5 + 0.5 * sin(along * shape.z + clock * shape.w), 0.0001), swell_side.w);
}

void vertex() {
	xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	float wave_gain = 1.0;
	if (!ribbons) {
		vec2 local = xz - bank_frame.xy;
		vec2 across = vec2(-bank_frame.w, bank_frame.z);
		float row = dot(local, bank_frame.zw);
		float u = (row - bank_span.x) * bank_span.y + bank_span.z;
		vec4 encoded = textureLod(bank_profile, vec2(u, 0.16667), 0.0);
		vec4 encoded_boom = textureLod(bank_profile, vec2(u, 0.5), 0.0);
		vec4 encoded_level = textureLod(bank_profile, vec2(u, 0.83333), 0.0);
		vec2 weights = vec2(65280.0, 255.0) / 65535.0;
		vec2 banks = vec2(dot(encoded.rg, weights), dot(encoded.ba, weights)) * 640.0 - 128.0;
		vec2 lane_cut = vec2(dot(encoded_boom.rg, weights), dot(encoded_boom.ba, weights)) * 640.0 - 128.0;
		float level = dot(encoded_level.rg, weights) * 8.0 - 4.0;
		float wall = banks.x - 0.48;
		float toe = max(lane_cut.x - 0.85, banks.x);
		float inner_shore = min(banks.x + 12.0, toe);
		float column = VERTEX.x;
		float cross_river = mix(wall, banks.x, clamp(column, 0.0, 1.0));
		cross_river += (inner_shore - banks.x) * clamp((column - 1.0) / 5.0, 0.0, 1.0);
		cross_river += (toe - inner_shore) * clamp((column - 6.0) / 7.0, 0.0, 1.0);
		cross_river += (lane_cut.x - toe) * clamp(column - 13.0, 0.0, 1.0);
		cross_river += (lane_cut.y - lane_cut.x) * clamp((column - 14.0) / 30.0, 0.0, 1.0);
		cross_river += (banks.y + 0.25 - lane_cut.y) * pow(clamp((column - 44.0) / 22.0, 0.0, 1.0), 1.7);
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
		VERTEX.y += level + bank_lift;
		wave_gain = mix(1.0, height_sample.b, shore_fade) * (1.0 - smoothstep(0.15, 0.25, bank_lift));
	}
	vec2 d = xz - wake.xy;
	float tub_wake = max(0.0, 1.0 - abs(-dot(d, wake.zw) - tub.y) / tub.y)
		* max(0.0, 1.0 - abs(dot(d, vec2(-wake.w, wake.z))) / tub.z) * wake_gain;
	swell_lift = swell(xz, swell_at_0, swell_shape_0) + swell(xz, swell_at_1, swell_shape_1)
		+ swell(xz, swell_at_2, swell_shape_2) + swell(xz, swell_at_3, swell_shape_3);
	float ripple = chop.x + chop.y + 0.001 + sin(dot(xz, vec2(chop.z, cross_chop.x)) + clock * cross_chop.z) * chop.x
		+ sin(dot(xz, vec2(cross_chop.y, chop.w)) + clock * cross_chop.w) * chop.y;
	float lift = (ripple + swell_lift + tub_wake * tub.x) * wave_gain;
	VERTEX.y += lift;
	swell_lift = lift;
	water_height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	surface_view = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float roll(vec2 cell) {
	return fract(sin(dot(cell, vec2(37.17, 71.93))) * 4039.71);
}

// Wedges of foam that drift with the stream, each with one tone.
float drift(vec2 flow, vec2 size, float share) {
	vec2 cells = (flow + vec2(-1.7, 0.12) * clock) / size;
	cells.y += fract(floor(cells.x) * 0.61803);
	vec2 id = floor(cells);
	vec2 at = fract(cells);
	float ink = roll(id);
	return step(1.0 - share, ink) * step(at.x, 0.35 + ink * 0.6) * step(abs(at.y - 0.5), 0.3 * (1.0 - at.x));
}

void fragment() {
	if (ribbons) {
		ALBEDO = OUTPUT_IS_SRGB ? COLOR.rgb : srgb_to_linear(COLOR.rgb);
	} else {
		if (texture(shore_mask, bank_cell.xy * shore_uv.xy + shore_uv.zw).r < 0.98) {
			discard;
		}
		vec3 face = normalize(cross(dFdx(surface_view), dFdy(surface_view)));
		vec3 up_view = VIEW_MATRIX[1].xyz;
		face *= sign(dot(face, up_view));
		float depth = length(surface_view);
		vec3 eye = -surface_view / depth;
		float near = 1.0 - smoothstep(55.0, 130.0, depth);

		// Troughs dark, faces mid, crests jade: the wave reads before the boat reaches it.
		float high = smoothstep(0.05, 0.36, swell_lift) * 0.55 + smoothstep(0.5, 1.45, swell_lift) * 0.45;
		vec3 light_view = (VIEW_MATRIX * vec4(0.62, 0.35, 0.70, 0.0)).xyz;
		float slope = clamp((dot(face, normalize(light_view)) - 0.44) * 2.6, -0.5, 0.6);
		vec3 body = mix(deep, body_colour, clamp(high + 0.28 + slope * 0.7, 0.0, 1.0));
		body = mix(body, jade, clamp(high * 0.75 + slope * 0.6 - 0.32, 0.0, 0.85) * near);
		body = mix(body, far_water, smoothstep(40.0, 230.0, depth) * 0.75);

		// The sky lies on what faces away from the eye.
		float graze = pow(1.0 - clamp(dot(face, eye), 0.0, 1.0), 4.0);
		if (look > 0) {
			body = mix(body, min(sky_colour, vec3(0.9)), graze * (0.30 + 0.12 * float(look > 1)));
		}
		vec2 flow = bank_cell.yx;
		float foam = 0.0;
		// A torn cream line along each crest, thicker on a big one.
		float crest = smoothstep(0.80, 1.3, swell_lift);
		float torn = roll(floor(vec2(bank_cell.x * 1.4 + clock * 0.4, bank_cell.y * 0.5)));
		foam = drift(flow * vec2(1.0, 1.0) + vec2(clock * 1.2, 3.0), vec2(2.1, 0.9), 0.15 + crest * 0.7) * step(0.35, crest);
		if (look > 0) {
			foam = max(foam, drift(flow, vec2(2.6, 0.62), 0.05 + 0.025 * float(look > 1)) * near);
		}
		if (look > 1) {
			// Sun on single facets, on and off as they turn.
			vec2 cell = floor(vec2(bank_cell.z, bank_cell.y));
			float spark = step(0.965 - 0.015 * float(look > 2), fract(roll(cell) + clock * 0.37));
			float facing = smoothstep(0.30, 0.55, dot(face, normalize(light_view)) + graze * 0.4);
			body += vec3(1.0, 0.93, 0.74) * spark * facing * near * 0.55;
		}
		if (look > 2) {
			foam = max(foam, drift(flow * vec2(1.0, 1.3) + 7.0, vec2(2.3, 0.7), 0.12) * near);
			// Light through the thin top of a wave.
			body = mix(body, vec3(0.22, 0.86, 0.62), smoothstep(0.55, 1.5, swell_lift) * graze * 0.75 * near);
		}
		if (look > 3) {
			// The quay's banners and coats, broken up in the water at its foot.
			float strip = floor(bank_cell.y * 0.45 + sin(bank_cell.x * 1.9 + clock * 2.3) * 0.7);
			vec3 paint = 0.55 + 0.45 * cos(6.283 * (roll(vec2(strip, 3.0)) + vec3(0.0, 0.33, 0.67)));
			float broken = step(0.45, fract(bank_cell.x * 0.8 + sin(clock * 1.4 + strip) * 0.4));
			body = mix(body, mix(vec3(0.72, 0.69, 0.62), paint, 0.6), broken * graze * 0.5 * (1.0 - smoothstep(6.0, 22.0, bank_cell.z)));
		}

		// The wall's stones where the sheet climbs the quay.
		float cell_stone = roll(floor(bank_cell.zy / vec2(1.0, 2.0)));
		vec3 stone = mix(mix(vec3(119.0, 116.0, 108.0), vec3(143.0, 139.0, 128.0), step(0.33, cell_stone)),
			vec3(163.0, 158.0, 146.0), step(0.67, cell_stone)) / 255.0;
		stone *= mix(0.73, 1.0, step(0.35, bank_lift));
		body = mix(body, OUTPUT_IS_SRGB ? stone : srgb_to_linear(stone), step(0.22, bank_lift));
		foam = max(foam * step(bank_lift, 0.15), step(0.15, bank_lift) * step(bank_lift, 0.25) * step(0.4, torn));

		vec3 cream = mix(vec3(0.80, 0.90, 0.90), vec3(0.97, 0.99, 0.96), step(0.5, torn));
		ALBEDO = mix(body, OUTPUT_IS_SRGB ? cream : srgb_to_linear(cream), foam * mix(0.92, 0.6, smoothstep(60.0, 160.0, depth)));
	}
}
