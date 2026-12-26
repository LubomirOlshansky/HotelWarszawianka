shader_type spatial;
// A neon sign's reflection on the wet road, for reel takes only (film_street.gd). As on real wet asphalt it runs
// from the foot of the wall towards the lens, wherever that is, and is broken by the road's grain. All corners
// of a streak stand at the sign's foot; UV says which corner each is and UV2 how wide and at least how long the streak is (m).
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;

global uniform float lights_on;
// The ground pulls its layers up to a metre towards the lens (ground.gdshader), and a level streak dips under
// a cambered road besides: it has to clear both.
uniform float lift = 2.5;

varying float low;

void vertex() {
	vec2 to_lens = CAMERA_POSITION_WORLD.xz - VERTEX.xz;
	float away = max(length(to_lens), 0.1);
	vec2 dir = to_lens / away;
	// A reflection lies between the sign and the lens, never behind it, and a far sign draws a longer one.
	float long = min(clamp(away * 0.8, UV2.y, 90.0), away * 0.92);
	VERTEX.xz += dir * UV.y * long + vec2(-dir.y, dir.x) * (UV.x - 0.5) * UV2.x * mix(1.0, 0.45, UV.y);
	// From a drone the road shows less of it than from a car.
	low = 1.0 - 0.75 * smoothstep(0.15, 0.7, (CAMERA_POSITION_WORLD.y - VERTEX.y) / away);
	vec4 view = VIEW_MATRIX * vec4(VERTEX, 1.0);
	float far = length(view.xyz);
	// Only its depth moves: pulled whole, the end beside the lens would fold up.
	vec4 nearer = PROJECTION_MATRIX * vec4(view.xyz * max(far - lift, far * 0.5) / far, 1.0);
	POSITION = PROJECTION_MATRIX * view;
	POSITION.z = nearer.z / nearer.w * POSITION.w;
}

void fragment() {
	float side = smoothstep(0.0, 0.5, UV.x) * smoothstep(1.0, 0.5, UV.x);
	float along = smoothstep(0.0, 0.12, UV.y) * pow(1.0 - UV.y, 1.3);
	float metre = UV.y * UV2.y * 1.6;
	float grain = 0.62 + 0.24 * sin(metre * 5.3 + UV.x * 2.0) + 0.14 * sin(metre * 13.7 - UV.x * 5.0);
	ALBEDO = COLOR.rgb * 1.3 * side * along * grain * low * lights_on;
}
