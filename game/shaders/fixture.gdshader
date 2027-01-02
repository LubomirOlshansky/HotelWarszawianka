shader_type spatial;
// Street lamps: vertex-coloured fixtures whose head (UV.x = 1, furniture_models.gd) glows
// when the city's lights are on, in the colour of the lamp's own light
// (INSTANCE_CUSTOM.rgb: sodium orange or LED white, from the baked light map). Parts marked
// UV.x = 2 glow in their own colour instead (Krakowskie Przedmieście's Christmas chandeliers:
// green glass and gold beads, furniture_models.gd kp_lamp); `fairy_lights` 0 takes those parts away
// (map_builder.gd show_xmas).

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/tunnel_cut.gdshaderinc"

global uniform float lights_on;
// The Christmas switch, under the name foliage.gdshader has for its garlands.
uniform float fairy_lights = 1.0;

// The lens camera behind the car (eye_view.gd `clear_trees`): a lamp between it and the car sinks away. 0 off;
// `car_view` the car in the camera's own space. Told from the shadow pass by the projection.
uniform float lens_fade = 0.0;
uniform vec3 car_view = vec3(0.0, 0.0, -100000.0);
// How near the line to the car a lamp may stand (m): by the lens, where it covers most, and by the car.
const vec2 LENS_CLEAR = vec2(2.4, 0.9);

varying float head;
varying vec3 lamp;

void vertex() {
	head = UV.x;
	lamp = INSTANCE_CUSTOM.rgb;
	if (head > 1.5 && fairy_lights < 0.5) {
		VERTEX = vec3(0.0);
	}
	// The LED tube rings share an axis (UV2). At Low a 0.11 m arm far down the street is
	// a fraction of a pixel wide. Keep its inscribed diameter at least one viewport pixel
	// where possible, using the square ring as the worst case. Preserve the original near shape.
	if (UV.y < -1.5 && PROJECTION_MATRIX[3][3] < 0.5) {
		vec3 axis = vec3(UV2, 0.0);
		vec3 spoke = VERTEX - axis;
		float depth = -(MODELVIEW_MATRIX * vec4(axis, 1.0)).z;
		float pixels_per_unit = 0.7071 * VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1][1]);
		float radius = min(0.6, max(depth, 0.0) / pixels_per_unit);
		VERTEX = axis + spoke * max(1.0, radius / max(length(spoke), 0.001));
	}
	if (lens_fade > 0.5 && PROJECTION_MATRIX[3][3] < 0.5) {
		// Seen from over the road: only what lies across the ground counts, a lamp is tall.
		vec3 up = mat3(VIEW_MATRIX) * vec3(0.0, 1.0, 0.0);
		vec3 foot = (VIEW_MATRIX * MODEL_MATRIX[3]).xyz;
		vec3 to_car = car_view - up * dot(car_view, up);
		foot -= up * dot(foot, up);
		float along = clamp(dot(foot, to_car) / max(dot(to_car, to_car), 0.01), 0.0, 1.0);
		float far = distance(foot, to_car * along) - mix(LENS_CLEAR.x, LENS_CLEAR.y, along);
		VERTEX *= smoothstep(0.0, 0.6, far);
	}
	// The tunnel cutaway: a lamp standing over the opened ground goes with it.
	VERTEX = tunnel_hide(VERTEX, MODEL_MATRIX[3].xyz);
}

void fragment() {
	ALBEDO = srgb_to_linear(COLOR.rgb);
	ROUGHNESS = 0.7;
	SPECULAR = 0.5;
	if (lights_on > 0.001 && head > 1.5) {
		EMISSION = srgb_to_linear(COLOR.rgb) * 1.5 * lights_on;
	} else if (lights_on > 0.001 && head > 0.5) {
		EMISSION = lamp * 2.6 * lights_on;
	}
}
