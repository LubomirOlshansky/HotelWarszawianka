shader_type spatial;
// Fountain jets (fountain_jets.gd, the kit): every jet of one fountain in one opaque mesh, each
// moved in the vertex shader. UV.y = height over the jet's foot; UV2 = (foot y, phase); COLOR =
// (kind / 4, place along its line, how much it answers, built height / 16).
//
// Every jet bobs a little about its foot (the Spire's plaza, F's photos). A fountain that answers
// the car (Park Fontann, park_fontann.gd) also writes:
//   visitor  the car now (x, z, speed 0..1, w 1 while near) and trail, where it was 0.6 s ago:
//            the jets round both leap up, so a wake of water follows the car;
//   burst    0..1, the horn's burst fading: every answering jet shoots up;
//   show     (on 0..1, beat phase 0..1, seconds into the show, 0) and pat, the weights of the
//            four patterns (bloom: the crown; chase: a pulse running down the lines; wave: a
//            swell rolling along every line; walls: the channels' jets in alternate blocks on the
//            beat), with col_a / col_b, the show's two colours at night.
// All uniforms default to nothing, so a fountain that writes none only bobs. Branch-free
// (tools/check_shader_budget.gd): step, mix, smoothstep and maths. White water by day, a cool
// glow at night (lights_on), the show's colours during a show.

render_mode cull_disabled, shadows_disabled;

global uniform float lights_on;

uniform vec4 visitor = vec4(0.0);
uniform vec4 trail = vec4(0.0);
uniform float burst = 0.0;
uniform vec4 show = vec4(0.0);
uniform vec4 pat = vec4(0.0);
uniform vec3 col_a = vec3(0.3, 0.55, 1.0);
uniform vec3 col_b = vec3(1.0, 0.3, 0.75);
// The metres a jet leaps round the car, and how far round it (metres) the jets hear it.
uniform float leap = 3.2;
uniform float reach = 11.0;
// The night glow without a show: the Spire's plaza lamps by default (F's night photo); Park Fontann
// sets a dimmer, bluer one so its many jets read as lit water, not white light.
uniform vec3 glow = vec3(0.405, 0.63, 0.9);

varying float up;
varying float tone;
varying float lift;

void vertex() {
	float foot = UV2.x;
	float phase = UV2.y;
	float kind = COLOR.r * 4.0;
	float along = COLOR.g;
	float react = COLOR.b;
	float built = max(COLOR.a * 16.0, 0.3);
	float bob = 0.86 + 0.14 * sin(TIME * 2.1 + phase) + 0.04 * sin(TIME * 7.3 + phase * 3.0);
	vec2 xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	// The car: the jets round it now and where it was a moment ago.
	float now = visitor.w * (1.0 - smoothstep(3.0, reach, distance(xz, visitor.xy)));
	float was = trail.w * (1.0 - smoothstep(3.0, reach * 1.2, distance(xz, trail.xy)));
	float wake = max(now * (0.55 + 0.45 * visitor.z), was * (0.3 + 0.7 * trail.z));
	// A parked car: the jets round it breathe in a slow, deep swell.
	float rest = now * (1.0 - visitor.z) * (0.7 + 0.3 * sin(TIME * 2.4 + phase));
	float car_m = leap * max(wake, rest);
	float horn_m = burst * (5.0 + 3.0 * sin(phase * 2.3));
	// The show's patterns, each picked by kind with step() (no branches).
	float is_crown = 1.0 - step(1.5, kind);
	float is_line = step(1.5, kind) * (1.0 - step(2.5, kind));
	float is_chan = step(2.5, kind);
	float beat = 0.5 + 0.5 * cos(show.y * 6.2832);
	float bloom = is_crown * (2.0 + 6.0 * beat) + (1.0 - is_crown) * 0.5;
	float pulse = fract(show.z * 0.22);
	float chase = (is_line + is_chan) * 5.0 * exp(-pow((along - pulse) * 9.0, 2.0)) + is_crown * 2.0 * beat;
	float wave = 2.5 * (0.5 + 0.5 * sin(along * 18.0 - show.z * 3.5)) + is_crown * 3.0;
	float block = step(0.5, fract(along * 6.0 + floor(show.z * 2.0 + show.y) * 0.5));
	float walls = is_chan * 4.0 * block + (1.0 - is_chan) * 1.0;
	float show_m = show.x * dot(pat, vec4(bloom, chase, wave, walls));
	float extra = react * (car_m + horn_m + show_m);
	float s = bob + extra / built;
	VERTEX.y = foot + (VERTEX.y - foot) * s;
	up = UV.y * s;
	tone = fract(phase * 0.159 + along);
	lift = clamp(extra / 6.0, 0.0, 1.0);
}

void fragment() {
	float shimmer = 0.9 + 0.1 * sin(up * 9.0 - TIME * 12.0);
	ALBEDO = vec3(0.86, 0.93, 0.98) * shimmer;
	ROUGHNESS = 0.3;
	SPECULAR = 0.6;
	vec3 calm = glow;
	vec3 lit = mix(col_a, col_b, step(0.5, tone));
	vec3 night = mix(calm, lit * 0.9, show.x) + vec3(0.55, 0.75, 1.0) * burst * 0.35;
	EMISSION = night * lights_on * (1.0 + 0.3 * lift);
}
