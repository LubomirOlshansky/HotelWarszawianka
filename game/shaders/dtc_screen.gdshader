shader_type spatial;
// The giant LED screen behind the curtain wall of Wars (Domy Towarowe Centrum), on the corner of
// Marszałkowska and Widok across from the Rotunda (dtc_screen.gd; F's photos and the news,
// 2026-11-28). It is a flat screen right behind the glass, so the curtain wall's mullions cross the
// picture. The mesh is two flat faces round the corner (a stretch of the Marszałkowska face, then
// the whole Widok face); UV is in metres (x along the screen, continuous round the corner, y up).
// An original loop of four scenes, wiped one into the next along the screen, after what the real
// one plays: a mosaic of colourful tiles, a Christmas window (baubles, bokeh, snow and a boar with
// antlers and a glowing red nose), solid colour washes, and the joke: a construction-site board
// that admits the screen has no permit, one slogan a loop, Polish then English.
// Unshaded and bright; at night it glows past the bloom threshold. One material, one draw call.

render_mode unshaded, cull_disabled, depth_draw_opaque, shadows_disabled, fog_disabled;

global uniform float lights_on;

uniform vec2 size = vec2(45.0, 9.6);       // the screen in metres
uniform float corner = 16.5;               // metres along the screen to the building's corner
uniform float hero = 30.7;                 // the Widok face's middle (the boar, the slogan)
uniform float aside = 8.2;                 // the Marszałkowska stretch's middle
uniform vec2 bay = vec2(2.15, 3.2);        // the curtain wall's panels (mullions over the picture)
uniform sampler2D words : filter_nearest, repeat_disable;
uniform vec2 words_px = vec2(90.0, 90.0);  // the words texture in texels
uniform float words_mpt = 0.28;            // metres a texel
uniform float line_px = 11.0;              // texels from one line of the words to the next
uniform float slogans = 4.0;               // slogan pairs; rows 0..2n-1 Polish, 2n..4n-1 English

varying vec2 mpos;

const float LOOP = 30.0;
const vec4 SCENES = vec4(7.0, 10.0, 5.0, 8.0);   // mosaic, Christmas, washes, the board
const float BOAR_K = 1.25;          // the boar is drawn at this scale of its own design (its antlers' tips near the top)

void vertex() {
	mpos = UV;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float cover(float d, float w) {
	return 1.0 - smoothstep(-w, w, d);
}

float sd_ell(vec2 p, vec2 r) {
	float k0 = length(p / r);
	float k1 = length(p / (r * r));
	return k0 * (k0 - 1.0) / max(k1, 1e-4);
}

float sd_seg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h);
}

vec4 over(vec4 a, vec4 b) {
	float o = a.a + b.a * (1.0 - a.a);
	return vec4((a.rgb * a.a + b.rgb * b.a * (1.0 - a.a)) / max(o, 1e-4), o);
}

// One line (`row`) of the words texture centred on c; 0 outside it.
float words_at(vec2 p, vec2 c, float row, float mpt) {
	vec2 q = (p - c) / mpt;
	vec2 uv = vec2(q.x / words_px.x + 0.5, (1.0 + (row + 0.5) * line_px - q.y) / words_px.y);
	float inside = step(abs(q.x), 0.5 * words_px.x) * step(abs(q.y), 0.5 * line_px);
	return texture(words, uv).r * inside;
}

vec3 palette(float i) {
	int k = int(mod(i, 7.0));
	vec3 c = vec3(1.0, 0.3, 0.7);
	c = k == 1 ? vec3(0.55, 0.3, 1.0) : c;
	c = k == 2 ? vec3(0.15, 0.8, 1.0) : c;
	c = k == 3 ? vec3(0.3, 1.0, 0.5) : c;
	c = k == 4 ? vec3(1.0, 0.85, 0.3) : c;
	c = k == 5 ? vec3(0.95, 0.95, 1.0) : c;
	c = k == 6 ? vec3(0.2, 0.4, 1.0) : c;
	return c;
}

// ---- the mosaic: a grid of lit tiles changing colour, a bright wave across it --------------

