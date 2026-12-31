shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;

// Per instance: origin at the wheel (or lamp), X outward, Z along the car's travel. Custom data is
// birth time, opacity, tail tint, seed. A negative seed is a wet tail-light mark.
uniform float clock = 0.0;
// The longest a puff lives: never longer than its ring takes to come round (wheel_spray.gd set_cap).
uniform float life_top = 0.62;
// How far a puff leans along the road, a share of its throw: fewer puffs reach further, so they join.
uniform float join = 0.16;
global uniform float daylight;

varying flat float power;
varying flat float red;
varying flat float mark;
varying flat float grain;

void vertex() {
	vec4 data = INSTANCE_CUSTOM;
	power = 0.0;
	red = data.z;
	mark = step(data.w, -0.5);
	grain = data.w * 57.0;
	POSITION = vec4(2.0, 2.0, 0.0, 1.0);
	if (data.y > 0.0) {
		vec3 at = MODEL_MATRIX[3].xyz;
		vec3 side = MODEL_MATRIX[0].xyz;
		vec3 trail = MODEL_MATRIX[2].xyz;
		if (mark > 0.0) {
			vec3 p = at + side * VERTEX.x + trail * UV.y;
			vec4 v = VIEW_MATRIX * vec4(p, 1.0);
			POSITION = PROJECTION_MATRIX * v;
			// Clear the asphalt's depth bias without drawing over an intervening opaque car.
			float lift = 0.40 / max(CAMERA_POSITION_WORLD.y - p.y, 0.5);
			POSITION.z *= 1.0 + min(0.09, lift);
			power = data.y * smoothstep(1.2, 2.6, -v.z);
		} else {
			float t = clock - data.x;
			float life = life_top * mix(0.55, 1.0, data.w);
			if (t >= 0.0 && t < life) {
				float age = t / life;
				float drag = t * (1.0 - 0.7 * t);
				vec3 p = at + (trail + side * mix(0.45, 1.15, data.w)) * drag;
				p.y += t * (0.6 - 0.8 * t) - 0.08;
				p += trail * VERTEX.y * join;
				vec4 v = VIEW_MATRIX * vec4(p, 1.0);
				power = data.y * smoothstep(0.0, 0.12, age) * (1.0 - age)
						* smoothstep(1.3, 3.0, -v.z) * 0.42;
				// Standing on its lower edge: a card centred on the road is cut by it, a hard line in every puff.
				v.xy += vec2(VERTEX.x, VERTEX.y + 0.5) * vec2(0.74, 0.62) * (0.6 + 1.5 * age + data.w * 0.4);
				POSITION = PROJECTION_MATRIX * v;
			}
		}
	}
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	if (mark > 0.0) {
		float across = max(0.0, 1.0 - p.x * p.x);
		float along = smoothstep(0.0, 0.25, UV.y) * (1.0 - UV.y) * (1.0 - UV.y) * 1.6;
		ALBEDO = vec3(0.72, 0.07, 0.055);
		ALPHA = power * across * across * along;
	} else {
		float soft = max(0.0, 1.0 - dot(p, p));
		// Thrown water is flecks in a thin mist. Smooth puffs joined into two clean cones, which at
		// night looked like headlights shining backwards.
		vec2 grid = UV * vec2(11.0, 8.0);
		vec2 h = fract(sin((floor(grid) + grain) * mat2(vec2(12.99, 39.35), vec2(78.23, 11.14))) * 437.58);
		float fleck = step(0.45, h.x) * (1.0 - smoothstep(0.12, 0.34, length(fract(grid) - 0.3 - h * 0.4)));
		soft *= 0.42 + 2.1 * fleck;
		vec3 water = mix(vec3(0.20, 0.24, 0.31), vec3(0.76, 0.81, 0.85), daylight);
		ALBEDO = mix(water, vec3(0.65, 0.19, 0.17), red * 0.32);
		ALPHA = power * soft * soft;
	}
}
