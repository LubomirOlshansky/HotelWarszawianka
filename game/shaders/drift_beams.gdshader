// Bokiem na Narodowym, the glow-up (2026-12-04, drift_paddock.gd `beams`): the roof ring's searchlights at
// night. Each lamp is one quad from its foot (y 0, at the lamp) to its end (y 1, on the floor), turned to face
// the camera along the beam, its end sweeping a slow figure over the floor (a lamp's own phase from
// INSTANCE_CUSTOM.r). Added light, fading along the beam and to its edges; scaled by the city's lights_on, and
// drift_stadium.gd shows the node only at night inside (with the floodlight), so by day it costs nothing.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, skip_vertex_transform, shadows_disabled;

global uniform float lights_on;

const vec2 SWEEP = vec2(48.0, 26.0);

varying vec2 q;

void vertex() {
	float seed = INSTANCE_CUSTOM.r;
	vec3 lamp = MODEL_MATRIX[3].xyz;
	vec3 root = NODE_POSITION_WORLD;
	float t = TIME * (0.16 + 0.05 * seed) + seed * 6.2831853;
	vec3 target = root + vec3(sin(t) * SWEEP.x, 0.0, sin(t * 1.37 + seed * 3.0) * SWEEP.y);
	vec3 d = target - lamp;
	float along = VERTEX.y;
	vec3 p = lamp + d * along;
	vec3 to_cam = normalize(CAMERA_POSITION_WORLD - p);
	vec3 side = normalize(cross(normalize(d), to_cam));
	float w = 0.5 + along * 4.5;
	p += side * VERTEX.x * 2.0 * w;
	VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
	q = vec2(UV.x * 2.0 - 1.0, along);
}

void fragment() {
	float edge = 1.0 - q.x * q.x;
	float fade = pow(1.0 - q.y, 1.4) * 0.85 + 0.15 * smoothstep(0.85, 1.0, q.y);
	vec3 c = vec3(0.85, 0.9, 1.0) * edge * fade * 0.42 * lights_on;
	ALBEDO = c;
}