vec3 scene_mosaic(vec2 m, float ts) {
	vec2 cell = bay / vec2(2.0, 3.0);
	vec2 id = floor(m / cell);
	vec2 f = fract(m / cell);
	float h = hash(id);
	float step_t = floor(ts * 1.6 + h * 4.0);
	vec3 c = palette(floor(hash(id + step_t * 0.37) * 7.0));
	// A small lit "product" in each tile, the tile's edge dark.
	float inner = step(abs(f.x - 0.5), 0.3) * step(abs(f.y - 0.45), 0.28);
	c *= 0.72 + 0.28 * inner;
	float gap = step(0.06, f.x) * step(0.06, f.y);
	float wave = 0.75 + 0.25 * sin((m.x + m.y * 0.7) * 0.35 - ts * 3.0);
	return c * gap * wave;
}

// ---- Christmas: a warm window of baubles and bokeh, snow, the red-nosed boar ---------------

vec4 boar(vec2 p, vec2 c, float ts) {
	vec2 q = (p - c) / BOAR_K;
	float soft = 0.05;
	vec4 col = vec4(0.0);
	// Antlers: a beam and three tines each side.
	float ant = 9.0;
	for (int i = 0; i < 2; i++) {
		float s = i == 0 ? -1.0 : 1.0;
		vec2 a0 = vec2(s * 1.5, 2.0);
		vec2 a1 = vec2(s * 3.4, 4.3);
		ant = min(ant, sd_seg(q, a0, a1) - 0.22);
		ant = min(ant, sd_seg(q, vec2(s * 2.2, 2.9), vec2(s * 1.9, 4.2)) - 0.16);
		ant = min(ant, sd_seg(q, vec2(s * 2.9, 3.7), vec2(s * 2.9, 4.8)) - 0.15);
		ant = min(ant, sd_seg(q, vec2(s * 3.2, 4.1), vec2(s * 4.3, 4.6)) - 0.14);
	}
	col = over(vec4(vec3(0.97, 0.9, 0.76), cover(ant, soft)), col);
	// Ears.
	for (int i = 0; i < 2; i++) {
		float s = i == 0 ? -1.0 : 1.0;
		float e = sd_ell(q - vec2(s * 2.3, 1.7), vec2(0.6, 0.9));
		col = over(vec4(vec3(0.3, 0.18, 0.11), cover(e, soft)), col);
	}
	// The head: dark bristly brown, a mane of bristles on top.
	float head = sd_ell(q - vec2(0.0, 0.2), vec2(2.7, 2.2));
	float bristle = 0.12 * sin(atan(q.y - 0.2, q.x) * 26.0) * step(0.5, q.y);
	vec3 fur = mix(vec3(0.42, 0.27, 0.17), vec3(0.24, 0.14, 0.09), smoothstep(-1.5, 2.0, q.y));
	col = over(vec4(fur, cover(head + bristle, soft)), col);
	// Happy eyes (closed arcs) and the snout.
	for (int i = 0; i < 2; i++) {
		float s = i == 0 ? -1.0 : 1.0;
		vec2 e = q - vec2(s * 1.05, 0.75);
		float arc = abs(length(e - vec2(0.0, -0.25)) - 0.35) - 0.07;
		arc = e.y > -0.2 ? arc : 9.0;
		col = over(vec4(vec3(0.05), cover(arc, soft)), col);
	}
	float snout = sd_ell(q - vec2(0.0, -0.95), vec2(1.45, 0.95));
	col = over(vec4(vec3(0.7, 0.48, 0.4), cover(snout, soft)), col);
	// The laughing mouth and the tusks.
	float mouth = sd_ell(q - vec2(0.0, -1.85), vec2(0.75, 0.42));
	col = over(vec4(vec3(0.35, 0.05, 0.08), cover(mouth, soft)), col);
	for (int i = 0; i < 2; i++) {
		float s = i == 0 ? -1.0 : 1.0;
		float t = sd_seg(q, vec2(s * 0.95, -1.75), vec2(s * 1.25, -0.95)) - 0.13 * (1.0 - smoothstep(-1.8, -0.9, q.y)) - 0.03;
		col = over(vec4(vec3(1.0, 0.97, 0.9), cover(t, soft)), col);
	}
	// The red nose: a glowing bulb on the snout, pulsing, a halo round it.
	vec2 nc = vec2(0.0, -0.7);
	float pulse = 0.75 + 0.25 * sin(ts * 5.0);
	float nose = length(q - nc) - 0.62;
	col.rgb += vec3(1.0, 0.1, 0.05) * exp(-max(nose, 0.0) * 1.6) * 0.6 * pulse * col.a;
	vec3 red = mix(vec3(0.7, 0.02, 0.02), vec3(1.0, 0.35, 0.3), smoothstep(0.5, -0.2, length(q - nc - vec2(-0.18, 0.2))));
	col = over(vec4(red * (0.8 + 0.4 * pulse), cover(nose, soft)), col);
	col = over(vec4(vec3(1.0), cover(length(q - nc - vec2(-0.2, 0.22)) - 0.12, soft) * 0.9), col);
	return col;
}

