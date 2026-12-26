shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;

// The evaluation matches river_waves.gd. Moving centres come from the simulation.
uniform float clock;
uniform vec4 chop;
uniform vec4 crest;
uniform vec4 tub;
uniform vec4 crest_a;
uniform vec4 crest_b;
uniform vec4 crest_c;
uniform vec4 wake;
uniform float wake_gain;
global uniform vec3 sky_colour;
uniform sampler2D shoreline : filter_linear, repeat_disable;
uniform vec4 shore_rect;
uniform float has_shore;
uniform bool ribbons = false;
uniform bool floats = false;
uniform vec4 touch;

varying vec2 xz;
varying vec3 surface_view;
varying float white_water;

float ridge(vec2 p, vec4 mark) {
	vec2 d = p - mark.xy;
	return max(0.0, 1.0 - abs(dot(d, mark.zw)) / crest.y)
		* max(0.0, 1.0 - abs(dot(d, vec2(-mark.w, mark.z))) / crest.z);
}

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	xz = p.xz;
	vec2 d = xz - wake.xy;
	float tub_wake = max(0.0, 1.0 - abs(-dot(d, wake.zw) - tub.y) / tub.y)
		* max(0.0, 1.0 - abs(dot(d, vec2(-wake.w, wake.z))) / tub.z) * wake_gain;
	float crest_height = max(ridge(xz, crest_a), max(ridge(xz, crest_b), ridge(xz, crest_c)));
	float ripple = chop.x + chop.y + 0.001 + sin(xz.x * chop.z + xz.y * 0.22 + clock * 2.3) * chop.x
		+ sin(xz.y * chop.w - xz.x * 0.12 - clock * 1.7) * chop.y;
	float lift = ripple + crest_height * crest.x + tub_wake * tub.x;
	VERTEX.y += lift * (floats ? step(0.5, UV.y) : 1.0);
	if (floats && UV.y > 0.5) {
		vec2 away = xz - touch.xy;
		float bend = max(0.0, 1.0 - length(away) / 6.0) * touch.z;
		VERTEX.xz += away * bend * 0.22;
		VERTEX.y -= bend * 0.21;
	}
	white_water = max(crest_height, tub_wake);
	surface_view = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (floats) {
		ALBEDO = COLOR.rgb;
	} else if (ribbons) {
		ALBEDO = COLOR.rgb;
	} else {
		vec2 uv = (xz - shore_rect.xy) / max(shore_rect.zw, vec2(1.0));
		float shore = mix(0.2, texture(shoreline, uv).r, has_shore);
		if (shore <= 0.001) {
			discard;
		}
		vec3 face = normalize(cross(dFdx(surface_view), dFdy(surface_view)));
		float tilt = clamp(abs(dot(face, normalize(surface_view))), 0.0, 1.0);
		vec3 body = mix(vec3(0.18, 0.24, 0.22), vec3(0.29, 0.36, 0.33), clamp(face.x * 2.0 + 0.5, 0.0, 1.0));
		float rim = (1.0 - smoothstep(0.005, 0.024, shore)) * (0.59 + 0.2 * sin(xz.x * 2.1 + xz.y * 0.9));
		float foam = max(rim, smoothstep(0.57, 0.92, white_water));
		ALBEDO = mix(mix(body, sky_colour, 0.67 * pow(1.0 - tilt, 2.0)), vec3(0.86, 0.9, 0.88), foam);
	}
}
