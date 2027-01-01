shader_type canvas_item;
render_mode unshaded;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	// Hold each texel centre, then blend across the middle 0.75 source texel.
	vec2 texel = UV / TEXTURE_PIXEL_SIZE - 0.5;
	vec2 blend = clamp((fract(texel) - 0.125) / 0.75, 0.0, 1.0);
	vec2 uv = (floor(texel) + blend + 0.5) * TEXTURE_PIXEL_SIZE;
	COLOR = texture(TEXTURE, uv) * tint;
}