vec3 scene_xmas(vec2 m, float ts) {
	vec2 uv = m / size;
	vec3 c = mix(vec3(0.22, 0.06, 0.04), vec3(0.85, 0.45, 0.16), smoothstep(0.0, 1.0, uv.y * 0.8 + 0.2));
	c += vec3(1.0, 0.6, 0.25) * exp(-length((m - vec2(hero, size.y * 0.55)) * vec2(0.08, 0.18)) * 1.2) * 0.5;
	// Bokeh: soft gold dots twinkling.
	vec2 bc = vec2(1.3);
	vec2 bid = floor(m / bc);
	vec2 bp = (fract(m / bc) - 0.5) * bc;
	float bh = hash(bid + 3.1);
	vec2 jit = (vec2(hash(bid + 7.7), hash(bid + 1.3)) - 0.5) * 0.6;
	float dot_ = cover(length(bp - jit) - (0.1 + 0.2 * bh), 0.08);
	c += vec3(1.0, 0.8, 0.45) * dot_ * (0.25 + 0.35 * sin(ts * 2.0 + bh * 20.0)) * step(0.45, bh);
	// Baubles hanging from the top, swinging.
	vec4 b = vec4(0.0);
	for (int i = 0; i < 9; i++) {
		float fi = float(i);
		float x = 2.4 + fi * size.x / 9.0 + 0.6 * sin(ts * 1.3 + fi * 1.7);
		if (abs(x - hero) < 6.0) {
			continue;
		}
		float r = 0.8 + 0.5 * hash(vec2(fi, 2.0));
		float y = size.y - 1.4 - 3.5 * hash(vec2(fi, 9.0));
		vec3 bc2 = fi == 0.0 || fi == 4.0 || fi == 7.0 ? vec3(0.85, 0.08, 0.08) : (mod(fi, 2.0) == 0.0 ? vec3(0.95, 0.72, 0.2) : vec3(0.1, 0.55, 0.25));
		b = over(vec4(vec3(0.9, 0.8, 0.5), cover(sd_seg(m, vec2(x, y + r), vec2(x, size.y)) - 0.03, 0.03)), b);
		float d = length(m - vec2(x, y)) - r;
		vec3 shade = bc2 * (0.55 + 0.6 * smoothstep(r, -r, length(m - vec2(x - r * 0.35, y + r * 0.35))));
		b = over(vec4(shade, cover(d, 0.05)), b);
		b = over(vec4(vec3(1.0), cover(length(m - vec2(x - r * 0.4, y + r * 0.4)) - r * 0.18, 0.04) * 0.8), b);
	}
	c = mix(c, b.rgb, b.a);
	// The boar in the middle of the Widok face, bobbing.
	vec4 bo = boar(m, vec2(hero, size.y * 0.39 + 0.2 * sin(ts * 1.8)), ts);
	c = mix(c, bo.rgb, bo.a);
	// Snow falling over everything.
	vec2 sc = vec2(0.9, 0.9);
	vec2 sm = m + vec2(0.3 * sin(ts + m.y * 0.4), ts * 0.9);
	vec2 sid = floor(sm / sc);
	vec2 sp = (fract(sm / sc) - 0.5) * sc;
	float sh = hash(sid + 5.0);
	c = mix(c, vec3(1.0), cover(length(sp - (vec2(hash(sid), hash(sid + 2.0)) - 0.5) * 0.5) - 0.07, 0.03) * step(0.55, sh));
	return c;
}

// ---- washes: the whole screen one colour, a white bar sweeping along ----------------------

vec3 scene_wash(vec2 m, float ts) {
	float k = floor(ts / 1.25);
	float f = smoothstep(0.0, 0.35, fract(ts / 1.25));
	// Cyan first (the colour the real one was caught in), then the palette, each fading into the next.
	vec3 cyan = vec3(0.0, 0.85, 1.0);
	vec3 a = k < 1.5 ? cyan : palette(k * 3.0 + 1.0);
	vec3 b = palette(k * 3.0 + 4.0);
	vec3 c = k < 0.5 ? cyan : mix(a, b, f);
	float bar = exp(-abs(m.x - mod(ts * 14.0, size.x + 10.0) + 5.0) * 0.6);
	return c * (0.85 + 0.15 * m.y / size.y) + vec3(1.0) * bar * 0.6;
}

// ---- the board: the construction-site notice that says the quiet part out loud ------------

vec3 scene_board(vec2 m, float ts, float row0) {
	// Yellow board, a black frame; hazard stripes on the Marszałkowska stretch.
	vec3 yellow = vec3(1.0, 0.8, 0.05);
	vec3 c = yellow;
	float stripes = step(0.5, fract((m.x + m.y) / 1.6));
	c = m.x < corner ? mix(vec3(0.06), yellow, stripes) : c;
	float lo = corner + 0.9;
	float frame = step(m.x, lo) + step(size.x - 0.9, m.x) + step(m.y, 0.6) + step(size.y - 0.6, m.y);
	c = m.x >= corner ? mix(c, vec3(0.06), min(frame, 1.0) * step(corner, m.x)) : c;
	// A red light blinking in the board's corner.
	float lamp = cover(length(m - vec2(size.x - 2.0, size.y - 1.8)) - 0.45, 0.05);
	c = mix(c, vec3(1.0, 0.12, 0.05) * (0.4 + 0.6 * step(0.5, fract(ts * 1.5))), lamp);
	// Two lines of words, the first a little smaller, shaking once as they land.
	float shake = 0.15 * sin(ts * 40.0) * exp(-ts * 3.0);
	vec2 c1 = vec2(hero + shake, size.y * 0.69);
	vec2 c2 = vec2(hero - shake, size.y * 0.32);
	float w1 = words_at(m, c1, row0, words_mpt * 0.85);
	float w2 = words_at(m, c2, row0 + 1.0, words_mpt);
	c = mix(c, vec3(0.05, 0.05, 0.06), max(w1, w2));
	return c;
}

void fragment() {
	vec2 m = mpos;
	float u = m.x / size.x;
	float tt = mod(TIME - u * 0.9 + LOOP, LOOP);
	// Which slogan this loop (the same along the whole screen): Polish, then English.
	float k = floor((TIME - (hero / size.x) * 0.9) / LOOP);
	float pair = mod(floor(k * 0.5), slogans);
	float row0 = (mod(k, 2.0) < 1.0 ? 0.0 : 2.0 * slogans) + pair * 2.0;

	vec3 col;
	float s1 = SCENES.x;
	float s2 = s1 + SCENES.y;
	float s3 = s2 + SCENES.z;
	if (tt < s1) {
		col = scene_mosaic(m, tt);
	} else if (tt < s2) {
		col = scene_xmas(m, tt - s1);
	} else if (tt < s3) {
		col = scene_wash(m, tt - s2);
	} else {
		col = scene_board(m, tt - s3, row0);
	}
	// The seam of the wipe: a bright flash line.
	float seam = min(min(abs(tt), abs(tt - s1)), min(min(abs(tt - s2), abs(tt - s3)), abs(tt - LOOP)));
	col += vec3(0.8, 0.85, 1.0) * smoothstep(0.1, 0.0, seam);

	// The curtain wall in front: thin dark mullions and transoms, a faint glass sheen.
	vec2 g = abs(fract(m / bay + vec2(0.0, 0.5)) - 0.5) * bay;
	float mull = 1.0 - 0.75 * (1.0 - smoothstep(0.03, 0.07, min(g.x, g.y)));
	// The LED dots, faint up close.
	vec2 d = abs(fract(m * 5.0) - 0.5);
	float led = 1.0 - 0.1 * smoothstep(0.35, 0.5, max(d.x, d.y));
	// A dark edge round the whole screen.
	float edge = min(min(m.x, size.x - m.x), min(m.y, size.y - m.y));
	float rim = smoothstep(0.05, 0.25, edge);
	float gain = (0.85 + 0.8 * lights_on) * led * mull * rim;
	ALBEDO = pow(max(col, vec3(0.0)), vec3(2.2)) * gain;
}
